// A tile one chooses: dark, with a hair line. Under the pointer its edge is lit and a line grows along its foot;
// chosen, the light lies on it from above as well.
// Compiled with: qsb --qt6 -o choice.frag.qsb choice.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the tile, in pixels
    float air;      // the room around it for its shadow
    float radius;
    float near;     // 0 to 1: the pointer is on it, or it is chosen
    float full;     // 0 to 1: it is chosen
    float inset;    // of the line, from the edges
    vec2 fall;      // the way to the light, one long
    vec4 ink; vec4 high; vec4 low; vec4 hair;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c, 1.0) * a + o * (1.0 - a); }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * (size + 2.0 * air);
    float d = box(p, h, radius), in1 = 1.0 - smoothstep(-0.8, 0.2, d), out1 = 1.0 - in1;
    float under = box(p + fall * 14.0, h, radius);
    lay(vec3(0.0), 0.55 * past(under / 13.0) * out1);
    lay(ink.rgb, 0.12 * near * past(under / 15.0) * out1);
    lay(mix(high.rgb, low.rgb, clamp(p.y / size.y + 0.5, 0.0, 1.0)), in1);
    float t = length((p + h - vec2(size.x * (0.5 + 0.42 * fall.x), 0.0)) / (vec2(1.3, 0.9) * size)) / 0.75;
    lay(ink.rgb, 0.26 * full * in1 * max(0.0, 1.0 - t));
    // Its edge: the hair line inside, the lit one a little over it
    lay(hair.rgb / max(hair.a, 0.001), hair.a * smoothstep(-1.7, -0.9, d) * in1);
    lay(ink.rgb, 0.70 * near * smoothstep(-1.4, -0.6, d) * (1.0 - smoothstep(0.1, 0.9, d)));
    // The line
    float l = box(p - vec2(0.0, h.y - inset - 1.5), vec2((h.x - inset) * near, 1.5), 1.5 * step(0.02, near));
    lay(ink.rgb, 0.50 * near * in1 * exp(-pow(max(l, 0.0) / 6.0, 2.0)));
    lay(ink.rgb, step(0.02, near) * (1.0 - smoothstep(-0.6, 0.4, l)));
    o.rgb += (rnd(qt_TexCoord0 * size) - 0.5) / 200.0 * o.a;
    fragColor = o * qt_Opacity;
}
