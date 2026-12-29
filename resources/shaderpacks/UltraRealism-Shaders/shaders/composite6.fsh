// =============================================================
//  UltraRealism Shaders — composite6.fsh
//  Pass 6: Depth of Field (hexagonal bokeh)
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/uniforms.glsl"
#include "/include/utils.glsl"
#include "/include/noise.glsl"

in vec2 texCoord;

/* DRAWBUFFERS:6 */
layout(location = 0) out vec4 outDOF;

// ---- Hexagonal bokeh kernel ---------------------------------
const vec2 HEX_KERNEL[19] = vec2[19](
    vec2( 0.0,  0.0),
    vec2( 1.0,  0.0), vec2( 0.5,  0.866), vec2(-0.5,  0.866),
    vec2(-1.0,  0.0), vec2(-0.5, -0.866), vec2( 0.5, -0.866),
    vec2( 2.0,  0.0), vec2( 1.0,  1.732), vec2(-1.0,  1.732),
    vec2(-2.0,  0.0), vec2(-1.0, -1.732), vec2( 1.0, -1.732),
    vec2( 1.5,  0.866), vec2( 0.0,  1.732), vec2(-1.5,  0.866),
    vec2(-1.5, -0.866), vec2( 0.0, -1.732), vec2( 1.5, -0.866)
);

void main() {
    vec3 scene = texture(colortex6, texCoord).rgb;

#if DOF_ENABLED == 0
    outDOF = vec4(scene, 1.0);
    return;
#endif

    float depth      = texture(depthtex0, texCoord).r;
    float depthLinear = linearizeDepth(depth, near, far);

    // ---- Compute circle of confusion size -------------------
    float focalLen = DOF_FOCAL_DISTANCE;
#if DOF_AUTOFOCUS == 1
    float centerDepth = texture(depthtex0, vec2(0.5)).r;
    focalLen = linearizeDepth(centerDepth, near, far);
#endif

    float coc     = abs(depthLinear - focalLen) / focalLen * DOF_STRENGTH;
    coc           = clamp(coc, 0.0, 0.05);

    if (coc < 0.001) {
        outDOF = vec4(scene, 1.0);
        return;
    }

    // ---- Bokeh blur -----------------------------------------
    vec3  accumColor = vec3(0.0);
    float accumWeight = 0.0;
    vec2  ts = texelSize;

    int samples = 8 + DOF_QUALITY * 4;
    samples     = min(samples, 19);

    for (int i = 0; i < samples; i++) {
        vec2 offset = HEX_KERNEL[i] * coc;
        vec2 sUV    = texCoord + offset;

        if (any(lessThan(sUV, vec2(0.0))) || any(greaterThan(sUV, vec2(1.0))))
            continue;

        float sDepth = linearizeDepth(texture(depthtex0, sUV).r, near, far);
        // Gather contribution (background blur only)
        float weight  = (sDepth >= depthLinear - 0.1) ? 1.0 : 0.3;
        accumColor   += texture(colortex6, sUV).rgb * weight;
        accumWeight  += weight;
    }

    vec3 blurred = accumColor / max(accumWeight, 0.001);
    outDOF = vec4(blurred, 1.0);
}
