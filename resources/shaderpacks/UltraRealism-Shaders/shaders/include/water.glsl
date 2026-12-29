// =============================================================
//  UltraRealism Shaders — include/water.glsl
//  Wave normal generation, caustics, foam, refraction
// =============================================================
#ifndef WATER_GLSL
#define WATER_GLSL

#include "/include/settings.glsl"
#include "/include/noise.glsl"
#include "/include/utils.glsl"

// ---- Gerstner wave ------------------------------------------
struct GerstnerWave {
    vec2  dir;
    float steepness;
    float wavelength;
};

vec3 gerstnerWave(GerstnerWave w, vec3 p, float time, inout vec3 tangent, inout vec3 binormal) {
    float k    = TAU / w.wavelength;
    float c    = sqrt(9.8 / k);              // phase speed
    float f    = k * (dot(w.dir, p.xz) - c * time);
    float a    = w.steepness / k;

    vec2  wdir = normalize(w.dir);
    tangent   += vec3(-wdir.x * wdir.x * w.steepness * sin(f),
                       wdir.x * w.steepness * cos(f),
                      -wdir.x * wdir.y * w.steepness * sin(f));
    binormal  += vec3(-wdir.x * wdir.y * w.steepness * sin(f),
                       wdir.y * w.steepness * cos(f),
                      -wdir.y * wdir.y * w.steepness * sin(f));

    return vec3(wdir.x * a * cos(f), a * sin(f), wdir.y * a * cos(f));
}

// ---- Compute water surface normal from Gerstner waves -------
vec3 getWaterNormal(vec3 worldPos, float time, float rain) {
    float windFactor = 1.0;
#if WIND_AFFECTED_BY_RAIN == 1
    windFactor += rain * 1.5;
#endif
    float waveAmp = WAVE_STRENGTH * windFactor;
    float waveSpd = WAVE_SPEED * time;

    GerstnerWave waves[4];
    waves[0] = GerstnerWave(vec2(1.0, 0.6), 0.25 * waveAmp, 12.0);
    waves[1] = GerstnerWave(vec2(0.0, 1.0), 0.20 * waveAmp, 8.0);
    waves[2] = GerstnerWave(vec2(0.7, 0.7), 0.15 * waveAmp, 5.0);
    waves[3] = GerstnerWave(vec2(-0.5, 0.8), 0.10 * waveAmp, 3.0);

    vec3 tangent  = vec3(1.0, 0.0, 0.0);
    vec3 binormal = vec3(0.0, 0.0, 1.0);
    vec3 p        = worldPos;

    for (int i = 0; i < 4; i++) {
        waves[i].wavelength /= float(i + 1) * 0.5 + 0.5;
        gerstnerWave(waves[i], p, waveSpd, tangent, binormal);
    }

    // Add small detail ripples
    float detail = fbm2D(worldPos.xz * 0.4 + vec2(waveSpd * 0.3), 3, 2.1, 0.5);
    vec3  normal  = normalize(cross(binormal, tangent));
    normal.xz    += (detail * 2.0 - 1.0) * 0.08 * waveAmp;

    return normalize(normal);
}

// ---- Vertex displacement (for vertex shader) ----------------
float getWaterHeight(vec3 worldPos, float time) {
    float h = 0.0;
    float waveSpd = WAVE_SPEED * time;

    h += sin(worldPos.x * 0.3 + waveSpd * 1.1) * 0.12;
    h += sin(worldPos.z * 0.4 + waveSpd * 0.8) * 0.08;
    h += sin((worldPos.x + worldPos.z) * 0.25 + waveSpd * 0.6) * 0.06;
    h += fbm2D(worldPos.xz * 0.2 + vec2(waveSpd * 0.1), 2, 2.0, 0.5) * 0.05 - 0.025;

    return h * WAVE_STRENGTH;
}

// ---- Water color / absorption -------------------------------
vec3 waterAbsorption(float depth, float clarity) {
    // Water absorbs red fastest, blue last
    vec3 absorption = vec3(0.45, 0.06, 0.01);
    return exp(-absorption * depth * (1.0 - clarity + 0.1));
}

vec3 waterColor(vec3 sceneColor, float depth, float clarity) {
    vec3 absorbed   = waterAbsorption(depth, clarity);
    vec3 waterTint  = vec3(0.05, 0.25, 0.35);
    return mix(waterTint, sceneColor * absorbed, absorbed);
}

// ---- Foam ---------------------------------------------------
float foamMask(vec2 worldXZ, float shoreDist, float time) {
#if WATER_FOAM == 0
    return 0.0;
#endif
    float foam = valueNoise2D(worldXZ * 3.0 + vec2(time * 0.5, 0.0));
    foam       = smoothstep(0.4, 0.7, foam);
    return foam * smoothstep(0.5, 0.0, shoreDist);  // fade away from shore
}

// ---- Rain puddle reflection mask ----------------------------
float puddleMask(vec3 worldPos, vec3 N, float rain) {
#if RAIN_PUDDLES == 0
    return 0.0;
#endif
    // Only form on mostly-flat surfaces
    float flatness = smoothstep(0.7, 0.95, N.y);
    // Puddle pattern via noise
    float pattern = valueNoise2D(worldPos.xz * 0.5);
    pattern = smoothstep(0.35, 0.6, pattern);
    return flatness * pattern * rain;
}

// ---- Underwater caustic -------------------------------------
vec3 underwaterCaustics(vec3 worldPos, vec3 sunDir, float time) {
#if CAUSTICS == 0
    return vec3(0.0);
#endif
    float c = causticPattern(worldPos.xz * 0.4, time * 0.8);
    // Modulate by light direction (caustics are brightest on flat bottoms)
    float lightAtten = max(sunDir.y, 0.0);
    return vec3(0.5, 0.8, 1.0) * c * 1.5 * lightAtten;
}

// ---- Determine if block ID is water (MC block IDs) ----------
// LabPBR uses material flags in specular.b for Optifine
bool isWaterSurface(float matID) {
    return abs(matID - MAT_WATER) < 0.1;
}

#endif // WATER_GLSL
