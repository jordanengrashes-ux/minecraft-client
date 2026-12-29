// =============================================================
//  UltraRealism Shaders — gbuffers_terrain.vsh
//  Main terrain geometry: PBR attributes + waving animation
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"
#include "/include/noise.glsl"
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
in vec4 at_tangent;      // xyz=tangent, w=handedness
in vec4 mc_Entity;       // x=block ID (Optifine format)

out vec2  texCoord;
out vec2  lightmapCoord;
out vec4  vertexColor;
out vec3  viewNormal;
out vec3  viewTangent;
out float tangentHandedness;
out vec3  worldPos;
out vec2  screenPos;
out float materialID;    // passed to fsh for special handling

void main() {
    // ---- World position -------------------------------------
    worldPos = vaPosition + cameraPosition;

    float blockID = mc_Entity.x;
    materialID    = 0.0;

    // ---- Material flags -------------------------------------
    bool isLeaf   = (blockID == 18.0  || blockID == 161.0);
    bool isGrass  = (blockID == 31.0  || blockID == 175.0 || blockID == 32.0);
    bool isWater  = (blockID == 8.0   || blockID == 9.0);
    bool isEmissive = (blockID >= 50.0 && blockID <= 52.0)  // torches, fire
                    || blockID == 89.0   // glowstone
                    || blockID == 169.0  // sea lantern
                    || blockID == 124.0; // redstone lamp

    if (isWater)     materialID = MAT_WATER;
    if (isEmissive)  materialID = MAT_EMISSIVE;

    // ---- Wind animation -------------------------------------
    float windFactor = WIND_STRENGTH;
#if WIND_AFFECTED_BY_RAIN == 1
    windFactor += rainStrength * 1.5;
#endif

#if WAVING_LEAVES == 1
    if (isLeaf) {
        vec3 off = windOffset(worldPos, frameTimeCounter * WIND_SPEED, windFactor * 0.6);
        worldPos += off;
    }
#endif

#if WAVING_GRASS == 1
    if (isGrass && vaColor.a > 0.5) {   // upper half of tall grass
        vec3 off = windOffset(worldPos, frameTimeCounter * WIND_SPEED, windFactor);
        worldPos += off;
    }
#endif

#if WAVING_WATER == 1
    if (isWater) {
        worldPos.y += getWaterHeight(worldPos, frameTimeCounter);
        materialID  = MAT_WATER;
    }
#endif

    // ---- Transform ------------------------------------------
    vec4 viewPos = gbufferModelView * gbufferModelViewInverse
                   * vec4(worldPos - cameraPosition, 1.0);

    // Normal / tangent to view space
    mat3 normalMat = mat3(gbufferModelView);
    viewNormal     = normalize(normalMat * vaNormal);
    viewTangent    = normalize(normalMat * at_tangent.xyz);
    tangentHandedness = at_tangent.w;

    texCoord       = vaUV0;
    lightmapCoord  = vec2(vaUV2) / 240.0;
    vertexColor    = vaColor;

    gl_Position    = gbufferProjection * viewPos;
    screenPos      = gl_Position.xy / gl_Position.w * 0.5 + 0.5;
}
