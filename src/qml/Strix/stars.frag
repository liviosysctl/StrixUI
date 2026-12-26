// A round plate at night: a glint goes around its edge. As it wakes up light rises in it from below and shines out
// around it.
// Compiled with: qsb --qt6 -o stars.frag.qsb stars.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the plate, in pixels
    float air;      // the room around it for its light
    float up;       // 0 asleep, 1 awake
    float way;      // 0 to 1: where the glint is, from the middle of the upper edge clockwise
    vec4 ink; vec4 ground; vec4 hair;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c, 1.0) * a + o * (1.0 - a); }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * (size + 2.0 * air);
    float r = h.y, l = h.x - r;
    vec2 q = vec2(p.x - clamp(p.x, -l, l), p.y);
    float d = length(q) - r, in1 = 1.0 - smoothstep(-0.8, 0.2, d);
    lay(ink.rgb, 0.32 * up * past((d - 8.0) / 22.0) * (1.0 - in1));
    lay(ground.rgb, in1);
    float t = length(vec2(p.x / (0.8 * size.x), (p.y - 0.7 * size.y) / size.y));
    lay(ink.rgb, 0.78 * up * in1 * max(0.0, 1.0 - t));
    float line = smoothstep(-1.6, -0.8, d) * in1;
    lay(mix(hair.rgb / max(hair.a, 0.001), ink.rgb, up), line * mix(hair.a, 0.6, up));
    // Where on the edge this is, as a share of its whole length
    float bow = 3.14159265 * r, all = 4.0 * l + 2.0 * bow, s;
    if (p.x > l) s = l + (atan(q.x, -q.y)) * r;
    else if (p.x < -l) s = 3.0 * l + bow + atan(-q.x, q.y) * r;
    else s = p.y < 0.0 ? (p.x < 0.0 ? all + p.x : p.x) : 2.0 * l + bow - p.x;
    float behind = fract(way - s / all);
    float glint = pow(max(0.0, 1.0 - behind / 0.12), 1.4);
    lay(ink.rgb, line * glint);
    lay(ink.rgb, 0.30 * glint * exp(-abs(d + 0.6) / 2.2));
    o.rgb += (rnd(qt_TexCoord0 * size) - 0.5) / 200.0 * o.a;
    fragColor = o * qt_Opacity;
}
