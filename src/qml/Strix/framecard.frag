// The light under a card that comes out at its edge as the card gives way: brightest at the side the sun or the moon
// stands, burning down towards the other, with a glow around it.
// Compiled with: qsb --qt6 -o framecard.frag.qsb framecard.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the card, in pixels
    float air;      // room around it for the glow
    float radius;
    float lit;      // 0 to 1
    vec2 fall;      // the way to the light, one long
    vec4 ink; vec4 ember; vec4 ash;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
void main() {
    vec2 h = size * 0.5, p = qt_TexCoord0 * (size + 2.0 * air) - air - h;
    vec2 q = abs(p) - h + radius;
    float d = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius, px = max(fwidth(d), 0.001);
    float t = 0.5 - dot(p, fall) / (abs(fall.x) * size.x + abs(fall.y) * size.y);
    vec3 c = t < 0.6 ? mix(ink.rgb, ember.rgb, clamp(t / 0.6, 0.0, 1.0)) : mix(ember.rgb, ash.rgb, clamp((t - 0.6) / 0.4, 0.0, 1.0));
    float in1 = 1.0 - smoothstep(-0.5 * px, 0.5 * px, d);
    // The glow is the light of the whole card, warmer where the edge is
    float out1 = 0.40 * past((d - 2.0) / 15.0) * (1.0 - smoothstep(0.6 * air, air, d));
    vec4 o = vec4(mix(ink.rgb, c, 0.45), 1.0) * out1;
    o = mix(o, vec4(c, 1.0), in1);
    o.rgb += (rnd(p) - 0.5) / 160.0 * o.a;
    fragColor = o * lit * qt_Opacity;
}
