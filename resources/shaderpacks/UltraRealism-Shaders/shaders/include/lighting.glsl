// =============================================================
//  UltraRealism Shaders — include/lighting.glsl
//  Cook-Torrance PBR — GGX, Smith G2, Schlick Fresnel
// =============================================================
#ifndef LIGHTING_GLSL
#define LIGHTING_GLSL

#include "/include/settings.glsl"
#include "/include/utils.glsl"

// ---- GGX normal distribution function D ---------------------
float distributionGGX(float NdotH, float roughness) {
    float a  = roughness * roughness;
    float a2 = a * a;
    float d  = NdotH * NdotH * (a2 - 1.0) + 1.0;
    return a2 / (PI * d * d + 1e-7);
}

// ---- Height-correlated Smith G2 (Heitz 2014) ----------------
float geometrySmith(float NdotV, float NdotL, float roughness) {
    float a  = roughness * roughness;
    float ggxV = NdotL * sqrt(NdotV * NdotV * (1.0 - a) + a);
    float ggxL = NdotV * sqrt(NdotL * NdotL * (1.0 - a) + a);
    return 0.5 / (ggxV + ggxL + 1e-7);
}

// ---- Schlick Fresnel ----------------------------------------
vec3 fresnelSchlick(float cosTheta, vec3 F0) {
    return F0 + (1.0 - F0) * pow5(max(1.0 - cosTheta, 0.0));
}

vec3 fresnelSchlickRoughness(float cosTheta, vec3 F0, float roughness) {
    return F0 + (max(vec3(1.0 - roughness), F0) - F0) * pow5(max(1.0 - cosTheta, 0.0));
}

// ---- Cook-Torrance specular BRDF ----------------------------
vec3 cookTorranceSpecular(float NdotL, float NdotV, float NdotH, float LdotH,
                          vec3 F0, float roughness, out vec3 F) {
    float D = distributionGGX(NdotH, roughness);
    float G = geometrySmith(NdotV, NdotL, roughness);
    F       = fresnelSchlick(LdotH, F0);
    return D * G * F;   // denominator (4 NdotV NdotL) absorbed in Smith G2
}

// ---- Lambertian diffuse with energy conservation ------------
vec3 lambertDiffuse(vec3 albedo, vec3 F, float metallic) {
    return albedo / PI * (1.0 - F) * (1.0 - metallic);
}

// ---- Full PBR direct lighting for one light source ----------
// Returns radiance (diffuse + specular) pre-multiplied by NdotL
vec3 pbrLight(vec3  N,         // surface normal (world/view)
              vec3  V,         // view direction (towards camera)
              vec3  L,         // light direction (towards light)
              vec3  albedo,    // linear albedo
              float roughness,
              float metallic,
              vec3  F0,        // reflectance at normal incidence
              vec3  radiance   // light color * attenuation
) {
    vec3 H = normalize(V + L);
    float NdotL = max(dot(N, L), 0.0);
    float NdotV = max(dot(N, V), 0.0);
    float NdotH = max(dot(N, H), 0.0);
    float LdotH = max(dot(L, H), 0.0);

    if (NdotL < 0.0001) return vec3(0.0);

    vec3 F;
    vec3 spec = cookTorranceSpecular(NdotL, NdotV, NdotH, LdotH, F0, roughness, F);
    vec3 diff = lambertDiffuse(albedo, F, metallic);

    return (diff + spec) * radiance * NdotL;
}

// ---- Ambient / IBL approximation ----------------------------
vec3 ambientPBR(vec3 N, vec3 V,
                vec3 albedo, float roughness, float metallic, vec3 F0,
                vec3 skyIrradiance,   // diffuse sky light
                vec3 envRadiance      // specular env (can be simple sky color)
) {
    float NdotV   = max(dot(N, V), 0.0);
    vec3  F       = fresnelSchlickRoughness(NdotV, F0, roughness);
    vec3  kD      = (1.0 - F) * (1.0 - metallic);
    vec3  diffuse = kD * albedo * skyIrradiance / PI;

    // Specular env approximation (no pre-filtered map needed)
    float a2 = roughness * roughness;
    vec3  specular = envRadiance * F * (1.0 - a2 * 0.5);

    return diffuse + specular;
}

// ---- Subsurface scattering approximation (translucency) -----
float sssPhase(float cosTheta) {
    // Henyey-Greenstein with g=0.7
    float g = 0.7;
    float g2 = g * g;
    return (1.0 - g2) / (4.0 * PI * pow(1.0 + g2 - 2.0 * g * cosTheta, 1.5));
}

vec3 subsurfaceApprox(vec3 albedo, float sssStrength, float LdotV, float thickness) {
    float phase = sssPhase(-LdotV);          // light shining through surface
    float atten = exp(-thickness * 5.0);     // absorption by thickness
    return albedo * sssStrength * phase * atten * vec3(1.0, 0.5, 0.2);
}

// ---- Blocklight color from color temperature ----------------
// Uses simplified blackbody and the per-pixel lightmap value
vec3 blocklightColor(float lm, float kelvin) {
    vec3 col  = colorTemperature(kelvin);
    float att = pow(lm, 4.0) * BLOCKLIGHT_STRENGTH;
    return col * att;
}

// ---- Skylight from lightmap ---------------------------------
vec3 skylightColor(float lm, vec3 skyColor) {
    float sky = pow(lm, 3.0) * AMBIENT_STRENGTH;
    return skyColor * sky;
}

// ---- Rain wetness effect (darken, increase roughness 0) -----
void applyWetness(inout vec3 albedo, inout float roughness, float rain, float porosity) {
    float wetness = rain * (1.0 - porosity);
    albedo    = albedo * (1.0 - wetness * 0.25);
    roughness = mix(roughness, roughness * 0.2, wetness);
}

#endif // LIGHTING_GLSL
