// A frame of light behind a dark plate: bright on one side, glowing on the other, dark between them. It turns as one
// piece, so its corners come out behind the plate on the way, and its shine turns with it.
// Compiled with: qsb --qt6 -o orbit.frag.qsb orbit.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the plate, in pixels
    float air;      // the room around it: the frame stands upright on its way
    float radius;
    float turn;     // of the frame, in radians
    float over;     // 0 to 1: its shine under the pointer
    float full;     // how large the frame is: 1, and less as it goes behind the plate
    vec4 ink; vec4 ember; vec4 dark; vec4 ground;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c, 1.0) * a + o * (1.0 - a); }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * (size + 2.0 * air);
    vec2 q = vec2(cos(turn) * p.x + sin(turn) * p.y, cos(turn) * p.y - sin(turn) * p.x);
    // From the lower right corner to the upper left one
    float t = 0.5 - (q.x + q.y) / (size.x + size.y + 12.0);
    // The shine: the frame, blurred
    float s = mix(18.0, 28.0, over);
    float blur = (past((q.x - h.x) / s) - past((q.x + h.x) / s)) * (past((q.y - h.y) / s) - past((q.y + h.y) / s));
    lay(ink.rgb, mix(0.50, 0.85, over) * blur * smoothstep(0.52, -0.1, t));
    lay(ember.rgb, mix(0.50, 0.85, over) * blur * smoothstep(0.48, 1.1, t));
    // The frame
    float d = box(q / full, h + 3.0, radius + 3.0) * full;
    vec3 c = t < 0.46 ? mix(ink.rgb, dark.rgb, clamp(t / 0.46, 0.0, 1.0)) : t < 0.56 ? dark.rgb : mix(dark.rgb, ember.rgb, clamp((t - 0.56) / 0.44, 0.0, 1.0));
    lay(c, 1.0 - smoothstep(-0.8, 0.2, d));
    lay(ground.rgb, 1.0 - smoothstep(-0.8, 0.2, box(p, h, radius)));
    o.rgb += (rnd(qt_TexCoord0 * size) - 0.5) / 200.0 * o.a;
    fragColor = o * qt_Opacity;
}
