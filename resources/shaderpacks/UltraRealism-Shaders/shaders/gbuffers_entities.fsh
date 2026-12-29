// =============================================================
//  UltraRealism Shaders — gbuffers_entities.fsh
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"
#include "/include/lighting.glsl"

uniform sampler2D gtexture;
uniform sampler2D normals;
uniform sampler2D specular;
uniform float     alphaTestRef;

in vec2  texCoord;
in vec2  lightmapCoord;
in vec4  vertexColor;
in vec3  viewNormal;
in vec3  viewTangent;
in float tangentHandedness;

/* DRAWBUFFERS:0123 */
layout(location = 0) out vec4 outAlbedo;
layout(location = 1) out vec4 outNormal;
layout(location = 2) out vec4 outMaterial;
layout(location = 3) out vec4 outLightmap;

void main() {
    vec4 albedo = texture(gtexture, texCoord) * vertexColor;
    if (albedo.a < alphaTestRef) discard;
    albedo.rgb  = sRGBToLinear(albedo.rgb);

    vec3 normalTex = texture(normals, texCoord).rgb * 2.0 - 1.0;
    normalTex.z    = sqrt(max(1.0 - dot(normalTex.xy, normalTex.xy), 0.0));
    vec3 T  = normalize(viewTangent);
    vec3 N  = normalize(viewNormal);
    T       = normalize(T - dot(T, N) * N);
    vec3 B  = cross(N, T) * tangentHandedness;
    N       = mat3(T, B, N) * normalize(normalTex);
    if (!gl_FrontFacing) N = -N;

    vec4 spec    = texture(specular, texCoord);
    float rough  = spec.r;
    float metal  = spec.g > 0.9 ? 1.0 : 0.0;
    float emis   = spec.b;

    outAlbedo   = vec4(albedo.rgb, 1.0);
    outNormal   = vec4(octEncode(N), rough, metal > 0.5 ? spec.g : 0.04);
    outMaterial = vec4(metal, emis, MAT_DEFAULT, 0.0);
    outLightmap = vec4(lightmapCoord, 0.0, 1.0);
}
