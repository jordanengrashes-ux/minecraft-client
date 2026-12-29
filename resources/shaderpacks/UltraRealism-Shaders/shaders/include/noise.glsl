// =============================================================
//  UltraRealism Shaders — include/noise.glsl
//  Hash, value noise, Perlin, simplex, FBM, Voronoi
// =============================================================
#ifndef NOISE_GLSL
#define NOISE_GLSL

// ---- Hash functions -----------------------------------------

float hash11(float p) {
    p = fract(p * 0.1031);
    p *= p + 33.33;
    p *= p + p;
    return fract(p);
}

float hash12(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

vec2 hash22(vec2 p) {
    p = vec2(dot(p, vec2(127.1, 311.7)),
             dot(p, vec2(269.5, 183.3)));
    return fract(sin(p) * 43758.5453123);
}

float hash13(vec3 p) {
    p = fract(p * 0.13183099);
    p += dot(p, p.xyz + 19.19);
    return fract((p.x + p.y) * p.z);
}

vec3 hash33(vec3 p) {
    p = fract(p * vec3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yxz + 33.33);
    return fract((p.xxy + p.yxx) * p.zyx);
}

// ---- Value noise --------------------------------------------

float valueNoise2D(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);

    float a = hash12(i + vec2(0,0));
    float b = hash12(i + vec2(1,0));
    float c = hash12(i + vec2(0,1));
    float d = hash12(i + vec2(1,1));

    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float valueNoise3D(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    vec3 u = f * f * (3.0 - 2.0 * f);

    return mix(
        mix(mix(hash13(i+vec3(0,0,0)), hash13(i+vec3(1,0,0)), u.x),
            mix(hash13(i+vec3(0,1,0)), hash13(i+vec3(1,1,0)), u.x), u.y),
        mix(mix(hash13(i+vec3(0,0,1)), hash13(i+vec3(1,0,1)), u.x),
            mix(hash13(i+vec3(0,1,1)), hash13(i+vec3(1,1,1)), u.x), u.y),
        u.z);
}

// ---- Gradient (Perlin-style) noise --------------------------

vec2 gradDir2D(vec2 p) {
    float h = hash12(p) * 6.2831853;
    return vec2(cos(h), sin(h));
}

float gradNoise2D(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);

    float a = dot(gradDir2D(i + vec2(0,0)), f - vec2(0,0));
    float b = dot(gradDir2D(i + vec2(1,0)), f - vec2(1,0));
    float c = dot(gradDir2D(i + vec2(0,1)), f - vec2(0,1));
    float d = dot(gradDir2D(i + vec2(1,1)), f - vec2(1,1));

    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y) * 0.5 + 0.5;
}

// ---- Simplex noise (3D) -------------------------------------

vec3 mod289(vec3 x) { return x - floor(x * (1.0/289.0)) * 289.0; }
vec4 mod289(vec4 x) { return x - floor(x * (1.0/289.0)) * 289.0; }
vec4 permute(vec4 x) { return mod289(((x*34.0)+1.0)*x); }
vec4 taylorInvSqrt(vec4 r) { return 1.79284291400159 - 0.85373472095314 * r; }

float simplexNoise3D(vec3 v) {
    const vec2 C = vec2(1.0/6.0, 1.0/3.0);
    const vec4 D = vec4(0.0, 0.5, 1.0, 2.0);

    vec3 i  = floor(v + dot(v, C.yyy));
    vec3 x0 = v - i + dot(i, C.xxx);
    vec3 g  = step(x0.yzx, x0.xyz);
    vec3 l  = 1.0 - g;
    vec3 i1 = min(g.xyz, l.zxy);
    vec3 i2 = max(g.xyz, l.zxy);
    vec3 x1 = x0 - i1 + C.xxx;
    vec3 x2 = x0 - i2 + C.yyy;
    vec3 x3 = x0 - D.yyy;

    i = mod289(i);
    vec4 p = permute(permute(permute(
                 i.z + vec4(0.0, i1.z, i2.z, 1.0))
               + i.y + vec4(0.0, i1.y, i2.y, 1.0))
               + i.x + vec4(0.0, i1.x, i2.x, 1.0));

    float n_ = 0.142857142857;
    vec3  ns = n_ * D.wyz - D.xzx;
    vec4 j = p - 49.0 * floor(p * ns.z * ns.z);
    vec4 x_ = floor(j * ns.z);
    vec4 y_ = floor(j - 7.0 * x_);
    vec4 x  = x_ * ns.x + ns.yyyy;
    vec4 y  = y_ * ns.x + ns.yyyy;
    vec4 h  = 1.0 - abs(x) - abs(y);
    vec4 b0 = vec4(x.xy, y.xy);
    vec4 b1 = vec4(x.zw, y.zw);
    vec4 s0 = floor(b0) * 2.0 + 1.0;
    vec4 s1 = floor(b1) * 2.0 + 1.0;
    vec4 sh = -step(h, vec4(0.0));
    vec4 a0 = b0.xzyw + s0.xzyw * sh.xxyy;
    vec4 a1 = b1.xzyw + s1.xzyw * sh.zzww;
    vec3 p0 = vec3(a0.xy, h.x);
    vec3 p1 = vec3(a0.zw, h.y);
    vec3 p2 = vec3(a1.xy, h.z);
    vec3 p3 = vec3(a1.zw, h.w);
    vec4 norm = taylorInvSqrt(vec4(dot(p0,p0),dot(p1,p1),dot(p2,p2),dot(p3,p3)));
    p0 *= norm.x; p1 *= norm.y; p2 *= norm.z; p3 *= norm.w;
    vec4 m = max(0.6 - vec4(dot(x0,x0),dot(x1,x1),dot(x2,x2),dot(x3,x3)), 0.0);
    m = m * m;
    return 42.0 * dot(m*m, vec4(dot(p0,x0),dot(p1,x1),dot(p2,x2),dot(p3,x3)));
}

// ---- FBM (fractal Brownian motion) --------------------------

float fbm2D(vec2 p, int octaves, float lacunarity, float gain) {
    float value = 0.0;
    float amp   = 0.5;
    float freq  = 1.0;
    float maxVal = 0.0;
    for (int i = 0; i < octaves; i++) {
        value  += amp * valueNoise2D(p * freq);
        maxVal += amp;
        freq   *= lacunarity;
        amp    *= gain;
    }
    return value / maxVal;
}

float fbm3D(vec3 p, int octaves, float lacunarity, float gain) {
    float value = 0.0;
    float amp   = 0.5;
    float freq  = 1.0;
    float maxVal = 0.0;
    for (int i = 0; i < octaves; i++) {
        value  += amp * valueNoise3D(p * freq);
        maxVal += amp;
        freq   *= lacunarity;
        amp    *= gain;
    }
    return value / maxVal;
}

// Domain-warped FBM (more turbulent)
float fbmWarp3D(vec3 p, int oct) {
    vec3 q = vec3(fbm3D(p,             3, 2.0, 0.5),
                  fbm3D(p + vec3(5.2), 3, 2.0, 0.5),
                  fbm3D(p + vec3(1.3), 3, 2.0, 0.5));
    return fbm3D(p + 1.5 * q, oct, 2.0, 0.5);
}

// ---- Voronoi (cellular noise) -------------------------------

float voronoi2D(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    float minDist = 8.0;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            vec2 neighbor = vec2(float(x), float(y));
            vec2 point    = hash22(i + neighbor);
            point = 0.5 + 0.5 * sin(float(y) * 0.1 + point * 6.2831);
            vec2 diff  = neighbor + point - f;
            minDist = min(minDist, dot(diff, diff));
        }
    }
    return sqrt(minDist);
}

// ---- Caustic pattern ----------------------------------------
float causticPattern(vec2 uv, float time) {
    float c = 0.0;
    for (int i = 0; i < 3; i++) {
        float fi = float(i);
        c += 0.5 / (1.0 + 30.0 * pow(voronoi2D(uv * (1.5 + fi * 0.7)
             + vec2(sin(time * 0.3 + fi), cos(time * 0.2 - fi)) * 0.5), 2.0));
    }
    return clamp(c, 0.0, 1.0);
}

// ---- Wind displacement (for vertex animation) ---------------
vec3 windOffset(vec3 worldPos, float time, float strength) {
    float wave = sin(worldPos.x * 0.5 + time * 1.2)
               + sin(worldPos.z * 0.7 + time * 0.9)
               + fbm2D(worldPos.xz * 0.2 + vec2(time * 0.1), 2, 2.0, 0.5) * 2.0 - 1.0;
    return vec3(wave * 0.05 * strength, 0.0, wave * 0.03 * strength);
}

#endif // NOISE_GLSL
