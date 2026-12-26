// A plate that stands out of the one it lies on, lies flat on it or is pressed into it. Its shadow falls away from the
// light, and the edge that looks at the light catches it.
// Compiled with: qsb --qt6 -o raised.frag.qsb raised.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the plate, in pixels
    float air;      // the room around it that its shadows need
    float radius;
    float rise;     // 1 stands out, 0 lies flat, -1 is pressed in
    float over;     // 0 to 1: it stands out further
    float hot;      // 0 to 1: the plate itself is light
    float inner;    // how much light gathers along the inside of its edge
    vec2 fall;      // the way to the light, one long
    vec4 ink; vec4 near; vec4 far; vec4 hair;     // a colour that lets something through arrives multiplied by its alpha
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c, 1.0) * a + o * (1.0 - a); }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * (size + 2.0 * air), e = vec2(0.75, 0.0);
    float r = min(radius, min(h.x, h.y)), d = box(p, h, r);
    vec2 n = vec2(box(p + e.xy, h, r) - box(p - e.xy, h, r), box(p + e.yx, h, r) - box(p - e.yx, h, r));
    n /= max(length(n), 1e-4);
    float in1 = 1.0 - smoothstep(-0.8, 0.2, d), out1 = 1.0 - in1, up = max(rise, 0.0), down = max(-rise, 0.0), cold = 1.0 - hot;
    // Around it: its shadow, the light that passes it, and its own light while it glows
    lay(vec3(0.0), up * cold * mix(0.62, 0.70, over) * past(box(p + fall * mix(9.0, 14.0, over), h, r) / mix(10.0, 15.0, over)) * out1);
    lay(ink.rgb, up * cold * mix(0.09, 0.15, over) * past(box(p - fall * mix(5.0, 8.0, over), h, r) / mix(8.0, 13.0, over)) * out1);
    lay(ink.rgb, 0.62 * hot * past((d - 6.0) / 17.0) * out1);
    // The plate, brighter towards the light
    float to = clamp(0.5 + dot(p, fall) / max(1.0, abs(fall.x) * size.x + abs(fall.y) * size.y), 0.0, 1.0);
    lay(mix(mix(far.rgb, near.rgb, to), ink.rgb, hot), in1);
    // Pressed in: the edge throws its shadow on it, and the far side catches a little light
    lay(vec3(0.0), down * 0.70 * in1 * (1.0 - past(box(p + fall * 7.0, h, r) / 8.0)));
    lay(ink.rgb, down * 0.09 * in1 * (1.0 - past(box(p - fall * 3.0, h, r) / 4.5)));
    lay(ink.rgb, inner * in1 * (1.0 - past(d / 13.0)));
    // Its edge
    float line = smoothstep(-1.7, -0.9, d) * in1;
    lay(hair.rgb / max(hair.a, 0.001), hair.a * line * (1.0 - 0.6 * up) * cold);
    lay(ink.rgb, up * cold * mix(0.42, 0.70, over) * line * smoothstep(-0.2, 1.0, dot(n, fall)));
    o.rgb += (rnd(qt_TexCoord0 * size) - 0.5) / 200.0 * o.a;
    fragColor = o * qt_Opacity;
}
