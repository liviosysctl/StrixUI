// Lines of height, as on a map: brightest near the light, gone at the lower edge and around a sign, and dim behind the
// words.
// Compiled with: qsb --qt6 -o contours.frag.qsb contours.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    vec2 from;      // where the light stands, as shares of the size
    vec4 words;     // the middle of the words and half their size, in pixels
    vec3 mark;      // the middle of a sign and how far the lines keep away from it, in pixels; 0 without one
    float power;    // how strong it is
    vec4 ink;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float soft(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(rnd(i), rnd(i + vec2(1, 0)), f.x), mix(rnd(i + vec2(0, 1)), rnd(i + vec2(1, 1)), f.x), f.y); }
float land(vec2 p) { return soft(p / vec2(98.0, 80.0) + 11.0) * 0.72 + soft(p / vec2(39.0, 36.0) + vec2(9.0, 4.0)) * 0.28; }
void main() {
    vec2 uv = qt_TexCoord0, p = uv * size;
    // From one line to the next the land rises by this
    float h = land(p) / 0.042;
    // How fast it rises here: where it is level a line would else become a patch
    float slope = max(length(vec2(land(p + vec2(0.5, 0.0)) - land(p - vec2(0.5, 0.0)), land(p + vec2(0.0, 0.5)) - land(p - vec2(0.0, 0.5)))) / 0.042, 0.012);
    float line = 1.0 - smoothstep(0.35, 1.05, abs(fract(h) - 0.5) / slope);
    float near = max(0.0, 1.0 - length((uv - from) * vec2(1.15, 1.0)) / 0.95) * (1.0 - max(0.0, uv.y - 0.42) * 1.7) * min(1.0, uv.y / 0.24);
    vec2 w = max(abs(p - words.xy) - words.zw, 0.0);
    near *= 1.0 - 0.62 * exp(-dot(w, w) / 1500.0);
    if (mark.z > 0.0) near *= smoothstep(mark.z, 1.7 * mark.z, length(p - mark.xy));
    float a = line * smoothstep(0.0, 0.06, near) * (0.05 + 0.66 * near) * power * qt_Opacity;
    fragColor = vec4(ink.rgb * a, a);
}
