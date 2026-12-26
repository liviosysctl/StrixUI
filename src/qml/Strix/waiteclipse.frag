// The sun behind a dark disc: a wreath that is bright at one side and burns down towards the other, and turns.
// The wreath is the disc blurred four times over, worked out from the distance and not from a picture.
// Compiled with: qsb --qt6 -o waiteclipse.frag.qsb waiteclipse.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float side;     // of the item, in pixels
    float disc;     // radius of the sun, in pixels; what is around it is room for its light
    float way;      // 0 to 1, one turn
    vec4 ink; vec4 ember; vec4 ash; vec4 hole;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
// How much of a blurred edge is left x widths outside of it
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
vec3 burn(float t) { return t < 0.7 ? mix(ink.rgb, ember.rgb, t / 0.7) : mix(ember.rgb, ash.rgb, (t - 0.7) / 0.3); }
vec4 glow = vec4(0.0);
// One wreath: `soft` its blur in radii, `full` how much a blur this wide leaves of the disc at its edge
void wreath(float len, float along, float soft, float full) {
    float a = past((len - 1.0) / soft) * full;
    glow = vec4(burn(clamp(0.5 + 0.5 * along * (0.86 - 0.32 * soft), 0.0, 1.0)), 1.0) * a + glow * (1.0 - a);
}
void main() {
    vec2 m = (qt_TexCoord0 - 0.5) * side / disc;
    float len = length(m), px = 1.0 / disc, a = way * 6.2831853;
    // Along the wreath: -1 where it is brightest, 1 where it has burnt down
    float along = dot(m / max(len, 0.001), vec2(-sin(a), cos(a)));
    wreath(len, along, 1.000, 0.534);
    wreath(len, along, 0.565, 0.764);
    wreath(len, along, 0.261, 0.895);
    wreath(len, along, 0.109, 0.956);
    // Its light ends before the item does
    float room = side * 0.5 / disc;
    glow *= 1.0 - smoothstep(1.0 + 0.45 * (room - 1.0), room, len);
    glow = mix(glow, vec4(burn(clamp(0.5 + 0.43 * along * len, 0.0, 1.0)), 1.0), 1.0 - smoothstep(1.0 - px, 1.0 + px, len));
    // The dark disc in front of it, darkest at its rim
    float in1 = 1.0 - smoothstep(0.891 - px, 0.891 + px, len);
    glow = mix(glow, vec4(hole.rgb * (1.0 - 0.8 * smoothstep(0.55, 0.9, len)), 1.0), in1);
    glow.rgb += (rnd(qt_TexCoord0 * side) - 0.5) / 160.0 * glow.a;
    fragColor = glow * qt_Opacity;
}
