// A small moon: dark it is a ring with a breath of light in it, and it fills from one side
// Compiled with: qsb --qt6 -o phase.frag.qsb phase.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    float side;     // of the item, in pixels; the disc keeps a rim of `air` around it for its glow
    float air; float full; float glow; float lean;
    float blur;     // how far its edge runs, as a share of its radius
    float seas;     // how dark its seas are; 0 for a sun
    vec4 ink; vec4 halo; vec4 ring;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float soft(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(rnd(i), rnd(i + vec2(1, 0)), f.x), mix(rnd(i + vec2(0, 1)), rnd(i + vec2(1, 1)), f.x), f.y); }
void main() {
    float r = side * 0.5 - air, px = 1.0 / r, wide = px + blur;
    vec2 m = (qt_TexCoord0 - 0.5) * side / r;
    float len = length(m), disc = 1.0 - smoothstep(1.0 - wide, 1.0 + px * 0.3 + blur, len);
    vec2 u = vec2(cos(lean), sin(lean)), t = vec2(dot(m, u), dot(m, vec2(-u.y, u.x)));
    float lit = smoothstep(-1.6 * wide, 1.6 * wide, t.x - (1.0 - 2.0 * full) * sqrt(max(0.0, 1.0 - t.y * t.y))) * step(0.004, full);
    float dark = 0.84 + 0.16 * smoothstep(0.35, 0.62, soft(m * 1.9 + 4.7) * 0.65 + soft(m * 4.3 + 1.2) * 0.35);
    float a = ring.a * disc * (0.10 + 0.90 * smoothstep(1.0 - 2.4 * wide, 1.0 - 1.2 * wide, len));
    vec4 c = vec4(ring.rgb / max(ring.a, 0.001) * a, a);
    c = mix(c, vec4(ink.rgb * mix(1.0, dark, seas * step(5.0, r)), 1.0), lit * disc);
    float g = glow * full * exp(-max(len - 1.0, 0.0) * r / max(air * 0.36, 0.5)) * (1.0 - disc) * (1.0 - smoothstep(r + air * 0.7, r + air, len * r));
    c += vec4(halo.rgb * g, g) * 0.42;
    fragColor = c * qt_Opacity;
}
