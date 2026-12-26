// Nine cells, and the light goes through them in rows.
// Compiled with: qsb --qt6 -o waitcells.frag.qsb waitcells.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float side;     // of the item, in pixels
    float cell;     // of one cell, and from one to the next
    float pitch;
    float radius;
    float way;      // 0 to 1, once bright and dark again
    vec4 ink;
};
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * side + 1.5 * pitch, at = floor(p / pitch);
    vec2 q = abs(p - (at + 0.5) * pitch) - 0.5 * cell + radius;
    float d = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius;
    float one = step(0.0, min(at.x, at.y)) * step(max(at.x, at.y), 2.0);
    float t = fract(way + 0.5 - (at.y * 3.0 + at.x) * 0.0556);
    float lit = 0.08 + 0.92 * smoothstep(0.0, 1.0, 1.0 - abs(2.0 * t - 1.0));
    fragColor = vec4(ink.rgb, 1.0) * lit * one * (1.0 - smoothstep(-0.5, 0.5, d)) * qt_Opacity;
}
