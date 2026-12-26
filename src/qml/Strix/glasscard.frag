// A light that turns behind frosted glass, and a second pane on it, thicker, which holds the text. The glass is worked
// out and not blurred: behind it stands only one round light and the bright edge of the card.
// Compiled with: qsb --qt6 -o glasscard.frag.qsb glasscard.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the card, in pixels
    float radius;
    float disc;     // radius of the light
    float way;      // 0 to 1, one turn
    float inner;    // corners of the pane
    vec4 pane;      // where the pane lies: x, y, width, height; no width: none
    vec4 ink; vec4 ember; vec4 ground; vec4 word;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, vec2 h, vec4 c) { float r = p.x < 0.0 ? (p.y < 0.0 ? c.x : c.w) : (p.y < 0.0 ? c.y : c.z); vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
// What is seen through glass that softens by `soft` pixels
vec3 behind(vec2 p, float soft) {
    float a = way * 6.2831853, big = min(size.x, size.y);
    // The bright edge of the card, with one wide corner, as a second light that stands still
    vec4 bend = vec4(radius, min(5.0 * radius, 0.5 * big), min(2.0 * radius, 0.5 * big), radius);
    float d = box(p, size * 0.5, bend);
    vec3 c = mix(ground.rgb, ink.rgb, 0.60 * (past(d / soft) - past((d + 5.0) / soft)));
    // The light: it turns, and leaves its middle a little as it does
    vec2 m = p - disc * 0.13 * vec2(sin(a), -cos(a));
    float t = clamp(0.5 + 0.5 * dot(m, vec2(cos(a - 0.785), sin(a - 0.785))) / disc, 0.0, 1.0);
    return mix(c, mix(ember.rgb, ink.rgb, t), past((length(m) - disc) / soft) * (1.0 - 0.45 * soft / disc));
}
void main() {
    vec2 s = qt_TexCoord0 * size, p = s - size * 0.5;
    float d = box(p, size * 0.5, vec4(radius)), px = max(fwidth(d), 0.001);
    vec3 c = behind(p, 9.0);
    if (pane.z > 0.0) {
        vec2 at = s - pane.xy - pane.zw * 0.5;
        float e = box(at, pane.zw * 0.5, vec4(inner)), in1 = 1.0 - smoothstep(-0.5 * px, 0.5 * px, e);
        // At its edge the glass bends what is behind it
        vec2 n = normalize(at / pane.zw + 1e-4);
        vec3 thick = mix(behind(p - n * 9.0 * exp(e / 5.0), 15.0), word.rgb, 0.10);
        thick = mix(thick, ink.rgb, (0.10 + 0.26 * smoothstep(0.2, -1.0, n.y)) * smoothstep(-1.5 * px, -0.5 * px, e));
        c = mix(c, thick, in1);
    }
    c = mix(c, ink.rgb, 0.34 * smoothstep(-1.5 * px, -0.5 * px, d));
    // The grain of the glass
    c += (rnd(s) - 0.5) * 0.016;
    fragColor = vec4(c, 1.0) * (1.0 - smoothstep(-0.5 * px, 0.5 * px, d)) * qt_Opacity;
}
