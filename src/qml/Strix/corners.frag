// Four round corners that close in on what is about to be pressed
// Compiled with: qsb --qt6 -o corners.frag.qsb corners.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size; float radius; float arm; float wide; vec4 ink;
};
void main() {
    vec2 h = size * 0.5, c = qt_TexCoord0 * size - h;
    vec2 q = abs(c) - h + radius + 1.0;
    float d = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius;
    float line = 1.0 - smoothstep(wide * 0.5 - 0.5, wide * 0.5 + 0.5, abs(d + wide * 0.5));
    vec2 k = h - abs(c);
    float at = (1.0 - smoothstep(radius + arm - 1.0, radius + arm, k.x)) * (1.0 - smoothstep(radius + arm - 1.0, radius + arm, k.y));
    fragColor = ink * line * at * qt_Opacity;
}
