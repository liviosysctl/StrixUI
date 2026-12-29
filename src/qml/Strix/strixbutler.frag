// The butler: whole on the left of the middle, points on the right, and what moves in them: his breath, the light that
// runs round while he thinks, the pull of listening, and his voice, which lights the glass and carries every row of
// points on over the edge of the head. The points themselves were measured by butlercells.frag.
// Compiled with: qsb --glsl "100 es,300 es,120,150" --hlsl 50 --msl 12 -o strixbutler.frag.qsb strixbutler.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float pitch;    // from point to point, in the box of 200
    float firstRow; // the first row of the net
    float small;    // 1 where there is no room for points: the right side in half the strength
    float lid;      // the right eye, from open to shut
    float smear;    // how much wider the points are than high
    float breath; float breathAt;
    float think; float thinkAt;
    float listen; float listenAt;
    float talk; float loud;
    float melt;     // below 0 he stands; else he appears since so many seconds, and the right side is not drawn here
    vec4 ink; vec4 accent;
    mat4 rays0; mat4 rays1; mat4 rays2;   // for every row how far the word is carried, see rays() in butler.js
};
layout(binding = 1) uniform sampler2D form;
layout(binding = 2) uniform sampler2D cells;

/// A disc with a soft edge; one smaller than a pixel keeps its weight
float disc(float far, float r) {
    float weight = r < 0.5 ? 3.0 * r * r / pow(r + 0.5, 3.0) : r * r / (r * r + 0.0833);
    return clamp(r - far + 0.5, 0.0, 1.0) * weight;
}
/// How far the drawing has melted together, `side` being how far from the middle
float melted(vec2 at, float side) {
    float from = 1.15 + length(at - vec2(66.0, 129.0)) / 170.0 * 0.62 + side / 100.0 * 0.12;
    return smoothstep(from, from + 0.35, melt);
}
/// The points around a place, x those of ink, y those of accent
vec2 points(vec2 at, float px) {
    vec2 net = vec2(100.0, 84.1352 + firstRow * pitch), first = floor((at - net) / pitch - 0.5), sum = vec2(0.0);
    for (int i = -1; i < 3; i++) for (int j = 0; j < 2; j++) {
        vec2 cell = first + vec2(i, j);
        if (cell.x < 0.0 || cell.y < 0.0 || cell.x > 23.0 || cell.y > 47.0) continue;
        vec4 held = textureLod(cells, (cell + 0.5) / vec2(24.0, 48.0), 0.0);
        float accented = (lid > 0.5 && held.b > 0.004) || held.r < 0.004 ? held.a : held.g;
        vec2 mid = net + (cell + 0.5) * pitch;
        float q = 0.5 * pitch * mix(held.r, held.b, lid), u = (mid.x - 100.0) / 100.0;
        q *= 1.0 + breath * 0.09 * sin(breathAt - u * 5.0 + mid.y * 0.02);
        q *= 1.0 - talk * 0.12 * (1.0 - loud);
        q *= 1.0 - think * (0.36 - 0.62 * max(0.0, 1.0 - 2.6 * fract(atan(mid.y - 105.0, mid.x - 100.0) / 6.283 - thinkAt)));
        q *= 1.0 + listen * 0.3 * sin(listenAt + length(mid - vec2(100.0, 120.0)) / 120.0 * 7.0);
        q = min(q, pitch * 0.56);
        if (q <= 0.12) continue;
        // A point that smears is as much wider, and its edge as sharp as before
        vec2 off = (at - mid) / px;
        float wide = 1.0 + smear, r = q / px, far = length(off / vec2(wide, 1.0));
        float slope = far > 0.001 ? length(off / vec2(wide * wide, 1.0)) / far : 1.0;
        float cover = smear > 0.02 ? clamp((r - far) / slope + 0.5, 0.0, 1.0) : disc(far, r);
        sum += accented > 0.5 ? vec2(0.0, cover) : vec2(cover, 0.0);
    }
    return min(sum, 1.0);
}
/// The points that carry the word on over the edge of the head
float ray(vec2 at, float px) {
    float row = floor((at.y - 84.1352) / pitch - firstRow);
    if (row < 0.0 || row > 47.0) return 0.0;
    float four = floor(row / 4.0), one = row - 4.0 * four;
    float carried = row < 16.0 ? rays0[int(four)][int(one)] : row < 32.0 ? rays1[int(four - 4.0)][int(one)] : rays2[int(four - 8.0)][int(one)];
    float count = 16.0 * fract(carried), last = floor(carried) - 1.0, i = floor((at.x - 100.0) / pitch) - last;
    if (carried < 1.0 || i < 1.0 || i > ceil(count)) return 0.0;
    vec2 mid = vec2(100.0 + (last + i + 0.5) * pitch, 84.1352 + (firstRow + row + 0.5) * pitch);
    float r = 0.34 * pitch * clamp(count - i + 1.0, 0.0, 1.0) * (1.0 - i / 12.0);
    return r > 0.12 && mid.x <= 236.0 ? disc(length(at - mid) / px, r / px) : 0.0;
}
void main() {
    vec2 at = qt_TexCoord0 * 272.0 - 36.0;
    float px = max(length(vec2(dFdx(at.x), dFdy(at.x))), 0.0001);
    vec2 whole = textureLod(form, qt_TexCoord0, 0.0).rg, rest = whole * 0.5;
    if (melt >= 0.0) {
        // Every place of the net on the left grows together with the next
        float grown = 0.0;
        vec2 net = vec2(100.0, 84.1352), first = floor((at - net) / pitch - 0.5);
        for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) {
            vec2 mid = net + (first + vec2(i, j) + 0.5) * pitch;
            float r = 0.82 * pitch * melted(mid, abs(100.0 - mid.x)) / px;
            grown = max(grown, clamp(r - length(at - mid) / px + 0.5, 0.0, 1.0) * step(0.001, r));
        }
        whole *= grown;
        rest *= small * grown;
    }
    float full = clamp((100.0 - at.x) / px + 0.5, 0.0, 1.0);
    if (small < 0.5 && melt < 0.0 && full < 1.0) rest = points(at, px);
    vec2 o = mix(rest, whole, full);
    if (talk > 0.0 && small < 0.5) o = vec2(o.x, max(o.y, ray(at, px)));
    vec4 drawn = ink * o.x + accent * o.y;
    // The glass glows behind all of it
    float glow = (1.0 - small) * talk * (0.3 + 0.7 * loud) * clamp(1.0 - (length(at - vec2(66.0, 129.0)) - 4.0) / (22.0 + 34.0 * loud), 0.0, 1.0);
    fragColor = (drawn + accent * glow * (1.0 - drawn.a)) * qt_Opacity;
}
