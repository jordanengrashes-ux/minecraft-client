// =============================================================
//  UltraRealism Shaders — gbuffers_skytextured.fsh
//  Vanilla sun/moon texture (blended with procedural sky)
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"

uniform sampler2D gtexture;

in vec2 texCoord;
in vec4 vertexColor;

/* DRAWBUFFERS:6 */
layout(location = 0) out vec4 outSky;

void main() {
    vec4 tex = texture(gtexture, texCoord) * vertexColor;
    if (tex.a < 0.05) discard;

    // Apply sRGB conversion
    outSky = vec4(sRGBToLinear(tex.rgb) * tex.a * 2.0, tex.a);
}
