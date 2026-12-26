// Pressed into the plate: the wall towards the sun or the moon throws its shadow into it, the one across from it
// catches the light.
// Compiled with: qsb --qt6 -o well.frag.qsb well.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    float radius;
    float deep;     // 1: the shadow reaches as far as in the drawing, 34 pixels
    float power;    // of the light
    vec2 fall;      // the way to the light, one long
    vec4 ground; vec4 ink; vec4 word;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
void main() {
    vec2 h = size * 0.5, p = qt_TexCoord0 * size - h;
    float d = box(p, h, radius), px = max(fwidth(d), 0.001);
    float dark = 0.95 * (1.0 - past((box(p + fall * vec2(14.0, 16.0) * deep, h, radius) - 6.0 * deep) / (17.0 * deep)));
    float lit = 0.52 * power * (1.0 - past((box(p - fall * 9.0 * deep, h, radius) - 12.0 * deep) / (13.0 * deep)));
    vec3 c = mix(ground.rgb, ink.rgb, lit);
    c *= 1.0 - dark;
    // Its rim: a hair line all around, brighter where it looks back at the light
    vec2 n = vec2(box(p + vec2(0.75, 0.0), h, radius) - box(p - vec2(0.75, 0.0), h, radius), box(p + vec2(0.0, 0.75), h, radius) - box(p - vec2(0.0, 0.75), h, radius));
    float away = max(-dot(n / max(length(n), 1e-4), fall), 0.0);
    c = mix(c, mix(word.rgb, ink.rgb, away), (0.09 + 0.26 * power * away * away) * smoothstep(-1.5 * px, -0.5 * px, d));
    c += (rnd(p) - 0.5) / 180.0;
    fragColor = vec4(c, 1.0) * (1.0 - smoothstep(-0.5 * px, 0.5 * px, d)) * qt_Opacity;
}
