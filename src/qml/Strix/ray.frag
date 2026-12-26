// A short stroke of light with round ends, and its shine around it.
// Compiled with: qsb --qt6 -o ray.frag.qsb ray.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the stroke, in pixels
    float air;      // the room around it for its shine
    float glow;     // how strong that is
    vec4 ink;
};
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * (size + 2.0 * air);
    float r = min(h.x, h.y);
    vec2 q = abs(p) - h + r;
    float d = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
    float line = 1.0 - smoothstep(-0.6, 0.4, d);
    float far = max(d, 0.0) / air;
    float a = max(line, glow * exp(-far * far * 7.0) * (1.0 - smoothstep(0.8, 1.0, far))) * qt_Opacity;
    fragColor = ink * a;
}
