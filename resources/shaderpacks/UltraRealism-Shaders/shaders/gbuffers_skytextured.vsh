// =============================================================
//  UltraRealism Shaders — gbuffers_skytextured.vsh (sun/moon texture)
// =============================================================
#version 330 core

uniform mat4 gbufferModelView;
uniform mat4 gbufferProjection;

in vec3 vaPosition;
in vec4 vaColor;
in vec2 vaUV0;

out vec2 texCoord;
out vec4 vertexColor;

void main() {
    texCoord    = vaUV0;
    vertexColor = vaColor;
    gl_Position = gbufferProjection * gbufferModelView * vec4(vaPosition, 1.0);
    gl_Position.z = gl_Position.w;
}
