// =============================================================
//  UltraRealism Shaders — gbuffers_hand.vsh
// =============================================================
#version 330 core

#include "/include/settings.glsl"

uniform mat4 gbufferModelView;
uniform mat4 gbufferProjection;

in vec3  vaPosition;
in vec4  vaColor;
in vec2  vaUV0;
in ivec2 vaUV2;
in vec3  vaNormal;
in vec4  at_tangent;

out vec2  texCoord;
out vec2  lightmapCoord;
out vec4  vertexColor;
out vec3  viewNormal;
out vec3  viewTangent;
out float tangentHandedness;

void main() {
    vec4 viewPos   = gbufferModelView * vec4(vaPosition, 1.0);
    mat3 normalMat = mat3(gbufferModelView);

    viewNormal        = normalize(normalMat * vaNormal);
    viewTangent       = normalize(normalMat * at_tangent.xyz);
    tangentHandedness = at_tangent.w;

    texCoord      = vaUV0;
    lightmapCoord = vec2(vaUV2) / 240.0;
    vertexColor   = vaColor;

    // Slightly push hand forward to avoid z-fighting
    viewPos.z    *= 0.125;
    gl_Position   = gbufferProjection * viewPos;
}
