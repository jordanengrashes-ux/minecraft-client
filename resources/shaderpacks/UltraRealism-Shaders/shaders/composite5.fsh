// =============================================================
//  UltraRealism Shaders — composite5.fsh
//  Pass 5: Temporal Anti-Aliasing (TAA)
//  Halton jitter, velocity reprojection, neighborhood clamping
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/uniforms.glsl"
#include "/include/utils.glsl"
#include "/include/color.glsl"

in vec2 texCoord;

/* DRAWBUFFERS:46 */
layout(location = 0) out vec4 outHistory;  // colortex4
layout(location = 1) out vec4 outTAA;      // colortex6

// ---- Reproject previous frame UV ----------------------------
vec2 reproject(vec2 uv, float depth) {
    vec3  viewPos     = screenToViewPos(uv, depth, gbufferProjectionInverse);
    vec3  worldPos    = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;
    vec3  prevViewPos = (gbufferPreviousModelView * vec4(worldPos, 1.0)).xyz;
    vec4  prevClip    = gbufferPreviousProjection * vec4(prevViewPos, 1.0);
    return prevClip.xy / prevClip.w * 0.5 + 0.5;
}

// ---- Clamp history to neighborhood AABB ---------------------
vec3 clampHistory(vec3 history, vec2 uv) {
    vec3 minC = vec3(1e9), maxC = vec3(-1e9);
    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            vec3 s = texture(colortex6, uv + vec2(x, y) * texelSize).rgb;
            minC = min(minC, s);
            maxC = max(maxC, s);
        }
    }
    return clamp(history, minC, maxC);
}

void main() {
#if TAA_ENABLED == 0
    vec3 col = texture(colortex6, texCoord).rgb;
    outHistory = vec4(col, 1.0);
    outTAA     = vec4(col, 1.0);
    return;
#endif

    float depth   = texture(depthtex0, texCoord).r;
    vec3  current = texture(colortex6, texCoord).rgb;
    vec2  prevUV  = reproject(texCoord, depth);

    // Check if previous UV is on-screen
    bool valid = all(greaterThan(prevUV, vec2(0.01)))
              && all(lessThan(prevUV, vec2(0.99)));

    vec3 history;
    if (valid) {
        history = texture(colortex4, prevUV).rgb;
        history = clampHistory(history, texCoord);
    } else {
        history = current;
    }

    // ---- Auto-exposure luminance accumulation ---------------
    float lum   = luminance(current);
    float hlum  = luminance(history);

    // ---- Blend -------------------------------------------
    float blend  = valid ? TAA_STRENGTH : 0.0;
    // Reduce blending where there's a lot of motion (history differs a lot)
    float diff   = length(current - history);
    blend        = mix(blend, 0.0, clamp(diff * 3.0, 0.0, 0.5));

    vec3  taa    = mix(current, history, blend);

#if TAA_SHARPENING == 1
    // Mild CAS sharpening to recover TAA softness
    taa = sharpen(colortex6, texCoord, texelSize, SHARPENING_STRENGTH * 0.3);
    taa = mix(taa, mix(current, history, blend), 0.5);
#endif

    outHistory = vec4(taa, 1.0);
    outTAA     = vec4(taa, 1.0);
}
