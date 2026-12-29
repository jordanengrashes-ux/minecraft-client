// =============================================================
//  UltraRealism Shaders — include/shadows.glsl
//  PCF, PCSS, colored shadows, shadow coordinate helpers
// =============================================================
#ifndef SHADOWS_GLSL
#define SHADOWS_GLSL

#include "/include/settings.glsl"
#include "/include/utils.glsl"
#include "/include/uniforms.glsl"

// ---- Convert view-space pos to shadow UV + depth ------------
vec3 getShadowCoords(vec3 viewPos) {
    vec4 shadowClip = shadowProjection * shadowModelView
                      * gbufferModelViewInverse * vec4(viewPos, 1.0);
    vec3 shadowNDC  = shadowClip.xyz / shadowClip.w;
    vec3 shadowPos  = shadowNDC * 0.5 + 0.5;

    // Apply distortion
    float distort = shadowDistortion(shadowNDC.xy);
    shadowPos.xy  = (shadowNDC.xy / distort) * 0.5 + 0.5;
    shadowPos.z   = shadowNDC.z * 0.5 + 0.5;     // remap to [0,1]
    shadowPos.z  *= 0.5;                          // compress z range

    return shadowPos;
}

// ---- Sample hard shadow -------------------------------------
float shadowHard(vec3 coords, float bias) {
    float shadowDepth = texture(shadowtex1, coords.xy).r;
    return step(coords.z - bias, shadowDepth);
}

// ---- PCF with Poisson disk ----------------------------------
// samples: number of taps (up to 16 for poissonDisk array)
float shadowPCF(vec3 coords, float bias, float radius, int samples, float noise) {
    float shadow = 0.0;
    float invSamples = 1.0 / float(samples);

    for (int i = 0; i < samples; i++) {
        // Rotate disk per-pixel to remove banding
        vec2 offset = rotate2D(poissonDisk[i & 15], noise * 6.2831) * radius;
        float shadowDepth = texture(shadowtex1, coords.xy + offset).r;
        shadow += step(coords.z - bias, shadowDepth);
    }
    return shadow * invSamples;
}

// ---- PCSS contact-hardening shadow --------------------------
float findBlocker(vec3 coords, float bias, float lightSize) {
    float blockerDist  = 0.0;
    float blockerCount = 0.0;
    float searchRadius = lightSize * (coords.z - 0.0) / coords.z;

    for (int i = 0; i < 16; i++) {
        vec2 offset = poissonDisk[i] * searchRadius;
        float d = texture(shadowtex1, coords.xy + offset).r;
        if (d < coords.z - bias) {
            blockerDist += d;
            blockerCount++;
        }
    }

    if (blockerCount < 0.5) return -1.0;
    return blockerDist / blockerCount;
}

float shadowPCSS(vec3 coords, float bias, float lightSize, float noise) {
    float avgBlockerDepth = findBlocker(coords, bias, lightSize);
    if (avgBlockerDepth < 0.0) return 1.0;

    float penumbraRadius = (coords.z - avgBlockerDepth) * lightSize / avgBlockerDepth;
    penumbraRadius = clamp(penumbraRadius, 0.001, 0.05);

    return shadowPCF(coords, bias, penumbraRadius, 16, noise);
}

// ---- Colored shadow tint ------------------------------------
vec3 getShadowColor(vec3 coords) {
#if COLORED_SHADOWS == 1
    float shadowDepthOpaque = texture(shadowtex1, coords.xy).r;
    float shadowDepthAll    = texture(shadowtex0, coords.xy).r;

    // Light passes through if transparent object is in front of opaque
    if (shadowDepthAll < coords.z - 0.0005 && shadowDepthOpaque >= coords.z - 0.0005) {
        return texture(shadowcolor0, coords.xy).rgb;
    }
#endif
    return vec3(1.0);
}

// ---- Master shadow evaluation (chooses method by settings) --
float evaluateShadow(vec3 viewPos, float NdotL, out vec3 shadowTint) {
    shadowTint = vec3(1.0);

    vec3  coords  = getShadowCoords(viewPos);
    float bias    = SHADOW_BIAS * (1.0 - NdotL) + SHADOW_BIAS;

    // Out-of-shadow-map boundary check
    if (any(lessThan(coords.xy, vec2(0.01))) || any(greaterThan(coords.xy, vec2(0.99))))
        return 1.0;

    // Blue-noise dither seed for rotating Poisson disk
    vec2 fragCoord = gl_FragCoord.xy;
    float dither = fract(sin(dot(fragCoord, vec2(127.1, 311.7))) * 43758.5453);

    float shadow;
#if SHADOW_PCSS == 1
    shadow = shadowPCSS(coords, bias, 0.01 * SHADOW_SOFTNESS, dither);
#elif SHADOW_PCF == 1
    float radius  = 0.001 * SHADOW_SOFTNESS;
    int   samples = 8 + SHADOW_QUALITY * 4;
    shadow = shadowPCF(coords, bias, radius, min(samples, 16), dither);
#else
    shadow = shadowHard(coords, bias);
#endif

    shadowTint = getShadowColor(coords);
    return shadow;
}

#endif // SHADOWS_GLSL
