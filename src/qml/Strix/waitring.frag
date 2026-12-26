// A thin ring of light: bright at one side, glowing at the other, softest inwards.
// Compiled with: qsb --qt6 -o waitring.frag.qsb waitring.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float side;     // of the item, in pixels
    float disc;     // radius of the ring, in pixels
    float way;      // 0 to 1, one turn
    vec4 ink; vec4 ember; vec4 hole;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
void main() {
    float a = way * 6.2831853, px = 1.0 / disc, c = cos(a), s = sin(a);
    vec2 m = (qt_TexCoord0 - 0.5) * side / disc;
    m = vec2(c * m.x + s * m.y, c * m.y - s * m.x);     // the ring stands still, the world turns
    float len = length(m), soft = max(0.018, px);
    // The light it gives, up where it is bright and down where it glows
    float up = 0.68 * past((length(m + vec2(0.0, 0.096)) - 1.0) / 0.2115);
    float low = 0.48 * past((length(m - vec2(0.0, 0.096)) - 1.0) / 0.2115);
    vec4 o = vec4(ember.rgb, 1.0) * low;
    o = vec4(ink.rgb, 1.0) * up + o * (1.0 - up);
    float in1 = 1.0 - smoothstep(1.0 - soft, 1.0 + soft, len);
    o = mix(o, vec4(mix(ink.rgb, ember.rgb, clamp((0.5 + 0.5 * m.y - 0.3) / 0.7, 0.0, 1.0)), 1.0), in1);
    // The dark that lies in it, with a soft edge
    float dark = 0.965 * past((len - 1.0) / 0.173);
    o = vec4(hole.rgb, 1.0) * dark + o * (1.0 - dark);
    o *= 1.0 - smoothstep(0.82, 1.0, len * 2.0 * disc / side);
    o.rgb += (rnd(qt_TexCoord0 * side) - 0.5) / 160.0 * o.a;
    fragColor = o * qt_Opacity;
}
