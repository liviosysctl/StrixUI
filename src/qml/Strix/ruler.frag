// A range as fine strokes: those of the value run from the light into the colour of the picture, and around a handle
// they rise like the water around a boat
// Compiled with: qsb --qt6 -o ruler.frag.qsb ruler.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;
    float low; float high;   // shares of the width
    float two;               // both ends are handles
    float swell;             // 0 at rest, 1 in the hand
    float still;             // only a measure: no handle, all strokes alike
    float pitch;
    vec4 ink; vec4 heart; vec4 dim;
};
float bar(vec2 p, float x, float hw, float hh) { vec2 q = abs(p - vec2(x, size.y * 0.5)) - vec2(hw, hh) + hw; return 1.0 - smoothstep(-0.55, 0.45, length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - hw); }
float rise(float x, float at) { float d = (x - at) / (24.0 + 14.0 * swell); return exp(-d * d); }
void main() {
    vec2 p = qt_TexCoord0 * size;
    float w = size.x - 4.0, count = max(1.0, floor(w / pitch + 0.5)), step1 = w / count;
    float i = clamp(floor((p.x - 2.0) / step1 + 0.5), 0.0, count), x = 2.0 + i * step1;
    float a = 2.0 + low * w, b = 2.0 + high * w;
    float up = max(rise(x, b), two * rise(x, a)) * (1.0 - still);
    float hh = mix(3.0 + up * (4.0 + 3.0 * swell), size.y * 0.5, still);
    // Nothing is no stroke: the first one stands at the very beginning, and would be lit at 0 as well
    float on = smoothstep(a - 0.8, a + 0.2, x) * (1.0 - smoothstep(b - 0.2, b + 0.8, x)) * step(0.0005, high - low);
    float near = mix(0.55 + 0.45 * max(exp(-abs(x - b) / (w * 0.35 + 1.0)), two), 1.0, still);
    float s = bar(p, x, 0.9, hh);
    // From the light into the colour, over the strokes that are lit; between two handles both ends have it
    float way = clamp((x - a) / max(b - a, 1.0), 0.0, 1.0);
    vec4 lit = mix(ink, heart, smoothstep(0.0, 1.0, mix(way, abs(way * 2.0 - 1.0), two)));
    vec4 c = mix(dim, lit * near, on) * s;
    // The handles
    float hold = max(bar(p, b, 1.7, 10.0 + 2.0 * swell), two * bar(p, a, 1.7, 10.0 + 2.0 * swell)) * (1.0 - still);
    c = mix(c, heart, hold);
    vec2 db = p - vec2(b, size.y * 0.5), da = p - vec2(a, size.y * 0.5);
    float g = (exp(-dot(db, db) / 190.0) + two * exp(-dot(da, da) / 190.0)) * (0.10 + 0.14 * swell) * (1.0 - still) * (1.0 - hold);
    c += vec4(heart.rgb * g, g);
    fragColor = c * qt_Opacity;
}
