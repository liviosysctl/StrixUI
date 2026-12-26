// The owl of Strix and its signs: whole on the left of a line, points on the right of it that get smaller.
// `form` is the whole drawing: how much ink there is in red, how much accent in green. The points stand still on
// their net; what moves is the form below them, and each is as large as what it covers of it.
// Compiled with: qsb --qt6 -o strixmark.frag.qsb strixmark.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float grain;    // side of `form` in its own pixels
    float pitch;    // from point to point, in the box of 200
    float small;    // 1 where there is no room for points: the right side in half the strength
    float head;     // the line, across the box: whole on its left
    float tail;     // a second one behind it: points again on its left
    float grown;    // how large the points are, 0 to 1
    float fade;     // how much smaller they are at the right end
    vec2 net;       // a crossing of the net
    vec4 ink; vec4 accent;
};
layout(binding = 1) uniform sampler2D form;

/// How much ink and accent a cell holds, from nine places in it, each as wide as a third of it
vec2 cell(vec2 at) {
    float lod = max(0.0, log2(pitch * grain / 600.0) - 0.5);
    vec2 sum = vec2(0.0);
    for (int i = -1; i < 2; i++) for (int j = -1; j < 2; j++) sum += textureLod(form, (at + vec2(i, j) * 0.345 * pitch) / 200.0, lod).rg;
    return sum / 9.0;
}
/// A disc with a soft edge; one smaller than a pixel keeps its weight
float disc(float far, float r) {
    float weight = r < 0.5 ? 3.0 * r * r / pow(r + 0.5, 3.0) : r * r / (r * r + 0.0833);
    return clamp(r - far + 0.5, 0.0, 1.0) * weight;
}
/// The points around a place, x those of ink, y those of accent. `line` is where they begin, `past` 1 where they lie
/// left of it
vec2 points(vec2 at, float line, float past, float px) {
    vec2 first = floor((at - net) / pitch - 0.5), sum = vec2(0.0);
    for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) {
        vec2 mid = net + (first + vec2(i, j) + 0.5) * pitch;
        vec2 held = cell(mid);
        float most = max(held.r, held.g);
        // The line does not take a point away: it shrinks while the line passes over it
        float over = clamp(1.0 - 2.0 * (past > 0.5 ? mid.x - line : line - mid.x) / pitch, 0.0, 1.0);
        float r = 0.47 * pitch * sqrt(most) * clamp((most - 0.1) / 0.14, 0.0, 1.0) * over * grown / px;
        // Small towards the right, as if the light stood on the left. The accent stays as it is
        float from = past > 0.5 ? -7.0 : line;
        float dim = 1.04 - fade * clamp((mid.x - from - 4.67) / (93.33 + max(0.0, 100.0 - from) * 0.95), 0.0, 1.0);
        float tint = smoothstep(-0.06, 0.06, held.g - held.r), far = length(at - mid) / px;
        sum += vec2(disc(far, r * dim) * (1.0 - tint), disc(far, r) * tint);
    }
    return min(sum, 1.0);
}
void main() {
    vec2 at = qt_TexCoord0 * 200.0;
    float px = max(length(vec2(dFdx(at.x), dFdy(at.x))), 0.0001);
    vec2 whole = textureLod(form, qt_TexCoord0, 0.0).rg;
    float full = clamp((head - at.x) / px + 0.5, 0.0, 1.0) * clamp((at.x - tail) / px + 0.5, 0.0, 1.0);
    vec2 rest = whole * 0.5 * grown;
    if (small < 0.5 && full < 1.0) {
        float past = step(at.x, 0.5 * (head + tail));
        rest = points(at, past > 0.5 ? tail : head, past, px);
    }
    vec2 o = mix(rest, whole, full);
    fragColor = (ink * o.x + accent * o.y) * qt_Opacity;
}
