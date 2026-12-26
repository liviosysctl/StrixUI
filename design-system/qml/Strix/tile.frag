// A tile that catches the light at its upper edge and throws a hard shadow away from it. While it is lifted two bands
// of light cross on it.
// Compiled with: qsb --qt6 -o tile.frag.qsb tile.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the tile, in pixels
    float air;      // the room around it for the shadow
    float radius;
    float up;       // 0 lies, 1 lifted
    float way;      // 0 to 1: the two bands, outside of it at either end
    float edge;     // how bright the edge is while it lies
    vec2 fall;      // the way to the light, one long
    vec2 drop;      // where its shadow lies, in pixels
    vec4 ink; vec4 ground; vec4 near;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c, 1.0) * a + o * (1.0 - a); }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * (size + 2.0 * air);
    float d = box(p, h, radius), in1 = 1.0 - smoothstep(-0.8, 0.2, d);
    lay(ink.rgb, 0.17 * up * past(box(p - drop * 1.6, h, radius) / 13.0));
    lay(vec3(0.0), 1.0 - smoothstep(-0.8, 0.2, box(p - drop, h, radius)));
    lay(ground.rgb, in1);
    float t = length((p + h - vec2(size.x * (0.5 + 0.42 * fall.x), 0.0)) / (1.2 * size)) / 0.7;
    lay(near.rgb, in1 * max(0.0, 1.0 - t));
    // The bands lean more the further they are
    float w = 1.0 - (1.0 - way) * (1.0 - way), lean = w * p.y;
    float one = max(0.0, 1.0 - abs(p.x + lean - (2.0 * w - 1.0) * size.x) / h.x);
    float two = max(0.0, 1.0 - abs(p.x + lean + (2.0 * w - 1.0) * size.x) / h.x);
    lay(ink.rgb, 0.26 * up * one * in1);
    lay(ink.rgb, 0.26 * up * two * in1);
    lay(ink.rgb, 0.60 * mix(edge, 1.0, up) * smoothstep(-2.1, -1.3, d) * in1);
    o.rgb += (rnd(qt_TexCoord0 * size) - 0.5) / 200.0 * o.a;
    fragColor = o * qt_Opacity;
}
