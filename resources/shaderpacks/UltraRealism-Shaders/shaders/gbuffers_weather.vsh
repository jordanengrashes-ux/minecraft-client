// =============================================================
//  UltraRealism Shaders — gbuffers_weather.vsh (rain/snow)
// =============================================================
#version 330 core

uniform mat4 gbufferModelView;
uniform mat4 gbufferProjection;

in vec3  vaPosition;
in vec4  vaColor;
in vec2  vaUV0;
in ivec2 vaUV2;

out vec2 texCoord;
out vec2 lightmapCoord;
out vec4 vertexColor;

void main() {
    texCoord      = vaUV0;
    lightmapCoord = vec2(vaUV2) / 240.0;
    vertexColor   = vaColor;
    gl_Position   = gbufferProjection * gbufferModelView * vec4(vaPosition, 1.0);
}
