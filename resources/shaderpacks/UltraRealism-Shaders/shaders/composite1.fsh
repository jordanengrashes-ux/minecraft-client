// =============================================================
//  UltraRealism Shaders — composite1.fsh
//  Pass 1: Screen-Space Reflections (SSR)
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/uniforms.glsl"
#include "/include/utils.glsl"
#include "/include/lighting.glsl"
#include "/include/sky.glsl"

in vec2 texCoord;

/* DRAWBUFFERS:6 */
layout(location = 0) out vec4 outSSR;

#if SSR_ENABLED == 1

// ---- Ray march in view space --------------------------------
bool ssrRayMarch(vec3 viewPos, vec3 reflDir,
                 out vec2 hitUV, out float hitDist) {
    float stepSize  = 0.15;
    float curLen    = stepSize;

    for (int i = 0; i < SSR_STEPS; i++) {
        vec3  probe  = viewPos + reflDir * curLen;
        vec4  clip   = gbufferProjection * vec4(probe, 1.0);
        vec2  uv     = clip.xy / clip.w * 0.5 + 0.5;

        if (any(lessThan(uv, vec2(0.02))) || any(greaterThan(uv, vec2(0.98))))
            return false;

        float sceneDepth = texture(depthtex0, uv).r;
        vec3  sceneView  = screenToViewPos(uv, sceneDepth, gbufferProjectionInverse);

        float delta = probe.z - sceneView.z;

        if (delta > 0.0 && delta < 0.5) {
            // Binary search refinement
            float lo = curLen - stepSize;
            float hi = curLen;
            for (int b = 0; b < 8; b++) {
                float mid    = (lo + hi) * 0.5;
                vec3  pMid   = viewPos + reflDir * mid;
                vec4  cMid   = gbufferProjection * vec4(pMid, 1.0);
                vec2  uvMid  = cMid.xy / cMid.w * 0.5 + 0.5;
                float dMid   = texture(depthtex0, uvMid).r;
                vec3  sMid   = screenToViewPos(uvMid, dMid, gbufferProjectionInverse);
                if (pMid.z > sMid.z) hi = mid; else lo = mid;
            }
            hitUV  = viewToScreenUV(viewPos + reflDir * ((lo + hi) * 0.5), gbufferProjection);
            hitDist = hi;
            return true;
        }

        curLen   += stepSize;
        stepSize *= 1.05;   // exponential step growth
    }
    return false;
}

#endif

void main() {
    vec4 lit     = texture(colortex6, texCoord);
    float depth  = texture(depthtex0, texCoord).r;

    outSSR = lit;

#if SSR_ENABLED == 0
    return;
#endif

    if (depth >= 1.0) return;

    vec4  normalRF  = texture(colortex1, texCoord);
    vec4  material  = texture(colortex2, texCoord);
    float roughness = normalRF.z;
    float F0val     = normalRF.w;
    float metallic  = material.r;
    float matID     = material.b;

    // Skip very rough surfaces
    if (roughness > 0.7 && SSR_ROUGHNESS == 0) return;
    if (roughness > 0.95) return;

    vec3  viewPos   = screenToViewPos(texCoord, depth, gbufferProjectionInverse);
    vec3  viewN     = octDecode(normalRF.xy);
    vec3  viewDir   = normalize(-viewPos);
    vec3  reflDir   = normalize(reflect(-viewDir, viewN));

#if SSR_ROUGHNESS == 1
    // Jitter reflection by roughness using noise
    float jitter = texture(noisetex, texCoord * viewWidth / 64.0).r;
    reflDir = normalize(reflDir + (hash33(vec3(texCoord, jitter)) * 2.0 - 1.0) * roughness * 0.5);
#endif

    // Only reflect for surfaces that have reflective F0
    vec3  albedo    = texture(colortex0, texCoord).rgb;
    vec3  F0        = mix(vec3(F0val), albedo, metallic);
    float NdotV     = max(dot(viewN, viewDir), 0.0);
    vec3  fresnel   = fresnelSchlickRoughness(NdotV, F0, roughness);
    float reflStrength = luminance(fresnel) * SSR_STRENGTH;

    if (reflStrength < 0.005) return;

    vec2  hitUV;
    float hitDist;
    vec3  reflColor;

    if (ssrRayMarch(viewPos, reflDir, hitUV, hitDist)) {
        reflColor = texture(colortex6, hitUV).rgb;
        // Fade near screen edges
        vec2 edge  = smoothstep(0.0, 0.1, hitUV) * smoothstep(1.0, 0.9, hitUV);
        reflColor *= edge.x * edge.y;
    } else {
#if ENV_REFLECTIONS == 1
        // Sky fallback
        vec3 sunDir  = normalize(sunPosition);
        vec3 moonDir = normalize(moonPosition);
        float sunElev = sunDir.y;
        float dayNight = clamp((-sunElev - 0.1) / 0.4, 0.0, 1.0);
        vec3 worldRefl = normalize((gbufferModelViewInverse * vec4(reflDir, 0.0)).xyz);
        reflColor = getSkyColor(worldRefl, sunDir, moonDir, dayNight,
                                frameTimeCounter, moonPhase);
#else
        reflColor = vec3(0.0);
#endif
    }

    // Blend reflection on top
    outSSR = vec4(lit.rgb + reflColor * fresnel * (1.0 - roughness * roughness), 1.0);
}
