// The owl of Strix and its signs: whole on the left of a line, points on the right of it that get smaller.
// `form` is the whole drawing: how much ink there is in red, how much accent in green.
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
    vec2 eye;       // the middle of the right eye, where its points begin; the left one mirrors it
    vec2 beak;      // the middle of the beak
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
/// The points around a place, on a net with a crossing in `start`. x: those of ink, y: those of accent.
/// `line` is where they begin, `past` 1 where they lie left of it
vec2 points(vec2 at, vec2 start, float line, float past, float px) {
    vec2 first = floor((at - start) / pitch - 0.5), sum = vec2(0.0);
    for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) {
        vec2 mid = start + (first + vec2(i, j) + 0.5) * pitch;
        vec2 held = cell(mid);
        float all = held.r + held.g;
        float r = 0.47 * sqrt(all) * smoothstep(0.12, 0.24, all) * grown;
        // The line does not take a point away: it shrinks while the line passes over it
        r *= clamp(1.0 - 2.0 * (past > 0.5 ? mid.x - line : line - mid.x) / pitch, 0.0, 1.0);
        // Small towards the right, as if the light stood on the left
        float fade = 1.04 - 0.66 * clamp((mid.x - (past > 0.5 ? -7.0 : line) - 4.67) / 93.33, 0.0, 1.0);
        float tint = step(0.08, held.g), far = length(at - mid) / px;
        sum += vec2(disc(far, r * fade * pitch / px) * (1.0 - tint), disc(far, r * pitch / px) * tint);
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
        float past = step(at.x, 0.5 * (head + tail)), line = past > 0.5 ? tail : head;
        vec2 start = at.x < 100.0 ? vec2(200.0 - eye.x, eye.y) : eye;
        rest = vec2(points(at, start, line, past, px).x, points(at, beak, line, past, px).y);
    }
    vec2 o = mix(rest, whole, full);
    fragColor = (ink * o.x + accent * o.y) * qt_Opacity;
}
