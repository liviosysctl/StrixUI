// Hollow cubes side by side, as a pattern: one tile of eleven wedges and stripes, taken over from the drawing in CSS,
// angles from the top clockwise. The tops, the left and the right sides each have their own brightness.
// Compiled with: qsb --qt6 -o cubes.frag.qsb cubes.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the item, in pixels
    float unit;     // a tile is 16.9 by 12.8 of it
    float fade;     // the share of the height in which it comes up from nothing
    float radius;
    vec4 lid; vec4 west; vec4 east;
};
// The angle around a point, from `from` on
float turn(vec2 t, vec2 at, float from) { vec2 v = (t - at) * vec2(16.9, 12.8); return mod(degrees(atan(v.x, -v.y)) - from, 360.0); }
vec3 tile(vec2 t) {
    float a;
    if ((a = turn(t, vec2(0.5, 0.8515), 122.0)) < 116.0) return a < 58.0 ? west.rgb : east.rgb;
    if (turn(t, vec2(0.5, 0.725), 122.0) < 116.0) return lid.rgb;
    if (turn(t, vec2(0.8285, 0.5), 58.0) < 64.0) return east.rgb;
    if ((a = turn(t, vec2(0.6687, 0.5), 58.0)) < 130.0) return a < 64.0 ? lid.rgb : west.rgb;
    if (turn(t, vec2(0.1715, 0.5), 238.0) < 64.0) return west.rgb;
    if ((a = turn(t, vec2(0.3313, 0.5), 172.0)) < 130.0) return a < 66.0 ? east.rgb : lid.rgb;
    // Two stripes that lean by 8 degrees, 15 hundredths of the way across
    vec2 v = (t - 0.5) * vec2(16.9, 12.8);
    float across = 16.9 * sin(radians(82.0)) + 12.8 * cos(radians(82.0));
    if (dot(v, vec2(sin(radians(98.0)), -cos(radians(98.0)))) / across + 0.5 < 0.15) return east.rgb;
    if (dot(v, vec2(-sin(radians(98.0)), -cos(radians(98.0)))) / across + 0.5 < 0.15) return west.rgb;
    if ((a = turn(t, vec2(0.5025, 0.1485), -58.0)) < 116.0) return a < 58.0 ? east.rgb : west.rgb;
    if (turn(t, vec2(0.5, 0.28125), -58.0) < 116.0) return lid.rgb;
    return t.x < 0.5 ? west.rgb : east.rgb;
}
void main() {
    vec2 p = qt_TexCoord0 * size - size * 0.5, step1 = vec2(dFdx(p.x), dFdy(p.y)), one = vec2(16.9, 12.8) * unit;
    // Four places in every pixel, so the edges are smooth
    vec3 c = tile(fract((p + step1 * vec2(-0.125, -0.375)) / one + 0.5)) + tile(fract((p + step1 * vec2(0.375, -0.125)) / one + 0.5))
           + tile(fract((p + step1 * vec2(0.125, 0.375)) / one + 0.5)) + tile(fract((p + step1 * vec2(-0.375, 0.125)) / one + 0.5));
    float a = fade > 0.0 ? smoothstep(0.0, 1.0, clamp(qt_TexCoord0.y / fade, 0.0, 1.0)) : 1.0;
    vec2 q = abs(p) - size * 0.5 + radius;
    a *= 1.0 - smoothstep(-0.5, 0.5, min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius);
    fragColor = vec4(c * 0.25, 1.0) * a * qt_Opacity;
}
