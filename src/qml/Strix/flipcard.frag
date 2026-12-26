// Three soft lights that float in the dark, one large and glowing, one bright, one small and red.
// Compiled with: qsb --qt6 -o flipcard.frag.qsb flipcard.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the card, in pixels
    float radius;
    float way;      // 0 to 1, once up and down
    vec4 ground; vec4 ink; vec4 ember; vec4 spark;
};
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float past(float x) { float s = x * x * 0.5; return 0.5 - 0.5 * sign(x) * sqrt(1.0 - exp(-s * (1.2732 + 0.14 * s) / (1.0 + 0.14 * s))); }
float bob(float late) { return 5.0 - 5.0 * cos((way + late) * 6.2831853); }
void main() {
    vec2 p = qt_TexCoord0 * size, h = size * 0.5, q = abs(p - h) - h + radius;
    float d = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - radius, px = max(fwidth(d), 0.001);
    float k = min(size.x / 190.0, size.y / 254.0);
    vec3 c = ground.rgb;
    c = mix(c, ink.rgb, 0.95 * past((length(p - vec2(46.0, 46.0 + bob(0.0)) * k) - 46.0 * k) / 16.0));
    c = mix(c, ember.rgb, 0.97 * past((length(p - size + vec2(65.0, 83.0 - bob(0.31)) * k) - 75.0 * k) / 16.0));
    c = mix(c, spark.rgb, 0.62 * past((length(p - vec2(size.x - 23.0 * k, (41.0 + bob(0.69)) * k)) - 17.0 * k) / 14.0));
    c += (rnd(p) - 0.5) / 130.0;
    fragColor = vec4(c, 1.0) * (1.0 - smoothstep(-0.5 * px, 0.5 * px, d)) * qt_Opacity;
}
