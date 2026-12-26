// The night around something: small stars that each go around a place of their own, some one way, some the other, and
// fade out towards the edge.
// Compiled with: qsb --qt6 -o night.frag.qsb night.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    float time;     // in seconds
    vec4 ink;
};
float rnd(float n) { return fract(sin(n * 91.3458) * 47453.5453); }
void main() {
    vec2 p = qt_TexCoord0 * size;
    float sum = 0.0;
    for (int i = 0; i < 24; i++) {
        float n = float(i) * 7.0 + 1.0;
        // Its size, its place, and what it goes around
        float z = 3.0 + 7.0 * rnd(n + 3.0);
        vec2 at = vec2(rnd(n), rnd(n + 1.0)) * size, mid = at + vec2(rnd(n + 4.0) * 3.0 - 1.5, 2.0 + 7.0 * rnd(n + 5.0)) * z;
        float a = time * 6.2831853 / (7.0 + 12.0 * rnd(n + 6.0)) * (mod(float(i), 2.0) < 0.5 ? 1.0 : -1.0);
        mat2 turn = mat2(cos(a), sin(a), -sin(a), cos(a));
        vec2 q = abs((p - mid) * turn - (at - mid)) / (z * 0.5);
        // Four points, hollow between them
        float d = pow(q.x + 1e-4, 0.6) + pow(q.y + 1e-4, 0.6);
        sum += (0.35 + 0.65 * rnd(n + 7.0)) * clamp((1.0 - d) * z * 0.45 + 0.25, 0.0, 1.0);
    }
    float fade = 1.0 - smoothstep(0.30, 1.0, length((qt_TexCoord0 - 0.5) * 2.0));
    float l = min(sum, 1.0) * fade * qt_Opacity;
    fragColor = vec4(ink.rgb * l, l);
}
