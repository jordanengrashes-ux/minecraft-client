// =============================================================
//  UltraRealism Shaders — shadow.fsh
//  Shadow map fragment pass — outputs color for tinted shadows
// =============================================================
#version 330 core

#include "/include/settings.glsl"

uniform sampler2D gtexture;
uniform float alphaTestRef;

in vec2  shadowTexCoord;
in vec4  shadowVertexColor;
in float shadowIsTranslucent;

/* DRAWBUFFERS:0 */
layout(location = 0) out vec4 shadowColorOut;

void main() {
    vec4 albedo = texture(gtexture, shadowTexCoord) * shadowVertexColor;

    if (albedo.a < alphaTestRef) discard;

    // Output RGBA: RGB = light tint through glass, A = opacity
#if COLORED_SHADOWS == 1
    shadowColorOut = vec4(albedo.rgb, albedo.a);
#else
    shadowColorOut = vec4(1.0);
#endif
}
