// =============================================================
//  UltraRealism Shaders — include/uniforms.glsl
//  Shared uniform declarations (Iris/Optifine compatible)
// =============================================================
#ifndef UNIFORMS_GLSL
#define UNIFORMS_GLSL

// ---- Transform matrices -------------------------------------
uniform mat4 gbufferModelView;
uniform mat4 gbufferProjection;
uniform mat4 gbufferModelViewInverse;
uniform mat4 gbufferProjectionInverse;
uniform mat4 gbufferPreviousModelView;
uniform mat4 gbufferPreviousProjection;
uniform mat4 shadowModelView;
uniform mat4 shadowProjection;
uniform mat4 shadowModelViewInverse;
uniform mat4 shadowProjectionInverse;

// ---- Camera -------------------------------------------------
uniform vec3  cameraPosition;
uniform vec3  previousCameraPosition;

// ---- Screen -------------------------------------------------
uniform float viewWidth;
uniform float viewHeight;
uniform vec2  texelSize;    // 1.0 / viewSize (Iris provides this)

// ---- Time ---------------------------------------------------
uniform float frameTimeCounter;     // seconds since load
uniform int   frameCounter;
uniform float sunAngle;             // 0..1  (0 = sunrise, 0.25 = noon)
uniform int   worldTime;            // 0..23999
uniform int   worldDay;

// ---- Weather ------------------------------------------------
uniform float rainStrength;
uniform float thunderStrength;

// ---- Lighting / sky -----------------------------------------
uniform vec3  sunPosition;              // view space
uniform vec3  moonPosition;             // view space
uniform vec3  shadowLightPosition;      // view space (dominant light)
uniform vec3  upPosition;               // view space up direction
uniform vec3  skyColor;
uniform vec3  fogColor;
uniform float fogStart;
uniform float fogEnd;
uniform int   isEyeInWater;            // 0=air, 1=water, 2=lava
uniform float nightVision;
uniform float blindness;
uniform float darknessFactor;          // darkness effect strength

// ---- Dimension / biome --------------------------------------
uniform int   dimension;               // 0=overworld, -1=nether, 1=end
// Iris provides "isNether" and "isEnd" via this uniform

// ---- Atlas / textures (gbuffer programs) --------------------
uniform sampler2D gtexture;         // block / entity albedo
uniform sampler2D normals;          // LabPBR normal map
uniform sampler2D specular;         // LabPBR specular/PBR map
uniform sampler2D lightmap;         // lightmap (sky + block light)
uniform sampler2D shadowtex0;       // shadow depth (all geometry)
uniform sampler2D shadowtex1;       // shadow depth (opaque only)
uniform sampler2D shadowcolor0;     // colored shadow tint
uniform sampler2D noisetex;         // 64x64 RGBA noise (Iris auto-provides)

// ---- Composite (deferred) colortex inputs -------------------
uniform sampler2D colortex0;    // albedo + ao
uniform sampler2D colortex1;    // normal + roughness + F0
uniform sampler2D colortex2;    // metallic + emissive + matID + SSS
uniform sampler2D colortex3;    // translucent color
uniform sampler2D colortex4;    // TAA history
uniform sampler2D colortex5;    // velocity
uniform sampler2D colortex6;    // lit scene
uniform sampler2D colortex7;    // bloom

// ---- Depth buffers ------------------------------------------
uniform sampler2D depthtex0;    // depth with translucents
uniform sampler2D depthtex1;    // opaque-only depth
uniform sampler2D depthtex2;    // depth without hand

// ---- Iris texture atlas metadata ----------------------------
uniform ivec2 atlasSize;

// ---- Near / far clip ----------------------------------------
uniform float near;
uniform float far;

// ---- Hand / GUI flags ---------------------------------------
uniform int heldItemId;
uniform int heldBlockLightValue;
uniform int heldItemId2;
uniform int heldBlockLightValue2;

// ---- Entity / block rendering flags (set by Iris) -----------
uniform float alphaTestRef;

// ---- Moon phase (0-7) ---------------------------------------
uniform int moonPhase;

#endif // UNIFORMS_GLSL
