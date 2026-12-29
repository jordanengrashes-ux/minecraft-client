// composite1.vsh — shared fullscreen quad (SSR pass)
#version 330 core
in vec3 vaPosition;
out vec2 texCoord;
void main() {
    texCoord    = vaPosition.xy;
    gl_Position = vec4(vaPosition.xy * 2.0 - 1.0, 0.0, 1.0);
}
