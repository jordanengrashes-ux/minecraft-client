// =============================================================
//  UltraRealism Shaders — gbuffers_water.vsh
//  Water and translucent geometry with wave displacement
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"
#include "/include/water.glsl"

uniform mat4  gbufferModelView;
uniform mat4  gbufferProjection;
uniform mat4  gbufferModelViewInverse;
uniform vec3  cameraPosition;
uniform float frameTimeCounter;
uniform float rainStrength;

in vec3 vaPosition;
in vec4 vaColor;
in vec2 vaUV0;
in ivec2 vaUV2;
in vec3 vaNormal;
in vec4 at_tangent;
in vec4 mc_Entity;

out vec2  texCoord;
out vec2  lightmapCoord;
out vec4  vertexColor;
out vec3  viewNormal;
out vec3  viewTangent;
out float tangentHandedness;
out vec3  worldPos;
out float isWater;

void main() {
    worldPos = vaPosition + cameraPosition;

    float blockID = mc_Entity.x;
    isWater = (blockID == 8.0 || blockID == 9.0) ? 1.0 : 0.0;

#if WAVING_WATER == 1
    if (isWater > 0.5) {
        worldPos.y += getWaterHeight(worldPos, frameTimeCounter);
    }
#endif

    vec4 viewPos = gbufferModelView * gbufferModelViewInverse
                   * vec4(worldPos - cameraPosition, 1.0);

    mat3 normalMat    = mat3(gbufferModelView);
    viewNormal        = normalize(normalMat * vaNormal);
    viewTangent       = normalize(normalMat * at_tangent.xyz);
    tangentHandedness = at_tangent.w;

    texCoord      = vaUV0;
    lightmapCoord = vec2(vaUV2) / 240.0;
    vertexColor   = vaColor;

    gl_Position   = gbufferProjection * viewPos;
}
