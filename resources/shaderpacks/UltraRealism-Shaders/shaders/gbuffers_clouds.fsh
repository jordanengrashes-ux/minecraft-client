// =============================================================
//  UltraRealism Shaders — gbuffers_clouds.fsh
// =============================================================
#version 330 core

#include "/include/settings.glsl"
#include "/include/utils.glsl"

uniform sampler2D gtexture;
uniform vec3 sunPosition;

in vec2 texCoord;
in vec4 vertexColor;
in vec3 worldPos;

/* DRAWBUFFERS:6 */
layout(location = 0) out vec4 outCloud;

void main() {
#if CLOUD_TYPE == 2
    // Vanilla cloud style
    vec4 tex = texture(gtexture, texCoord);
    if (tex.a < 0.1) discard;

    float sunH = normalize(sunPosition).y;
    vec3 sunTint = mix(vec3(1.0, 0.4, 0.1), vec3(1.0), clamp(sunH * 3.0, 0.0, 1.0));
    outCloud = vec4(tex.rgb * sunTint, tex.a);
#else
    // Procedural clouds handled in composite; pass-through here
    discard;
#endif
}
