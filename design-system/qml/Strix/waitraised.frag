// A groove in a plate that stands out of the page, and light that goes around in it. The plate, its shadow, the ring
// and the button in the middle are one drawing; the shadows fall away from the sun or the moon.
// Compiled with: qsb --qt6 -o waitraised.frag.qsb waitraised.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float side;     // of the item, in pixels
    float unit;     // how large one pixel of the drawing is: its plate is 146 wide
    float way;      // 0 to 1, one turn
    float tile;     // 0: without the plate
    vec2 fall;      // the way to the light, one long
    vec4 ink; vec4 ember; vec4 near; vec4 far; vec4 groove;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, float h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c, 1.0) * a + o * (1.0 - a); }
void main() {
    vec2 m = (qt_TexCoord0 - 0.5) * side / unit;
    float px = 1.0 / unit, len = length(m);
    // Brighter towards the light
    float up = clamp(0.5 + dot(m, fall) / 146.0, 0.0, 1.0);
    if (tile > 0.5) {
        float d = box(m, 73.0, 38.0), in1 = 1.0 - smoothstep(-px, px * 0.2, d);
        lay(vec3(0.0), 0.62 * past(box(m + fall * 9.0, 73.0, 38.0) / 10.0));
        lay(ink.rgb, 0.09 * past(box(m - fall * 5.0, 73.0, 38.0) / 8.0) * (1.0 - in1));
        lay(mix(far.rgb, near.rgb, up), in1);
        // Its edge catches the light on the side it comes from
        lay(ink.rgb, 0.36 * in1 * smoothstep(-1.1 * px - 0.2, 0.0, box(m + fall * 1.0, 73.0, 38.0)) * smoothstep(-0.2, 1.0, dot(normalize(m + 0.001), fall)));
    }
    // The ring stands out as well
    float in2 = 1.0 - smoothstep(48.0 - px, 48.0, len);
    lay(vec3(0.0), 0.62 * past((length(m + fall * 9.0) - 48.0) / 10.0));
    lay(ink.rgb, 0.09 * past((length(m - fall * 5.0) - 48.0) / 8.0) * (1.0 - in2));
    lay(groove.rgb, in2);
    lay(ink.rgb, 0.36 * in2 * smoothstep(48.0 - 1.1 * px - 0.2, 48.0, length(m + fall)) * smoothstep(-0.2, 1.0, dot(m / max(len, 0.01), fall)));
    // What goes around in it: a bright head, and behind it the light burns down
    float t = fract(atan(m.x, -m.y) / 6.2831853 - way);
    vec3 fire = t < 0.25 ? mix(ink.rgb, ember.rgb, t * 4.0) : t < 0.6 ? mix(ember.rgb, groove.rgb, (t - 0.25) / 0.35) : mix(groove.rgb, ink.rgb, smoothstep(0.75, 1.0, t));
    float hot = t < 0.6 ? 1.0 - t / 0.6 : smoothstep(0.75, 1.0, t);
    float band = smoothstep(27.0 - px, 27.0, len) * (1.0 - smoothstep(43.0 - px, 43.0, len));
    lay(fire, 0.16 * hot * exp(-max(len - 43.0, 27.0 - len) / 7.0) * (1.0 - band));
    lay(fire, band);
    // The button in its middle, sunk into it
    float in3 = 1.0 - smoothstep(27.0 - px, 27.0, len);
    lay(mix(far.rgb, near.rgb, clamp(0.5 + dot(m, fall) / 54.0, 0.0, 1.0)), in3);
    lay(vec3(0.0), 0.70 * in3 * (1.0 - past((length(m + fall * 7.0) - 27.0) / 8.0)));
    lay(ink.rgb, 0.09 * in3 * (1.0 - past((length(m - fall * 3.0) - 27.0) / 4.5)));
    lay(fire, 0.10 * hot * in3 * smoothstep(12.0, 27.0, len));
    o.rgb += (rnd(qt_TexCoord0 * side) - 0.5) / 200.0 * o.a;
    fragColor = o * qt_Opacity;
}
