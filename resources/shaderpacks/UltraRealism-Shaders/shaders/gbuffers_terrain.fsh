// =============================================================
//  UltraRealism Shaders — gbuffers_terrain.fsh
//  GBuffer output: albedo, normals, PBR material data
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"
#include "/include/lighting.glsl"

uniform sampler2D gtexture;
uniform sampler2D normals;
uniform sampler2D specular;
uniform sampler2D lightmap;
uniform float     alphaTestRef;
uniform float     rainStrength;

in vec2  texCoord;
in vec2  lightmapCoord;
in vec4  vertexColor;
in vec3  viewNormal;
in vec3  viewTangent;
in float tangentHandedness;
in vec3  worldPos;
in vec2  screenPos;
in float materialID;

/* DRAWBUFFERS:0123 */
layout(location = 0) out vec4 outAlbedo;    // colortex0: albedo + AO
layout(location = 1) out vec4 outNormal;    // colortex1: oct normal, roughness, F0
layout(location = 2) out vec4 outMaterial;  // colortex2: metallic, emissive, matID, SSS
layout(location = 3) out vec4 outLightmap;  // colortex3: lightmap uv + matID

void main() {
    // ---- Albedo ---------------------------------------------
    vec4 albedo = texture(gtexture, texCoord) * vertexColor;
    if (albedo.a < alphaTestRef) discard;

    albedo.rgb = sRGBToLinear(albedo.rgb);

    // ---- Lightmap AO ----------------------------------------
    vec2 lm     = lightmapCoord;
    float ao    = texture(lightmap, lm).g;

    // ---- LabPBR normal map ----------------------------------
    vec3 normalTex = texture(normals, texCoord).rgb * 2.0 - 1.0;
    normalTex.z    = sqrt(max(1.0 - dot(normalTex.xy, normalTex.xy), 0.0));
    normalTex      = normalize(normalTex);

    // Build TBN matrix
    vec3 T     = normalize(viewTangent);
    vec3 N     = normalize(viewNormal);
    T          = normalize(T - dot(T, N) * N);  // Gram-Schmidt
    vec3 B     = cross(N, T) * tangentHandedness;
    mat3 TBN   = mat3(T, B, N);

    vec3 viewN = TBN * normalTex;
    if (!gl_FrontFacing) viewN = -viewN;

    // ---- LabPBR specular map --------------------------------
    // LabPBR layout: R=roughness, G=metallic/F0, B=emissive, A=SSS/porosity
    vec4 spec = texture(specular, texCoord);

#if PBR_ENABLED == 1
    float roughness = spec.r;
    float metallic  = spec.g > 0.9 ? 1.0 : 0.0;   // metals have G > 0.9
    float F0raw     = spec.g;                        // non-metals: F0 = G * 0.04
    float emissive  = spec.b;
    float sss       = spec.a;
#else
    float roughness = 0.8;
    float metallic  = 0.0;
    float F0raw     = 0.04;
    float emissive  = (materialID == MAT_EMISSIVE) ? 1.0 : 0.0;
    float sss       = 0.0;
#endif

    // Override for known emissive materials
    if (materialID == MAT_EMISSIVE) emissive = max(emissive, 0.9);

    // ---- Wetness --------------------------------------------
#if WET_SURFACES == 1
    float porosity = spec.a;  // LabPBR: low alpha = porous (holds water)
    applyWetness(albedo.rgb, roughness, rainStrength, porosity);
#endif

    // ---- GBuffer output -------------------------------------
    outAlbedo   = vec4(albedo.rgb, ao);
    outNormal   = vec4(octEncode(viewN), roughness,
                       metallic > 0.5 ? F0raw : 0.04);
    outMaterial = vec4(metallic, emissive, materialID, sss);
    outLightmap = vec4(lm, 0.0, 1.0);
}
