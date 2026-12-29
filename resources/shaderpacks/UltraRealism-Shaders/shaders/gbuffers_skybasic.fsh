// =============================================================
//  UltraRealism Shaders — gbuffers_skybasic.fsh
//  Renders procedural sky into colortex6 directly
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"
#include "/include/sky.glsl"
#include "/include/uniforms.glsl"

in vec4 vertexColor;
in vec3 viewDir;

/* DRAWBUFFERS:6 */
layout(location = 0) out vec4 outSky;

void main() {
    // ---- Compute normalized directions ----------------------
    vec3 vDir   = normalize(viewDir);
    vec3 sunDir = normalize(sunPosition);
    vec3 moonDir = normalize(moonPosition);

    // Day/night factor: 0 = day, 1 = night
    float dayNight = clamp((-sunDir.y - 0.1) / 0.4, 0.0, 1.0);

    // ---- Sky color ------------------------------------------
    vec3 sky = getSkyColor(vDir, sunDir, moonDir,
                           dayNight, frameTimeCounter, moonPhase);

    // ---- Fog blend ------------------------------------------
    sky = mix(sky, fogColor, 0.0);  // Iris handles vanilla fog separately

    outSky = vec4(sky, 1.0);
}
