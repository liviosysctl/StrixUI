// Light that runs into a plate from its left side, with a round front that shines a little ahead.
// Compiled with: qsb --qt6 -o fill.frag.qsb fill.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    float radius;
    float share;    // 0 empty, 1 full
    vec4 ink; vec4 ember;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * size;
    float in1 = 1.0 - smoothstep(-0.8, 0.2, box(p, h, min(radius, h.y)));
    float half1 = h.x * share, d = box(p + vec2(h.x - half1, 0.0), vec2(half1, h.y), min(min(radius, h.y), half1));
    float lit = 1.0 - smoothstep(-0.8, 0.2, d);
    vec3 c = mix(ember.rgb, ink.rgb, qt_TexCoord0.x) + (rnd(p) - 0.5) / 200.0;
    float ahead = 0.34 * exp(-max(d, 0.0) / 7.0) * smoothstep(0.0, 0.12, share) * smoothstep(1.0, 0.9, share);
    float a = in1 * max(lit, ahead);
    fragColor = vec4(c, 1.0) * a * qt_Opacity;
}
