// =============================================================
//  UltraRealism Shaders — gbuffers_basic.fsh
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"

uniform sampler2D gtexture;
uniform float     alphaTestRef;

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
    if (albedo.a < alphaTestRef) discard;

    outAlbedo   = vec4(sRGBToLinear(albedo.rgb), albedo.a);
    outNormal   = vec4(0.5, 0.5, 0.5, 0.04);   // flat-shaded
    outMaterial = vec4(0.0);
    outLightmap = vec4(lightmapCoord, 0.0, 1.0);
}
