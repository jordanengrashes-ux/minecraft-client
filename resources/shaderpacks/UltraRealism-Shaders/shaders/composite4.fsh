// =============================================================
//  UltraRealism Shaders — composite4.fsh
//  Pass 4: Bloom — iterative Kawase blur + composite onto scene
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/uniforms.glsl"
#include "/include/utils.glsl"
#include "/include/color.glsl"

in vec2 texCoord;

/* DRAWBUFFERS:67 */
layout(location = 0) out vec4 outScene;  // colortex6: bloom composited
layout(location = 1) out vec4 outBloom;  // colortex7: blurred bloom

void main() {
    vec3 scene = texture(colortex6, texCoord).rgb;

#if BLOOM_ENABLED == 0
    outScene = vec4(scene, 1.0);
    outBloom = vec4(0.0);
    return;
#endif

    vec2 ts = texelSize;

    // Multi-iteration Kawase blur (simulates large radius Gaussian)
    vec3 b1 = kawaseBlur(colortex7, texCoord, ts,  1.0 * BLOOM_RADIUS);
    vec3 b2 = kawaseBlur(colortex7, texCoord, ts,  2.0 * BLOOM_RADIUS);
    vec3 b3 = kawaseBlur(colortex7, texCoord, ts,  4.0 * BLOOM_RADIUS);
    vec3 b4 = kawaseBlur(colortex7, texCoord, ts,  8.0 * BLOOM_RADIUS);
    vec3 b5 = kawaseBlur(colortex7, texCoord, ts, 16.0 * BLOOM_RADIUS);

    // Weighted sum (larger radii contribute less)
    vec3 bloom = (b1 * 0.5 + b2 * 0.3 + b3 * 0.1 + b4 * 0.07 + b5 * 0.03);

    outBloom = vec4(bloom, 1.0);

    // Add bloom to scene
    outScene = vec4(scene + bloom * BLOOM_STRENGTH, 1.0);
}
