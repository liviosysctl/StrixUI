// A place where something will stand: a soft bar, and the light that runs over it.
// Compiled with: qsb --qt6 -o sweep.frag.qsb sweep.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    float radius;
    float at;       // where the light is, in pixels of the bar
    vec4 dim; vec4 ink;
};
void main() {
    vec2 p = qt_TexCoord0 * size, q = abs(p - size * 0.5) - size * 0.5 + radius;
    float d = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius;
    float inside = 1.0 - smoothstep(-0.9, 0.1, d);
    // It leans a little, brightest in its middle and with a long soft side
    float x = (p.x + (p.y - size.y * 0.5) * 0.18 - at) / 46.0;
    float light = 0.85 * exp(-x * x * 3.2) + 0.15 * exp(-x * x * 0.35);
    fragColor = mix(dim, ink, light) * inside * qt_Opacity;
}
