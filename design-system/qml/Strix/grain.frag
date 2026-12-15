// The grain of Surface.qml, on the graphics card: a fine noise of light and dark specks over a
// plate, cut to its rounded corners. It stands still and is drawn in one pass, without a texture
// and without a layer.
// Compiled with: qsb --qt6 -o grain.frag.qsb grain.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float strength;
    float radius;
    vec2 size;
};

float hash(vec2 p) {
    vec3 q = fract(vec3(p.xyx) * 0.1031);
    q += dot(q, q.yzx + 33.33);
    return fract((q.x + q.y) * q.z);
}

void main() {
    vec2 p = qt_TexCoord0 * size;
    // Distance to the edge of the rounded plate, negative inside
    vec2 d = abs(p - 0.5 * size) - 0.5 * size + radius;
    float edge = length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - radius;
    float inside = 1.0 - smoothstep(-1.0, 0.0, edge);
    float n = hash(floor(p));
    // Half of the specks are light, half dark, most of them faint
    float a = strength * abs(2.0 * n - 1.0) * inside * qt_Opacity;
    fragColor = vec4(vec3(step(0.5, n)) * a, a);
}
