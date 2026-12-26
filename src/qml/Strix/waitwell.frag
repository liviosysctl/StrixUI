// Rings that sink into the depth, one after the other: each comes near, is sharp for a moment and goes down into its
// middle. Ten of them are always on their way.
// Compiled with: qsb --qt6 -o waitwell.frag.qsb waitwell.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float side;     // of the item, in pixels
    float unit;     // how large one pixel of the drawing is: a ring is 58 wide there where it is sharp
    float way;      // 0 to 1, one ring from the top to the bottom
    vec4 ink;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
void main() {
    vec2 m = (qt_TexCoord0 - 0.5) * side / unit;
    float left = 1.0;
    for (int i = 0; i < 10; i++) {
        float t = fract(way - float(i) * 0.1) * 2.0, near = min(t, 1.0), down = max(t - 1.0, 0.0);
        float big = t < 1.0 ? 2.0 - near : 1.0 - 0.9 * down;
        vec2 q = (m - vec2(0.0, t < 1.0 ? -5.0 * near : -5.0 + 5.5 * down)) / big;
        float len = length(q), px = 1.0 / (unit * big), here = t < 1.0 ? near : 1.0 - down;
        // The light under it, and the ring itself
        float soft = t < 1.0 ? 25.0 - 15.0 * near : max(10.0 * (1.0 - down), 0.5);
        float under = (0.5 - 0.225 * soft / 29.0) * (1.0 - down) * past((length(q - vec2(0.0, 8.0 * (t < 1.0 ? near : 1.0 - down))) - 29.0) / soft);
        float wide = max(t < 1.0 ? near : 1.0 - down, px);
        float line = 0.4 * (t < 1.0 ? near : 1.0 - down) * (1.0 - smoothstep(29.0 + wide - 0.3 * px, 29.0 + wide + 0.7 * px, len));
        float a = (1.0 - (1.0 - under) * (1.0 - line)) * smoothstep(29.0 - 0.5 * px, 29.0 + 0.5 * px, len) * here;
        left *= 1.0 - a;
    }
    float a = 1.0 - left;
    a *= 1.0 - smoothstep(0.62, 1.0, length(qt_TexCoord0 - 0.5) * 2.0);
    a = max(a + (rnd(qt_TexCoord0 * side) - 0.5) / 160.0 * step(0.002, a), 0.0);
    fragColor = vec4(ink.rgb, 1.0) * a * qt_Opacity;
}
