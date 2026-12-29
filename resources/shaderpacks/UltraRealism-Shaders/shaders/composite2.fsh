// =============================================================
//  UltraRealism Shaders — composite2.fsh
//  Pass 2: Volumetric lighting (god rays) + atmospheric fog
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/uniforms.glsl"
#include "/include/utils.glsl"
#include "/include/shadows.glsl"
#include "/include/atmosphere.glsl"
#include "/include/sky.glsl"
#include "/include/noise.glsl"
#include "/include/water.glsl"

in vec2 texCoord;

/* DRAWBUFFERS:6 */
layout(location = 0) out vec4 outVol;

// ---- Henyey-Greenstein phase function -----------------------
float phase(float cosTheta, float g) {
    float g2 = g * g;
    return (1.0 - g2) / (4.0 * PI * pow(max(1.0 + g2 - 2.0 * g * cosTheta, 0.0), 1.5));
}

// ---- Sample shadow at a world position (for volumetrics) ----
float volShadow(vec3 viewPos) {
    vec3  coords = getShadowCoords(viewPos);
    if (any(lessThan(coords.xy, vec2(0.01))) || any(greaterThan(coords.xy, vec2(0.99))))
        return 1.0;
    float shadowDepth = texture(shadowtex1, coords.xy).r;
    return step(coords.z - 0.001, shadowDepth);
}

void main() {
    vec3  base  = texture(colortex6, texCoord).rgb;
    float depth = texture(depthtex0, texCoord).r;

    outVol = vec4(base, 1.0);

#if VOLUMETRIC_LIGHT == 0 && FOG_TYPE == 0
    return;
#endif

    vec3  viewPos   = screenToViewPos(texCoord, min(depth, 0.9999), gbufferProjectionInverse);
    vec3  viewDir   = normalize(viewPos);
    float viewDist  = length(viewPos);
    float sunH      = normalize(sunPosition).y;
    float dayNight  = clamp((-sunH - 0.1) / 0.4, 0.0, 1.0);

    vec3  lightDir  = normalize(shadowLightPosition);
    float cosTheta  = dot(viewDir, lightDir);

    // ---- Volumetric ray march --------------------------------
#if VOLUMETRIC_LIGHT == 1
    float tMax     = min(viewDist, 200.0);
    float dt       = tMax / float(VOL_STEPS);

    // Blue-noise dither start position (reduces banding)
    float dither   = texture(noisetex, texCoord * viewWidth / 64.0).r;
    float startT   = dt * dither;

    vec3  volLight = vec3(0.0);
    float transmit = 1.0;

    // Light color
    vec3  sunColor  = mix(vec3(1.2, 0.85, 0.6), vec3(1.0, 0.95, 0.85),
                          clamp(sunH * 4.0, 0.0, 1.0)) * SUNLIGHT_STRENGTH;
    vec3  moonColor = vec3(0.15, 0.2, 0.4);
    vec3  lColor    = mix(sunColor, moonColor, dayNight);

    float phaseVal  = phase(cosTheta, 0.6) * MIE_STRENGTH;
    float fogDens   = FOG_DENSITY * 0.0005;

    for (int i = 0; i < VOL_STEPS; i++) {
        float t     = startT + float(i) * dt;
        vec3  pos   = viewDir * t;

        float shadow = volShadow(pos);

        // Fog density — height-based exponential
        vec3  wPos   = (gbufferModelViewInverse * vec4(pos, 1.0)).xyz + cameraPosition;
        float height = max(wPos.y - 60.0, 0.0);
        float dens   = fogDens * exp(-height * 0.015);

        float sigmaE = dens;
        float sigmaS = sigmaE;

        vec3  inScatter = lColor * shadow * phaseVal * sigmaS;
        float expDt     = exp(-sigmaE * dt);

        volLight  += transmit * inScatter * (1.0 - expDt) / max(sigmaE, 1e-6);
        transmit  *= expDt;

        if (transmit < 0.01) break;
    }

    volLight *= VOLUMETRIC_STRENGTH;
    base     += volLight;

    // Fog transmittance applied to scene
    base = mix(base, base * transmit + fogColor * (1.0 - transmit) * 0.1, 1.0 - transmit);
#endif

    // ---- Simple atmospheric fog (no ray march) ---------------
#if FOG_TYPE == 1 && VOLUMETRIC_LIGHT == 0
    float fogFactor = 1.0 - exp(-viewDist * FOG_DENSITY * 0.003);
    fogFactor       = clamp(fogFactor, 0.0, 1.0);
    vec3 fogColor2  = skyColorFast(viewDir, normalize(sunPosition));
    base            = mix(base, fogColor2, fogFactor);
#endif

    // ---- Underwater fog -------------------------------------
#if UNDERWATER_EFFECTS == 1
    if (isEyeInWater == 1) {
        float waterFog = 1.0 - exp(-viewDist * 0.05);
        waterFog       = clamp(waterFog, 0.0, 0.95);
        base           = mix(base, vec3(0.01, 0.07, 0.15), waterFog);
        // Add caustic shimmer
        vec3 wPos      = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz + cameraPosition;
        base          += underwaterCaustics(wPos, normalize(sunPosition), frameTimeCounter)
                         * (1.0 - waterFog) * 0.4;
    }
#endif

    outVol = vec4(max(base, vec3(0.0)), 1.0);
}
