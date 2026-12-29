// =============================================================
//  UltraRealism Shaders — composite3.fsh
//  Pass 3: Bloom — luminance extraction + first downsample blur
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/uniforms.glsl"
#include "/include/utils.glsl"
#include "/include/color.glsl"

in vec2 texCoord;

/* DRAWBUFFERS:7 */
layout(location = 0) out vec4 outBloom;

void main() {
#if BLOOM_ENABLED == 0
    outBloom = vec4(0.0);
    return;
#endif

    vec2 ts   = texelSize;
    vec3 col  = kawaseBlur(colortex6, texCoord, ts, 1.0 * BLOOM_RADIUS);

    // Extract bright areas
    float threshold = 0.8;
    float knee      = 0.5;
    vec3  bright    = bloomThreshold(col, threshold, knee);

    // Extra weight for emissive blocks
    vec4  mat = texture(colortex2, texCoord);
    float em  = mat.g;
#if EMISSIVE_BLOOM == 1
    bright += texture(colortex6, texCoord).rgb * em * EMISSIVE_BLOOM_STRENGTH * 0.5;
#endif

    // Additional pass: box blur to start spreading the bloom
    vec3 blur = vec3(0.0);
    for (int x = -2; x <= 2; x++) {
        for (int y = -2; y <= 2; y++) {
            blur += bloomThreshold(
                        texture(colortex6, texCoord + vec2(x, y) * ts * 2.0).rgb,
                        threshold, knee);
        }
    }
    blur /= 25.0;

    outBloom = vec4(max(bright + blur * 0.5, vec3(0.0)), 1.0);
}
