// =============================================================
//  UltraRealism Shaders — include/color.glsl
//  Tone mapping, color grading, LUT, post-processing ops
// =============================================================
#ifndef COLOR_GLSL
#define COLOR_GLSL

#include "/include/settings.glsl"
#include "/include/utils.glsl"

// ---- Tone mapping operators ---------------------------------

vec3 tonemapReinhard(vec3 c) {
    return c / (1.0 + c);
}

vec3 tonemapReinhardExtended(vec3 c, float maxLum) {
    return c * (1.0 + c / (maxLum * maxLum)) / (1.0 + c);
}

// John Hable's Uncharted 2 filmic operator
vec3 tonemapUncharted2Partial(vec3 x) {
    const float A = 0.15, B = 0.50, C = 0.10;
    const float D = 0.20, E = 0.02, F = 0.30;
    return ((x*(A*x+C*B)+D*E)/(x*(A*x+B)+D*F))-E/F;
}

vec3 tonemapUncharted2(vec3 c) {
    const float W = 11.2;
    const float exposure = 2.0;
    c = tonemapUncharted2Partial(c * exposure);
    vec3 whiteScale = 1.0 / tonemapUncharted2Partial(vec3(W));
    return c * whiteScale;
}

// ACES (Academy Color Encoding System) filmic
vec3 tonemapACES(vec3 c) {
    // Narkowicz 2015 approximation
    const float a = 2.51, b = 0.03, d = 2.43, e = 0.59, f = 0.14;
    return clamp((c * (a * c + b)) / (c * (d * c + e) + f), 0.0, 1.0);
}

// Lottes 2016 filmic
vec3 tonemapLottes(vec3 c) {
    const vec3 a   = vec3(1.6);
    const vec3 d   = vec3(0.977);
    const vec3 hdr = vec3(8.0);
    const vec3 mid = vec3(0.18);
    const vec3 toe = vec3(0.267);
    const vec3 sho = vec3(0.267);
    vec3 b = (-pow(mid, a) + pow(hdr, a) * toe)
             / ((pow(hdr, a * d) - pow(mid, a * d)) * toe);
    vec3 cc = (pow(hdr, a * d) * pow(mid, a) - pow(hdr, a) * pow(mid, a * d) * toe)
              / ((pow(hdr, a * d) - pow(mid, a * d)) * toe);
    return pow(clamp(pow(c, a) / (pow(c, a * d) * b + cc), 0.0, 1.0), vec3(1.0 / a));
}

// Dispatch to selected operator
vec3 applyToneMapping(vec3 c) {
#if TONE_MAPPING == 0
    return tonemapReinhard(c);
#elif TONE_MAPPING == 1
    return tonemapUncharted2(c * 0.5);   // filmic = uncharted2 at 0.5 exposure
#elif TONE_MAPPING == 2
    return tonemapACES(c * 0.6);
#elif TONE_MAPPING == 3
    return tonemapUncharted2(c);
#else
    return tonemapLottes(c);
#endif
}

// ---- Color grading ------------------------------------------

// Lift-Gamma-Gain (shadows, midtones, highlights)
vec3 liftGammaGain(vec3 c, vec3 lift, vec3 gamma, vec3 gain) {
    c = clamp(c, 0.0, 1.0);
    c = (c * gain + lift) * (vec3(1.0) - lift);
    return pow(max(c, vec3(0.0)), gamma);
}

// Color temperature white balance shift
vec3 whiteBalance(vec3 c, float kelvin) {
    vec3 refWhite = colorTemperature(6500.0);  // daylight reference
    vec3 targetWB = colorTemperature(kelvin);
    return c * (refWhite / max(targetWB, vec3(0.001)));
}

// Day/night blended white balance
vec3 applyWhiteBalance(vec3 c, float dayNight) {
#if COLOR_GRADING == 0
    return c;
#endif
    float kelvin = mix(DAY_TEMPERATURE, NIGHT_TEMPERATURE, dayNight);
    return whiteBalance(c, kelvin);
}

// Contrast (S-curve around midpoint 0.18)
vec3 applyContrast(vec3 c, float contrast) {
    return mix(vec3(0.18), c, contrast);
}

// Brightness (additive offset in linear)
vec3 applyBrightness(vec3 c, float brightness) {
    return c + brightness;
}

// All color grading in one pass
vec3 colorGrade(vec3 c, float dayNight) {
    c = applyBrightness(c, BRIGHTNESS);
    c = applyContrast(c, CONTRAST);
    c = adjustSaturation(c, SATURATION);
    c = adjustVibrance(c, VIBRANCE);
    c = applyWhiteBalance(c, dayNight);
    return max(c, vec3(0.0));
}

// ---- Bloom threshold extraction -----------------------------
vec3 bloomThreshold(vec3 c, float threshold, float knee) {
    float lum = luminance(c);
    float ramp = clamp((lum - threshold + knee) / (2.0 * knee), 0.0, 1.0);
    ramp = ramp * ramp * (3.0 - 2.0 * ramp);   // smoothstep
    return c * ramp;
}

// ---- Kawase blur kernel -------------------------------------
// For bloom; offset is iteration count (use 1,2,4,8,16)
vec3 kawaseBlur(sampler2D tex, vec2 uv, vec2 texelSize, float offset) {
    vec3 sum  = texture(tex, uv + vec2( offset + 0.5,  offset + 0.5) * texelSize).rgb
              + texture(tex, uv + vec2(-offset - 0.5,  offset + 0.5) * texelSize).rgb
              + texture(tex, uv + vec2( offset + 0.5, -offset - 0.5) * texelSize).rgb
              + texture(tex, uv + vec2(-offset - 0.5, -offset - 0.5) * texelSize).rgb;
    return sum * 0.25;
}

// ---- Vignette -----------------------------------------------
float vignetteEffect(vec2 uv, float strength) {
    uv = uv * 2.0 - 1.0;
    return 1.0 - dot(uv, uv) * strength * 0.5;
}

// ---- Lens flare ---------------------------------------------
// Simple anamorphic lens streak
vec3 lensFlare(vec2 uv, vec2 sunScreen, float sunVisible) {
#if LENS_FLARE == 0
    return vec3(0.0);
#endif
    vec2  dir    = uv - sunScreen;
    float dist   = length(dir);

    // Main streak along horizontal
    float streak = exp(-pow(abs(dir.y) * 60.0, 2.0)) * exp(-dist * 3.0);
    streak      *= LENS_FLARE_STRENGTH * sunVisible * max(0.0, 1.0 - dist * 4.0);

    vec3 color  = vec3(0.5, 0.6, 1.0) * streak;

    // Ghost reflections
    for (int i = 1; i <= 4; i++) {
        vec2  ghostUV = sunScreen + dir * (-float(i) * 0.35);
        float ghostD  = length(uv - ghostUV);
        float ghost   = exp(-ghostD * ghostD * 1000.0 / float(i)) * (0.3 / float(i));
        color += vec3(0.8, 0.6, 0.4) * ghost * LENS_FLARE_STRENGTH * sunVisible;
    }

    return max(color, vec3(0.0));
}

// ---- Film grain ---------------------------------------------
float filmGrain(vec2 uv, float time, float strength) {
#if FILM_GRAIN == 0
    return 0.0;
#endif
    return (hash12(uv * 1000.0 + time * 100.0) * 2.0 - 1.0) * strength;
}

// ---- Chromatic aberration -----------------------------------
vec3 chromaticAberration(sampler2D tex, vec2 uv, vec2 texelSize, float strength) {
#if CHROMATIC_ABERRATION == 0
    return texture(tex, uv).rgb;
#endif
    vec2 dir = uv - 0.5;
    float r = texture(tex, uv + dir * strength).r;
    float g = texture(tex, uv).g;
    float b = texture(tex, uv - dir * strength).b;
    return vec3(r, g, b);
}

// ---- CAS (Contrast Adaptive Sharpening) ----------------------
vec3 sharpen(sampler2D tex, vec2 uv, vec2 texelSize, float strength) {
#if SHARPENING == 0
    return texture(tex, uv).rgb;
#endif
    vec3 center = texture(tex, uv).rgb;
    vec3 n  = texture(tex, uv + vec2( 0,  1) * texelSize).rgb;
    vec3 s  = texture(tex, uv + vec2( 0, -1) * texelSize).rgb;
    vec3 e  = texture(tex, uv + vec2( 1,  0) * texelSize).rgb;
    vec3 w  = texture(tex, uv + vec2(-1,  0) * texelSize).rgb;

    vec3 minC = min(center, min(min(n, s), min(e, w)));
    vec3 maxC = max(center, max(max(n, s), max(e, w)));

    // CAS formula
    float sharpAmt = -strength / (8.0 * (0.25 + strength * (1.0 / (1.0 - 0.5))));
    vec3  sharpened = (center + (center - (n + s + e + w) * 0.25) * sharpAmt);
    return clamp(sharpened, minC, maxC);
}

// ---- Exposure adjustment ------------------------------------
vec3 applyExposure(vec3 c, float ev) {
    return c * ev * EXPOSURE;
}

#endif // COLOR_GLSL
