// Five strokes like those of a ruler; one after the other they rise and light up.
// Compiled with: qsb --qt6 -o waitbars.frag.qsb waitbars.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the drawing, in pixels
    float wide;     // of a stroke, and from one to the next
    float pitch;
    float high;     // the middle stroke at rest
    float glow;     // how far its light reaches
    float shine;    // 1 for light strokes; dark ones give no light
    float way;      // 0 to 1, once through all of them
    vec4 ink;
};
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size;
    float o = 0.0;
    for (int i = 0; i < 5; i++) {
        float n = float(i) - 2.0, t = fract(way + 0.2 - 0.16 * n);
        float k = smoothstep(0.0, 1.0, 1.0 - min(abs(t - 0.2), 0.2) / 0.2);
        // It lights up as it rises and goes out slowly behind it
        float lit = t < 0.2 ? t * 5.0 : (1.0 - t) * 1.25;
        float h = 0.5 * high * (1.0 - 0.2 * abs(n)) * (1.0 + 0.5 * k) - 0.5 * wide;
        float d = length(vec2(p.x - n * pitch, max(abs(p.y) - h, 0.0))) - 0.5 * wide;
        float a = mix(0.42, 1.0, lit) * (1.0 - smoothstep(-0.5, 0.5, d)) + 0.40 * shine * lit * lit * exp(-max(d, 0.0) / glow) * step(0.0, d);
        o = max(o, a);
    }
    // Its light ends before the drawing does
    vec2 e = smoothstep(vec2(0.0), vec2(2.0 * glow), size * 0.5 - abs(p));
    fragColor = vec4(ink.rgb, 1.0) * o * e.x * e.y * qt_Opacity;
}
