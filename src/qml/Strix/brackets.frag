// Two brackets that grow along the edge until they are one frame, and light that gathers inside of it.
// Compiled with: qsb --qt6 -o brackets.frag.qsb brackets.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    float radius;
    float arm;      // how far a bracket reaches in from its side, in pixels
    float inner;    // how strong the light inside is
    vec4 ink;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * size;
    float d = box(p, h, radius), in1 = 1.0 - smoothstep(-0.8, 0.2, d);
    float line = smoothstep(-2.1, -1.3, d) * in1 * smoothstep(-0.5, 0.5, arm - (h.x - abs(p.x)));
    float a = inner * in1 * (1.0 - past(d / 13.0));
    a += (rnd(p) - 0.5) / 200.0 * in1 * step(0.001, inner);
    a = max(line, a);
    fragColor = vec4(ink.rgb * a, a) * qt_Opacity;
}
