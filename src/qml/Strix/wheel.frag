// The well of a wheel: a plate pressed in, and in it the rim of a wheel whose middle lies far out to the right.
// Compiled with: qsb --qt6 -o wheel.frag.qsb wheel.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the well, in pixels
    float air;      // the room around it for its shadow
    float radius;
    float turn;     // of the wheel, in radians
    vec2 hub;       // its middle, from the middle of the well
    float rim;      // its radius
    vec2 fall;      // the way to the light, one long
    vec4 ink; vec4 ground; vec4 tooth; vec4 hair;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float box(vec2 p, vec2 h, float r) { vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
vec4 o = vec4(0.0);
void lay(vec3 c, float a) { a = clamp(a, 0.0, 1.0); o = vec4(c, 1.0) * a + o * (1.0 - a); }
void main() {
    vec2 h = size * 0.5, p = (qt_TexCoord0 - 0.5) * (size + 2.0 * air);
    float d = box(p, h, radius), in1 = 1.0 - smoothstep(-0.8, 0.2, d);
    lay(vec3(0.0), 0.50 * past(box(p + fall * 16.0, h, radius) / 17.0) * (1.0 - in1));
    lay(ground.rgb, in1);
    // A tooth every ten degrees, two degrees wide
    vec2 q = p - hub;
    float far = length(q), step1 = 0.17453293, a = (fract((atan(q.y, q.x) - turn) / step1) - 0.5) * step1 * far;
    float half1 = far * step1 * 0.1;
    float band = smoothstep(0.725 * rim - 0.7, 0.725 * rim + 0.7, far) * (1.0 - smoothstep(rim - 0.7, rim + 0.7, far));
    lay(tooth.rgb, in1 * band * (1.0 - smoothstep(half1 - 0.6, half1 + 0.6, abs(a))));
    lay(vec3(0.0), 0.70 * in1 * (1.0 - past(box(p + fall * 7.0, h, radius) / 8.0)));
    lay(ink.rgb, 0.09 * in1 * (1.0 - past(box(p - fall * 3.0, h, radius) / 4.5)));
    lay(hair.rgb / max(hair.a, 0.001), hair.a * smoothstep(-1.7, -0.9, d) * in1);
    o.rgb += (rnd(qt_TexCoord0 * size) - 0.5) / 200.0 * o.a;
    fragColor = o * qt_Opacity;
}
