// =============================================================
//  UltraRealism Shaders — include/utils.glsl
//  Math utilities, coordinate transforms, color helpers
// =============================================================
#ifndef UTILS_GLSL
#define UTILS_GLSL

#include "/include/settings.glsl"

// ---- Depth utilities ----------------------------------------

float linearizeDepth(float depth, float n, float f) {
    return (2.0 * n) / (f + n - depth * (f - n));
}

// Returns view-space position from UV and NDC depth
vec3 screenToViewPos(vec2 uv, float depth, mat4 projInv) {
    vec4 ndc = vec4(uv * 2.0 - 1.0, depth * 2.0 - 1.0, 1.0);
    vec4 view = projInv * ndc;
    return view.xyz / view.w;
}

// Returns world-space position from view-space position
vec3 viewToWorldPos(vec3 viewPos, mat4 mvInv) {
    return (mvInv * vec4(viewPos, 1.0)).xyz;
}

vec3 worldToViewPos(vec3 worldPos, mat4 mv) {
    return (mv * vec4(worldPos, 1.0)).xyz;
}

vec2 viewToScreenUV(vec3 viewPos, mat4 proj) {
    vec4 clip = proj * vec4(viewPos, 1.0);
    return (clip.xy / clip.w) * 0.5 + 0.5;
}

// Reconstruct full world position from screen UV
vec3 getWorldPos(vec2 uv, float depth,
                 mat4 projInv, mat4 mvInv) {
    return viewToWorldPos(screenToViewPos(uv, depth, projInv), mvInv);
}

// ---- Normal encoding (octahedral) ---------------------------

vec2 octEncode(vec3 n) {
    n /= (abs(n.x) + abs(n.y) + abs(n.z));
    vec2 o  = n.z >= 0.0 ? n.xy : (1.0 - abs(n.yx)) * sign(n.xy);
    return o * 0.5 + 0.5;
}

vec3 octDecode(vec2 enc) {
    enc = enc * 2.0 - 1.0;
    vec3 n = vec3(enc.x, enc.y, 1.0 - abs(enc.x) - abs(enc.y));
    float t = max(-n.z, 0.0);
    n.xy += mix(vec2(t), vec2(-t), greaterThanEqual(n.xy, vec2(0.0)));
    return normalize(n);
}

// ---- TBN matrix construction --------------------------------

mat3 tbnMatrix(vec3 N, vec3 T, float handedness) {
    vec3 B = normalize(cross(N, T) * handedness);
    return mat3(T, B, N);
}

// ---- Color space conversions --------------------------------

vec3 sRGBToLinear(vec3 c) {
    return pow(max(c, vec3(0.0)), vec3(2.2));
}

vec3 linearToSRGB(vec3 c) {
    return pow(max(c, vec3(0.0)), vec3(1.0 / 2.2));
}

// Accurate sRGB ↔ linear (IEC 61966-2-1)
vec3 sRGBToLinearAccurate(vec3 c) {
    bvec3 cutoff = lessThan(c, vec3(0.04045));
    vec3 lo = c / 12.92;
    vec3 hi = pow((c + 0.055) / 1.055, vec3(2.4));
    return mix(hi, lo, vec3(cutoff));
}

vec3 linearToSRGBAccurate(vec3 c) {
    c = max(c, vec3(0.0));
    bvec3 cutoff = lessThan(c, vec3(0.0031308));
    vec3 lo = c * 12.92;
    vec3 hi = 1.055 * pow(c, vec3(1.0 / 2.4)) - 0.055;
    return mix(hi, lo, vec3(cutoff));
}

// RGB → luminance (Rec.709)
float luminance(vec3 c) {
    return dot(c, vec3(0.2126, 0.7152, 0.0722));
}

// RGB → HSV
vec3 rgbToHSV(vec3 c) {
    vec4 K = vec4(0.0, -1.0/3.0, 2.0/3.0, -1.0);
    vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
    vec4 q = mix(vec4(p.xyw, c.r),  vec4(c.r, p.yzx), step(p.x, c.r));
    float d = q.x - min(q.w, q.y);
    float e = 1.0e-10;
    return vec3(abs(q.z + (q.w - q.y) / (6.0 * d + e)),
                d / (q.x + e),
                q.x);
}

// HSV → RGB
vec3 hsvToRGB(vec3 c) {
    vec4 K = vec4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    vec3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

// ---- Saturation / vibrance ----------------------------------

vec3 adjustSaturation(vec3 c, float sat) {
    float lum = luminance(c);
    return mix(vec3(lum), c, sat);
}

vec3 adjustVibrance(vec3 c, float vib) {
    float maxC = max(c.r, max(c.g, c.b));
    float minC = min(c.r, min(c.g, c.b));
    float sat  = maxC - minC;
    return mix(c, adjustSaturation(c, 1.0 + vib), (1.0 - sat));
}

// ---- Color temperature (Kelvin → RGB) -----------------------
// Simplified Tanner Helland algorithm
vec3 colorTemperature(float kelvin) {
    kelvin = clamp(kelvin, 1000.0, 40000.0) / 100.0;
    vec3 col;
    // Red
    if (kelvin <= 66.0)
        col.r = 1.0;
    else
        col.r = clamp(pow(kelvin - 60.0, -0.1332047592) * 1.2929362, 0.0, 1.0);
    // Green
    if (kelvin <= 66.0)
        col.g = clamp(log(kelvin) * 0.39008157 - 0.63184144, 0.0, 1.0);
    else
        col.g = clamp(pow(kelvin - 60.0, -0.0755148492) * 1.1298909, 0.0, 1.0);
    // Blue
    if (kelvin >= 66.0)
        col.b = 1.0;
    else if (kelvin <= 19.0)
        col.b = 0.0;
    else
        col.b = clamp(log(kelvin - 10.0) * 0.54320679 - 1.19625408, 0.0, 1.0);
    return col;
}

// ---- Shadow distortion (must match shadow.vsh) --------------

float shadowDistortion(vec2 p) {
    return length(p) * 0.8 + 0.2;
}

vec3 distortShadowPos(vec3 shadowPos) {
    float distort = shadowDistortion(shadowPos.xy);
    return vec3(shadowPos.xy / distort, shadowPos.z * 0.5);
}

// ---- Halton sequence (for TAA jitter) -----------------------

float halton(int i, int base) {
    float f = 1.0, r = 0.0;
    while (i > 0) {
        f = f / float(base);
        r = r + f * float(mod(i, base));
        i = int(floor(float(i) / float(base)));
    }
    return r;
}

vec2 halton23(int i) {
    return vec2(halton(i, 2), halton(i, 3));
}

// ---- Bayer matrix dither (4x4) for blue-noise approx -------

float bayer4(ivec2 p) {
    const float bayer[16] = float[16](
        0.0/16.0, 8.0/16.0, 2.0/16.0,10.0/16.0,
       12.0/16.0, 4.0/16.0,14.0/16.0, 6.0/16.0,
        3.0/16.0,11.0/16.0, 1.0/16.0, 9.0/16.0,
       15.0/16.0, 7.0/16.0,13.0/16.0, 5.0/16.0
    );
    return bayer[(p.y & 3) * 4 + (p.x & 3)];
}

// ---- Fast AABB intersection ---------------------------------

bool rayAABB(vec3 ro, vec3 invRd, vec3 boxMin, vec3 boxMax, out float tMin, out float tMax) {
    vec3 t0 = (boxMin - ro) * invRd;
    vec3 t1 = (boxMax - ro) * invRd;
    vec3 lo = min(t0, t1);
    vec3 hi = max(t0, t1);
    tMin = max(lo.x, max(lo.y, lo.z));
    tMax = min(hi.x, min(hi.y, hi.z));
    return tMax >= max(tMin, 0.0);
}

// ---- Utility math -------------------------------------------

float remap(float v, float lo, float hi, float outLo, float outHi) {
    return outLo + (outHi - outLo) * clamp((v - lo) / (hi - lo), 0.0, 1.0);
}

float smootherstep(float e0, float e1, float x) {
    x = clamp((x - e0) / (e1 - e0), 0.0, 1.0);
    return x * x * x * (x * (x * 6.0 - 15.0) + 10.0);
}

float pow2(float x) { return x * x; }
float pow3(float x) { return x * x * x; }
float pow5(float x) { float x2 = x*x; return x2*x2*x; }

vec3 safeNormalize(vec3 v) {
    float len = length(v);
    return len > 0.0001 ? v / len : vec3(0.0, 1.0, 0.0);
}

// ---- Poisson disk samples (for shadow PCF) ------------------

vec2 poissonDisk[16] = vec2[](
    vec2(-0.94201624, -0.39906216), vec2( 0.94558609, -0.76890725),
    vec2(-0.09418410, -0.92938870), vec2( 0.34495938,  0.29387760),
    vec2(-0.91588581,  0.45771432), vec2(-0.81544232, -0.87912464),
    vec2(-0.38277543,  0.27676845), vec2( 0.97484398,  0.75648379),
    vec2( 0.44323325, -0.97511554), vec2( 0.53742981, -0.47373420),
    vec2(-0.26496911, -0.41893023), vec2( 0.79197514,  0.19090188),
    vec2(-0.24188840,  0.99706507), vec2(-0.81409955,  0.91437590),
    vec2( 0.19984126,  0.78641367), vec2( 0.14383161, -0.14100790)
);

// ---- Rotate a 2D vector by angle ----------------------------
vec2 rotate2D(vec2 v, float a) {
    float s = sin(a), c = cos(a);
    return vec2(v.x * c - v.y * s, v.x * s + v.y * c);
}

#endif // UTILS_GLSL
