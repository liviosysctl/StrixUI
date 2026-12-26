// A plate that fills from its left side with strokes: the further it is, the wider they are, and full they
// close into one sheet. The corners are those of the plate.
// Compiled with: qsb --qt6 -o hold.frag.qsb hold.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    float radius;
    float share;    // 0 empty, 1 full
    float pitch;    // from one stroke to the next
    vec4 ink;
};
void main() {
    vec2 p = qt_TexCoord0 * size, q = abs(p - size * 0.5) - size * 0.5 + radius;
    float d = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius;
    float inside = 1.0 - smoothstep(-0.9, 0.1, d);
    // From two pixels to a little more than the pitch, where they touch
    float half1 = 0.5 * mix(2.0, pitch + 1.2, share);
    float x = abs(fract(p.x / pitch) - 0.5) * pitch;
    float stroke = 1.0 - smoothstep(half1 - 0.5, half1 + 0.5, x);
    float upto = 1.0 - smoothstep(share * size.x - 0.5, share * size.x + 0.5, p.x);
    fragColor = ink * (inside * stroke * upto * step(0.001, share)) * qt_Opacity;
}
