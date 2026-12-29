// =============================================================
//  UltraRealism Shaders — composite7.fsh
//  Pass 7: Exposure, color grading, tone mapping, motion blur
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/uniforms.glsl"
#include "/include/utils.glsl"
#include "/include/color.glsl"

in vec2 texCoord;

/* DRAWBUFFERS:6 */
layout(location = 0) out vec4 outPost;

void main() {
    vec3 col    = texture(colortex6, texCoord).rgb;

    // ---- Motion blur ----------------------------------------
#if MOTION_BLUR == 1
    float depth   = texture(depthtex0, texCoord).r;
    vec3  viewPos = screenToViewPos(texCoord, depth, gbufferProjectionInverse);
    vec3  worldPos = (gbufferModelViewInverse * vec4(viewPos, 1.0)).xyz;

    // Previous frame screen pos
    vec4  prevClip = gbufferPreviousProjection
                    * gbufferPreviousModelView * vec4(worldPos, 1.0);
    vec2  prevUV   = prevClip.xy / prevClip.w * 0.5 + 0.5;
    vec2  velocity = texCoord - prevUV;

    int   mbSamples  = 8;
    float mbStrength = MOTION_BLUR_STRENGTH * 0.5;
    vec3  mbColor    = col;
    for (int i = 1; i < mbSamples; i++) {
        float t   = float(i) / float(mbSamples - 1);
        mbColor  += texture(colortex6, texCoord - velocity * t * mbStrength).rgb;
    }
    col = mbColor / float(mbSamples);
#endif

    // ---- Auto exposure (eye adaptation) ---------------------
    // TAA history in colortex4 carries the previous frame exposure
    // We use a simple luminance average from downsampled scene
    float lum    = luminance(col);
#if AUTO_EXPOSURE == 1
    float prevLum = luminance(texture(colortex4, vec2(0.5)).rgb);
    float speed   = AUTO_EXPOSURE_SPEED;
    float targetEV = 1.0 / max(mix(prevLum, lum, clamp(frameTimeCounter * 0.01 * speed, 0.0, 1.0) * 0.1), 0.0001);
    float ev       = clamp(targetEV * 0.18, 0.2, 10.0);
    col = applyExposure(col, ev);
#else
    col = applyExposure(col, 1.0);
#endif

    // ---- Day/night factor -----------------------------------
    float sunH    = normalize(sunPosition).y;
    float dayNight = clamp((-sunH - 0.1) / 0.4, 0.0, 1.0);

    // ---- Color grading (before tone mapping) ----------------
    col = colorGrade(col, dayNight);

    // ---- Tone mapping ----------------------------------------
    col = applyToneMapping(col);

    // ---- sRGB output ----------------------------------------
    col = linearToSRGBAccurate(col);

    outPost = vec4(clamp(col, 0.0, 1.0), 1.0);
}
