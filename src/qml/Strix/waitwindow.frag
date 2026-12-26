// Lines of light run over a grid to a window, along its edge and into it, and what stands in it begins to shine.
// Compiled with: qsb --qt6 -o waitwindow.frag.qsb waitwindow.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the item, in pixels
    float unit;     // how large one pixel of the drawing is: it is 320 by 220 with the window in its middle
    float way;      // 0 to 1, once all the way of the light
    float fade;     // 1: the grid runs out towards the edges
    vec4 ink; vec4 word; vec4 ground;
};
float box(vec2 p, vec2 at, vec2 h, float r) { vec2 q = abs(p - at) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { o = vec4(c, 1.0) * a + o * (1.0 - a); }
float run = 0.0, near = 99.0;
// A piece of 46 of the light, `at` with its end, on the way from a over b to c: how far it is
void trace(vec2 p, vec2 a, vec2 b, vec2 c, float at) {
    float one = length(b - a), two = length(c - b), t;
    vec2 u = (b - a) / one, v = (c - b) / two;
    vec2 from = vec2(max(at, 0.0), min(at + 46.0, one)), to = vec2(max(at - one, 0.0), min(at + 46.0 - one, two));
    if (from.y > from.x) { t = clamp(dot(p - a, u), from.x, from.y); float d = length(p - a - u * t); if (d < near) { near = d; run = (t - at) / 46.0; } }
    if (to.y > to.x) { t = clamp(dot(p - b, v), to.x, to.y); float d = length(p - b - v * t); if (d < near) { near = d; run = (t + one - at) / 46.0; } }
}
// One after the other what stands in the window lights up
float shine(float i) { float t = fract(way * 2.0 + 0.15 - i * 0.067); return smoothstep(0.0, 1.0, 1.0 - abs(2.0 * t - 1.0)); }
void main() {
    vec2 s = (qt_TexCoord0 - 0.5) * size, p = s / unit + vec2(160.0, 110.0);
    float px = 1.0 / unit;
    // The grid, 20 wide, one pixel thin
    vec2 g = abs(fract(p / 20.0 + 0.5) - 0.5) * 20.0 * unit;
    lay(word.rgb, 0.07 * (1.0 - smoothstep(0.3, 1.0, min(g.x, g.y))));
    // The light on its way
    float far = 446.0;
    trace(p, vec2(0.0, 180.0), vec2(100.0, 180.0), vec2(100.0, 60.0), way * far);
    trace(p, vec2(320.0, 40.0), vec2(220.0, 40.0), vec2(220.0, 160.0), fract(way + 0.225) * far);
    trace(p, vec2(160.0, 220.0), vec2(160.0, 160.0), vec2(100.0, 160.0), fract(way + 0.45) * far);
    trace(p, vec2(180.0, 0.0), vec2(180.0, 60.0), vec2(220.0, 60.0), fract(way + 0.675) * far);
    // Its head is bright, behind it it goes out
    float lit = 0.35 + 0.65 * smoothstep(0.0, 0.7, run), thick = max(0.8, 0.7 * px);
    lay(ink.rgb, 0.5 * lit * exp(-max(near - thick, 0.0) / 4.0));
    lay(ink.rgb, lit * (1.0 - smoothstep(thick - 0.5 * px, thick + 0.5 * px, near)));
    if (fade > 0.5) { vec2 e = smoothstep(vec2(0.0), vec2(0.14), 0.5 - abs(qt_TexCoord0 - 0.5)); o *= e.x * e.y; }
    // The window over it
    float d = box(p, vec2(160.0, 110.0), vec2(60.0, 50.0), 8.0);
    lay(ground.rgb, 1.0 - smoothstep(-0.5 * px, 0.5 * px, d));
    lay(ink.rgb, 0.40 * (1.0 - smoothstep(0.1 * px, 1.1 * px, abs(d))));
    // Where the light runs along its edge, the edge is that light
    lay(ink.rgb, lit * (1.0 - smoothstep(thick, thick + px, near)) * smoothstep(-1.5 - px, -1.0, d));
    lay(ink.rgb, 0.22 * lit * exp(-max(near - thick, 0.0) / 7.0) * (1.0 - smoothstep(-px, 0.0, d)));
    float a = 0.0, b;
    b = box(p, vec2(160.0, 76.5), vec2(50.0, 4.5), 3.0); lay(mix(word.rgb, ink.rgb, shine(0.0)), (0.12 + 0.24 * shine(0.0)) * (1.0 - smoothstep(-0.5 * px, 0.5 * px, b)));
    b = box(p, vec2(139.0, 91.5), vec2(29.0, 3.5), 3.0); lay(mix(word.rgb, ink.rgb, shine(1.0)), (0.12 + 0.24 * shine(1.0)) * (1.0 - smoothstep(-0.5 * px, 0.5 * px, b)));
    b = box(p, vec2(152.0, 104.5), vec2(42.0, 3.5), 3.0); lay(mix(word.rgb, ink.rgb, shine(2.0)), (0.12 + 0.24 * shine(2.0)) * (1.0 - smoothstep(-0.5 * px, 0.5 * px, b)));
    b = box(p, vec2(160.0, 132.0), vec2(50.0, 17.0), 4.0); lay(mix(word.rgb, ink.rgb, shine(3.0)), (0.12 + 0.24 * shine(3.0)) * (1.0 - smoothstep(-0.5 * px, 0.5 * px, b)));
    fragColor = o * qt_Opacity;
}
