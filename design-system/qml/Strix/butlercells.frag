// The points of the butler, one texel each: how much of its cell in the net the form covers, and so how large it is.
// `form` has ink in red and accent in green, `shut` is the same with the right eye closed. Out come the size of the
// point in red, as a share of twice the pitch, and in green 1 for the accent; in blue and alpha those of `shut`.
// Compiled with: qsb --glsl "100 es,300 es,120,150" --hlsl 50 --msl 12 -o butlercells.frag.qsb butlercells.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float grain;    // side of `form` in its own pixels
    float pitch;    // from point to point, in the box of 200
    float firstRow; // the first row of the net
};
layout(binding = 1) uniform sampler2D form;
layout(binding = 2) uniform sampler2D shut;

/// Size and colour of a point that covers this much ink and accent. Small towards the right, as if the light stood on
/// the left; the accent stays as it is
vec2 sized(vec2 held, float x) {
    float most = max(held.r, held.g), accent = step(held.r + 0.0001, held.g);
    float r = 0.47 * sqrt(most) * clamp((most - 0.1) / 0.14, 0.0, 1.0);
    return vec2(2.0 * r * mix(1.04 - 0.6 * clamp((x - 104.67) / 93.33, 0.0, 1.0), 1.0, accent), accent);
}
void main() {
    vec2 mid = vec2(100.0, 84.1352) + (floor(qt_TexCoord0 * vec2(24.0, 48.0)) + vec2(0.5, 0.5 + firstRow)) * pitch;
    // Every half of a unit in the cell, as the drawing was measured
    vec2 low = floor((mid + 36.0 - 0.5 * pitch) * 2.0 + 0.5), high = ceil((mid + 36.0 + 0.5 * pitch) * 2.0), first = vec2(0.0), second = vec2(0.0);
    float lod = max(0.0, log2(grain / 1088.0)), all = 0.0;
    for (int i = 0; i < 19; i++) for (int j = 0; j < 19; j++) {
        vec2 at = low + vec2(i, j);
        if (at.x >= high.x || at.y >= high.y) continue;
        vec2 uv = (at + 0.5) / 544.0;
        first += textureLod(form, uv, lod).rg;
        second += textureLod(shut, uv, lod).rg;
        all += 1.0;
    }
    fragColor = vec4(sized(first / all, mid.x), sized(second / all, mid.x));
}
