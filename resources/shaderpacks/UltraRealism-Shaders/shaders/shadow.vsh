// =============================================================
//  UltraRealism Shaders — shadow.vsh
//  Shadow map geometry pass (from sun/moon perspective)
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"
#include "/include/noise.glsl"

uniform mat4  shadowModelView;
uniform mat4  shadowProjection;
uniform vec3  cameraPosition;
uniform float frameTimeCounter;
uniform float rainStrength;

in vec3 vaPosition;
in vec4 vaColor;
in vec2 vaUV0;
in vec3 vaNormal;
// at_tangent.w encodes handedness; mc_Entity.x is block ID
in vec4 mc_Entity;

out vec2  shadowTexCoord;
out vec4  shadowVertexColor;
out float shadowIsTranslucent;

void main() {
    vec3 worldPos = vaPosition + cameraPosition;

    // ---- Vertex animation (leaves / grass) ------------------
    float blockID  = mc_Entity.x;
    bool isLeaf    = (blockID == 18.0 || blockID == 161.0 || blockID == 1001.0);
    bool isGrass   = (blockID == 31.0 || blockID == 175.0 || blockID == 1002.0);
    bool isWaterV  = (blockID == 8.0  || blockID == 9.0);

    float windFactor = WIND_STRENGTH;
#if WIND_AFFECTED_BY_RAIN == 1
    windFactor += rainStrength * 1.5;
#endif

#if WAVING_LEAVES == 1
    if (isLeaf) {
        vec3 wOff = windOffset(worldPos, frameTimeCounter * WIND_SPEED, windFactor * 0.5);
        worldPos += wOff;
    }
#endif
#if WAVING_GRASS == 1
    if (isGrass && vaPosition.y > 0.1) {
        vec3 wOff = windOffset(worldPos, frameTimeCounter * WIND_SPEED, windFactor * 0.8);
        worldPos += wOff * vaColor.a;   // use vertex alpha for height weighting
    }
#endif

    shadowTexCoord       = vaUV0;
    shadowVertexColor    = vaColor;
    shadowIsTranslucent  = (blockID > 7000.0) ? 1.0 : 0.0; // custom flag

    vec4 shadowClip = shadowProjection * shadowModelView * vec4(worldPos, 1.0);

    // ---- Shadow distortion (same function as in shadows.glsl) ---
    float distort = shadowDistortion(shadowClip.xy / shadowClip.w);
    shadowClip.xy /= distort;
    shadowClip.z  *= 0.5;

    gl_Position = shadowClip;
}
