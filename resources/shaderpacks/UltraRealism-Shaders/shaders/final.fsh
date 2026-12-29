// =============================================================
//  UltraRealism Shaders — final.fsh
//  Last pass: sharpening, vignette, film grain, lens flare,
//             chromatic aberration → framebuffer output
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/uniforms.glsl"
#include "/include/utils.glsl"
#include "/include/color.glsl"

in vec2 texCoord;

out vec4 fragColor;

void main() {
    // ---- CAS sharpening -------------------------------------
    vec3 col;
#if SHARPENING == 1
    col = sharpen(colortex6, texCoord, texelSize, SHARPENING_STRENGTH);
#else
    col = texture(colortex6, texCoord).rgb;
#endif

    // ---- Chromatic aberration --------------------------------
#if CHROMATIC_ABERRATION == 1
    col = chromaticAberration(colortex6, texCoord, texelSize, CHROMATIC_STRENGTH);
#endif

    // ---- Lens flare -----------------------------------------
#if LENS_FLARE == 1
    vec3  sunDir    = normalize(sunPosition);
    float sunH      = sunDir.y;
    // Only show lens flare when sun is above horizon and not in shadow
    float sunVis    = clamp(sunH * 5.0, 0.0, 1.0) * (1.0 - rainStrength);

    if (sunVis > 0.01) {
        // Project sun position to screen
        vec4  sunClip   = gbufferProjection * vec4(sunPosition, 1.0);
        vec2  sunScreen = sunClip.xy / sunClip.w * 0.5 + 0.5;

        // Only show if sun is on-screen
        if (all(greaterThan(sunScreen, vec2(0.0))) && all(lessThan(sunScreen, vec2(1.0)))) {
            col += lensFlare(texCoord, sunScreen, sunVis);
        }
    }
#endif

    // ---- Vignette -------------------------------------------
#if VIGNETTE == 1
    float vig = vignetteEffect(texCoord, VIGNETTE_STRENGTH);
    col      *= vig;
#endif

    // ---- Film grain -----------------------------------------
#if FILM_GRAIN == 1
    col += filmGrain(texCoord, frameTimeCounter, FILM_GRAIN_STRENGTH);
#endif

    // ---- Night vision / blindness override ------------------
    if (nightVision > 0.01) {
        float nv = luminance(col);
        col = mix(col, vec3(nv * 1.5, nv * 1.5, nv * 0.8) * 2.0, nightVision);
    }
    if (blindness > 0.01) {
        col = mix(col, vec3(0.0), blindness);
    }
    if (darknessFactor > 0.01) {
        col = mix(col, vec3(0.0), darknessFactor * 0.8);
    }

    fragColor = vec4(clamp(col, 0.0, 1.0), 1.0);
}
