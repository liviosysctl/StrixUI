// A dark plate with light at its foot: a little lies on it from below, and along its lower edge runs a line that
// shines beyond it.
// Compiled with: qsb --qt6 -o foot.frag.qsb foot.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the plate, in pixels
    float air;      // the room around it for the light
    float radius;
    float up;       // 0 at rest, 1 under the pointer, a little more pressed
    vec4 ink; vec4 ground; vec4 hair;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c, 1.0) * a + o * (1.0 - a); }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * (size + 2.0 * air);
    float d = box(p, h, radius), in1 = 1.0 - smoothstep(-0.8, 0.2, d), low = p.y - h.y;
    lay(ground.rgb, in1);
    float t = length(vec2(p.x / (h.x * 1.4142), low / (size.y * 1.4142))) / 0.48;
    lay(ink.rgb, in1 * (0.34 + 0.08 * up) * pow(max(0.0, 1.0 - t), 1.15));
    lay(hair.rgb / max(hair.a, 0.001), hair.a * smoothstep(-1.7, -0.9, d) * in1);
    // The line: brightest in its middle, and gone at 15 % from either side
    float along = max(0.0, 1.0 - abs(p.x) / (0.70 * h.x));
    lay(ink.rgb, 0.42 * up * pow(along, 0.8) * exp(-low * low / 80.0));
    lay(ink.rgb, mix(0.34, 1.0, min(up, 1.0)) * along * (1.0 - smoothstep(0.45, 1.0, abs(low + 0.5))));
    o.rgb += (rnd(qt_TexCoord0 * size) - 0.5) / 200.0 * o.a;
    fragColor = o * qt_Opacity;
}
