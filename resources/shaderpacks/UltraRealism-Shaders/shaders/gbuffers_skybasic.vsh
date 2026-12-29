// =============================================================
//  UltraRealism Shaders — gbuffers_skybasic.vsh (sky/horizon)
// =============================================================
#version 330 core

#include "/include/settings.glsl"

uniform mat4 gbufferModelView;
uniform mat4 gbufferProjection;

in vec3 vaPosition;
in vec4 vaColor;

out vec4 vertexColor;
out vec3 viewDir;

void main() {
    vertexColor = vaColor;
    viewDir     = normalize(vaPosition);
    gl_Position = gbufferProjection * gbufferModelView * vec4(vaPosition, 1.0);
    gl_Position.z = gl_Position.w;  // render at far plane
}
