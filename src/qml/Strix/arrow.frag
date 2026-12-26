// A plate with a small bright one at its right side, which grows over it.
// Compiled with: qsb --qt6 -o arrow.frag.qsb arrow.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    float radius;
    float gap;      // between the edges of the two plates
    float wide;     // of the bright one, in pixels
    float press;    // its scale
    vec4 ink; vec4 ground; vec4 hair;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c, 1.0) * a + o * (1.0 - a); }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * size;
    float d = box(p, h, radius), in1 = 1.0 - smoothstep(-0.8, 0.2, d);
    lay(ground.rgb, 1.0);
    lay(ink.rgb, 0.80 * (1.0 - past((d - 8.0) / 12.0)));
    lay(hair.rgb / max(hair.a, 0.001), hair.a * smoothstep(-1.7, -0.9, d));
    vec2 k = vec2(wide, size.y - 2.0 * gap) * 0.5;
    float b = box((p - vec2(h.x - gap - k.x, 0.0)) / press, k, radius - gap) * press;
    lay(ink.rgb, 0.45 * past(b / 7.0));
    lay(ink.rgb, 1.0 - smoothstep(-0.8, 0.2, b));
    o.rgb += (rnd(p) - 0.5) / 200.0;
    fragColor = o * in1 * qt_Opacity;
}
