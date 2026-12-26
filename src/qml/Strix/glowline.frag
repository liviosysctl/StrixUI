// Two curves over time: the first one glows in the colour of the picture, with its light running out under it; the
// second one quiet behind it, in the partner of that colour; under both a stroke for each step. The curves leave every
// value level and arrive level at the next.
// Compiled with: qsb --qt6 -o glowline.frag.qsb glowline.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    mat4 a0; mat4 a1; mat4 a2;      // 48 values of the first curve, column by column; far below zero: none
    mat4 b0; mat4 b1; mat4 b2;      // the same of the second one
    vec2 size;      // in pixels
    float pitch;    // from one value to the next
    float skip;     // how many of the values lie before the left edge
    float foot; float air;          // what stays free under the curve and over it
    float low; float high;          // the scale
    float bend;     // below 1 it lifts what is small
    float first;    // the time at the left edge: every tenth stroke is longer
    float fine;     // one pixel of the screen
    vec4 ink; vec4 halo; vec4 other; vec4 dim;   // the first curve and its glow, the second one, the strokes
};
const float NONE = -1e8;
float cell(mat4 m, float i) { vec4 c = m[int(floor(i / 4.0 + 0.01))]; float r = i - 4.0 * floor(i / 4.0 + 0.01); return r < 0.5 ? c.x : r < 1.5 ? c.y : r < 2.5 ? c.z : c.w; }
float a(float i) { return i < 15.5 ? cell(a0, i) : i < 31.5 ? cell(a1, i - 16.0) : cell(a2, i - 32.0); }
float b(float i) { return i < 15.5 ? cell(b0, i) : i < 31.5 ? cell(b1, i - 16.0) : cell(b2, i - 32.0); }
float high_(float v) { return size.y - foot - pow(clamp((v - low) / max(high - low, 1e-6), 0.0, 1.2), bend) * (size.y - foot - air); }
float seg(vec2 p, vec2 q, vec2 r) { vec2 s = r - q, t = p - q; return length(t - s * clamp(dot(t, s) / max(dot(s, s), 1e-6), 0.0, 1.0)); }
// How far p is from the curve, and how high the curve stands over p
vec2 curve(vec2 p, bool second) {
    float d = 1e5, over = 1e5;
    float here = floor(p.x / pitch), reach = clamp(ceil(26.0 / pitch), 1.0, 4.0);
    for (int n = 0; n < 9; n++) {
        float s = float(n) - 4.0, k = here + s + skip;
        if (abs(s) > reach + 0.5 || k < skip - 0.5 || k > 46.5) continue;
        float v = second ? b(k) : a(k), w = second ? b(k + 1.0) : a(k + 1.0);
        if (v < NONE || w < NONE) continue;
        float y0 = high_(v), y1 = high_(w);
        k -= skip;
        vec2 from = vec2(k * pitch, y0);
        for (int j = 1; j <= 8; j++) {
            float t = float(j) / 8.0;
            vec2 to = vec2((k + 1.5 * t * (1.0 - t) + t * t * t) * pitch, mix(y0, y1, t * t * (3.0 - 2.0 * t)));
            d = min(d, seg(p, from, to));
            if (p.x >= from.x && p.x < to.x) over = mix(from.y, to.y, (p.x - from.x) / max(to.x - from.x, 1e-4));
            from = to;
        }
    }
    return vec2(d, over);
}
vec4 lay(vec4 under, vec3 c, float k) { return vec4(c * k, k) + under * (1.0 - k); }
void main() {
    vec2 p = qt_TexCoord0 * size;
    vec4 c = vec4(0.0);
    // The strokes
    float n = floor(p.x / pitch + 0.5), long_ = mod(first + n, 10.0) < 0.5 ? 9.0 : 5.0;
    c = lay(c, dim.rgb, 0.16 * (1.0 - smoothstep(0.7 - 0.5 * fine, 0.7 + 0.5 * fine, abs(p.x - n * pitch))) * step(size.y - long_, p.y));
    vec2 q = curve(p, true), l = curve(p, false);
    // The light under the curve
    c = lay(c, halo.rgb, 0.40 * (1.0 - p.y / size.y) * step(l.y, p.y));
    c = lay(c, other.rgb, 0.80 * (1.0 - smoothstep(0.65 - 0.5 * fine, 0.65 + 0.5 * fine, q.x)));
    c = lay(c, halo.rgb, 0.46 * exp(-l.x * l.x / 12.0) + 0.24 * exp(-l.x * l.x / 130.0));
    c = lay(c, ink.rgb, 1.0 - smoothstep(1.0 - 0.5 * fine, 1.0 + 0.5 * fine, l.x));
    fragColor = c * qt_Opacity;
}
