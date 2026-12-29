// =============================================================
//  UltraRealism Shaders — gbuffers_weather.fsh (rain/snow)
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"

uniform sampler2D gtexture;

in vec2 texCoord;
in vec2 lightmapCoord;
in vec4 vertexColor;

/* DRAWBUFFERS:0123 */
layout(location = 0) out vec4 outAlbedo;
layout(location = 1) out vec4 outNormal;
layout(location = 2) out vec4 outMaterial;
layout(location = 3) out vec4 outLightmap;

void main() {
    vec4 albedo = texture(gtexture, texCoord) * vertexColor;
    if (albedo.a < 0.02) discard;

    // Rain streaks — slightly blue-tinted
    albedo.rgb  = vec3(0.7, 0.8, 1.0) * albedo.a;

    outAlbedo   = vec4(albedo.rgb, albedo.a * 0.5);
    outNormal   = vec4(0.5, 0.5, 0.8, 0.04);
    outMaterial = vec4(0.0);
    outLightmap = vec4(lightmapCoord, 0.0, 1.0);
}
