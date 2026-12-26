// A round scale of strokes, open at the bottom: those up to the value are lit and run from the light into the colour of
// the picture, and the last one glows
// Compiled with: qsb --qt6 -o gauge.frag.qsb gauge.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    float reach;    // from the middle to the end of the strokes
    float middle;   // the middle, from the top
    float count;    // strokes, the first one not counted
    float at;       // the stroke the value is on, below 0 for none
    float fine;     // one pixel of the screen
    vec4 ink; vec4 heart; vec4 dim;
};
const float OPEN = 2.35619449;  // 135 degrees to both sides of the top
float stroke(vec2 p, float turn) {
    vec2 way = vec2(sin(turn), -cos(turn));
    float along = clamp(dot(p, way), reach * 0.829, reach);
    return length(p - way * along);
}
void main() {
    vec2 p = qt_TexCoord0 * size - vec2(size.x * 0.5, middle);
    float pitch = 2.0 * OPEN / count;
    float i = clamp(floor((atan(p.x, -p.y) + OPEN) / pitch + 0.5), 0.0, count);
    float half_ = max(0.85, reach * 0.0121), d = stroke(p, i * pitch - OPEN);
    float s = 1.0 - smoothstep(half_ - 0.5 * fine, half_ + 0.5 * fine, d);
    float here = step(0.0, at);
    float on = here * (1.0 - smoothstep(0.35, 0.65, i - at));
    vec4 c = mix(dim, mix(ink, heart, smoothstep(0.0, 1.0, i / max(at, 1.0))), on) * s;
    // The light of the last stroke
    float h = max(0.0, stroke(p, clamp(at, 0.0, count) * pitch - OPEN) - half_);
    float g = here * (0.34 * exp(-h * h / 9.0) + 0.12 * exp(-h * h / 60.0)) * (1.0 - s * on);
    c += vec4(heart.rgb * g, g) * (1.0 - c.a * 0.5);
    fragColor = c * qt_Opacity;
}
