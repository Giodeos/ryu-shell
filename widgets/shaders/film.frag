#version 440
layout(location = 0) in vec2 uv;
layout(location = 1) in float shade;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float flatW;
    float flatH;
    float unit;
    float itemW;
    float itemH;
    float grow;
};

layout(binding = 1) uniform sampler2D source;

void main() {
    vec4 c = texture(source, uv);
    // Sombra suave donde la cinta se dobla
    c.rgb *= 1.0 - 0.9 * shade;
    fragColor = c * qt_Opacity;
}
