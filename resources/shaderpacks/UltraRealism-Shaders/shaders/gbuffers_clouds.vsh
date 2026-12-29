// =============================================================
//  UltraRealism Shaders — gbuffers_clouds.vsh (vanilla clouds)
// =============================================================
#version 330 core

uniform mat4 gbufferModelView;
uniform mat4 gbufferProjection;

in vec3 vaPosition;
in vec4 vaColor;
in vec2 vaUV0;

out vec2 texCoord;
out vec4 vertexColor;
out vec3 worldPos;

void main() {
    texCoord    = vaUV0;
    vertexColor = vaColor;
    worldPos    = vaPosition;
    gl_Position = gbufferProjection * gbufferModelView * vec4(vaPosition, 1.0);
}
