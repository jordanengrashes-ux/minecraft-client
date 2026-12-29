// =============================================================
//  UltraRealism Shaders — gbuffers_water.fsh
//  Water surface: animated normals, foam mask, PBR material
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"
#include "/include/lighting.glsl"
#include "/include/water.glsl"

uniform sampler2D gtexture;
uniform sampler2D normals;
uniform sampler2D specular;
uniform mat4      gbufferModelView;
uniform float     frameTimeCounter;
uniform float     rainStrength;

in vec2  texCoord;
in vec2  lightmapCoord;
in vec4  vertexColor;
in vec3  viewNormal;
in vec3  viewTangent;
in float tangentHandedness;
in vec3  worldPos;
in float isWater;

/* DRAWBUFFERS:0123 */
layout(location = 0) out vec4 outAlbedo;
layout(location = 1) out vec4 outNormal;
layout(location = 2) out vec4 outMaterial;
layout(location = 3) out vec4 outLightmap;

void main() {
    vec4 albedo = texture(gtexture, texCoord) * vertexColor;
    if (albedo.a < 0.01) discard;
    albedo.rgb  = sRGBToLinear(albedo.rgb);

    float roughness, metallic, emissive, sss;
    vec3  N;

    if (isWater > 0.5) {
        // ---- Animated water normal --------------------------
        N         = getWaterNormal(worldPos, frameTimeCounter, rainStrength);
        // Transform to view space
        mat3 normalMat = mat3(gbufferModelView);
        N         = normalize(normalMat * N);
        roughness = 0.03;
        metallic  = 0.0;
        emissive  = 0.0;
        sss       = 0.0;

        // Water base color (tinted blue-green)
        albedo.rgb = vec3(0.02, 0.08, 0.12);
        albedo.a   = 0.85;

        // Foam at edges
        float foam = foamMask(worldPos.xz, 0.3, frameTimeCounter);
        albedo.rgb = mix(albedo.rgb, vec3(0.9, 0.95, 1.0), foam);
    } else {
        // ---- Non-water translucent (glass, ice, etc.) -------
        vec3 normalTex = texture(normals, texCoord).rgb * 2.0 - 1.0;
        normalTex.z    = sqrt(max(1.0 - dot(normalTex.xy, normalTex.xy), 0.0));
        vec3 T = normalize(viewTangent);
        vec3 Nv = normalize(viewNormal);
        T = normalize(T - dot(T, Nv) * Nv);
        vec3 B = cross(Nv, T) * tangentHandedness;
        N = mat3(T, B, Nv) * normalize(normalTex);

        vec4 spec = texture(specular, texCoord);
        roughness = spec.r;
        metallic  = 0.0;
        emissive  = spec.b;
        sss       = spec.a;
    }

    if (!gl_FrontFacing) N = -N;

    outAlbedo   = vec4(albedo.rgb, albedo.a);
    outNormal   = vec4(octEncode(N), roughness, 0.04);
    outMaterial = vec4(metallic, emissive,
                       isWater > 0.5 ? MAT_WATER : MAT_DEFAULT, sss);
    outLightmap = vec4(lightmapCoord, 0.0, 1.0);
}
