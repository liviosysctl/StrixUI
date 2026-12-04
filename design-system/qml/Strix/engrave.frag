// The cut of Engrave.qml, on the graphics card: hatched lines at 45 degrees, finest in their
// middles, are cut from `origin` outwards and widen until they close into the thing itself. A
// pixel shows once its value (how near it lies to the middle of a line, weighted by its distance
// to the origin) reaches the threshold 1 - progress.
// Compiled with: qsb --qt6 -o engrave.frag.qsb engrave.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float pitch;
    float glow;
    vec2 origin;
    vec2 size;
};
layout(binding = 1) uniform sampler2D source;

// 1 inside a band of half width w around the middle of a line, with an edge of one pixel
float band(float a, float w) {
    return 1.0 - smoothstep(w - 0.5, w + 0.5, a);
}

void main() {
    vec4 colour = texture(source, qt_TexCoord0);
    vec2 p = qt_TexCoord0 * size;
    float d = length(p - origin) / max(1.0, length(max(origin, size - origin)));
    // Nearer lines are cut first
    float weight = max(0.02, 1.0 - 0.8 * d);
    // Distance to the middle of the nearest line, in pixels: the lines run where x - y is a
    // multiple of pitch * sqrt(2), pitch apart
    float u = fract((p.x - p.y) / (pitch * 1.41421356));
    float a = min(u, 1.0 - u) * pitch;
    // Wide and faint, then narrow and bright: the middle of a line is cut first
    float line = max(0.45, max(0.75 * band(a, 0.3 * pitch), band(a, 0.11 * pitch)));
    // A faint ground, so the last gaps close before the cut is over
    float ground = 0.3 * (1.0 - d) + 0.02;
    float value = max(ground, line * weight);
    float threshold = 1.0 - progress;
    float shown = smoothstep(threshold - 0.1, threshold, value);
    fragColor = vec4(colour.rgb + glow * colour.a, colour.a) * shown * qt_Opacity;
}
