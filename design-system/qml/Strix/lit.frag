// The light of the sky on a plate: its edge catches it on the side where the sun or the moon stands, a little of it
// lies on the plate there. Its dots show only where something calls them (Dust.qml).
// Compiled with: qsb --qt6 -o lit.frag.qsb lit.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the plate, in pixels
    vec4 corners;   // top left, top right, bottom right, bottom left
    vec4 open;      // left, top, right, bottom: 0 where the plate joins another one and has no edge
    vec2 from;      // where the light stands, in pixels of the plate
    vec4 ink;       // its colour
    vec4 spark;     // that of the dots
    vec2 pointer; vec2 tail;    // the pointer and what trails behind it
    vec4 wave;      // its middle, how far its front is, how strong it is
    float rim; float pool; float dots; float near; float stir; float time; float turn;
};
float box(vec2 p, vec2 h, vec4 c) { float r = p.x < 0.0 ? (p.y < 0.0 ? c.x : c.w) : (p.y < 0.0 ? c.y : c.z); vec2 q = abs(p) - h + r; return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r; }
float rnd(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
// How much of the light a dot has: from the pointer and its trail, and from the wave that goes through
float called(vec2 at, float own, vec2 one, vec2 two, vec2 from) {
    vec2 run = two - one, w = at - one;
    float t = clamp(dot(w, run) / max(dot(run, run), 1.0), 0.0, 1.0);
    w -= run * t;
    float glow = near * exp(-dot(w, w) / mix(8200.0, 1800.0, t)) * (1.0 - 0.55 * stir * (0.5 + 0.5 * sin(time * (2.4 + 2.6 * own) + 6.2832 * own)));
    float s = length(at - from) - wave.z;
    float band = wave.w * (s > 0.0 ? exp(-s * s / 900.0) : exp(s / 70.0)) * (0.35 + 0.65 * own);
    return min(glow + band, 1.0);
}
void main() {
    vec2 p = qt_TexCoord0 * size, h = size * 0.5, c = p - h;
    float d = box(c, h, corners);
    vec2 e = vec2(0.75, 0.0);
    vec2 n = vec2(box(c + e.xy, h, corners) - box(c - e.xy, h, corners), box(c + e.yx, h, corners) - box(c - e.yx, h, corners));
    n = n / max(length(n), 1e-4) * turn;
    vec2 way = from - p; float far = length(way); way /= max(far, 1.0);
    float faces = max(dot(n, way), 0.0);
    float falls = 0.42 + 0.58 / (1.0 + pow(far / 620.0, 2.0));
    vec2 m = n * turn;
    float edge = 1.0 - max(max(max(-m.x, 0.0) * (1.0 - open.x), max(-m.y, 0.0) * (1.0 - open.y)), max(max(m.x, 0.0) * (1.0 - open.z), max(m.y, 0.0) * (1.0 - open.w)));
    float line = smoothstep(-1.75, -0.75, d) * (1.0 - smoothstep(-0.6, 0.1, d));
    float inside = 1.0 - smoothstep(-0.8, 0.0, d);
    float l = rim * line * edge * (0.10 + 0.80 * pow(faces, 1.4) * falls);
    // The light that lies on the plate beside that edge
    vec2 q = clamp(from, vec2(0.0), size);
    float reach = 70.0 + 0.55 * min(size.x, size.y);
    float lies = exp(-length(p - q) / reach) * falls;
    l += pool * inside * lies * 0.15;
    // The dots
    float k = 0.0;
    if (dots > 0.0) {
        vec2 cell = floor(p / 8.0);
        float has = called((cell + 0.5) * 8.0, rnd(cell + 7.0), pointer, tail, wave.xy);
        float big = mix(0.070, 0.165, has);
        k = inside * dots * has * 0.34 * (1.0 - smoothstep(big, big + 0.075, length(fract(p / 8.0) - 0.5)));
    }
    l += (rnd(p) - 0.5) * 0.006 * inside * step(0.001, pool);
    l = max(l, 0.0);
    fragColor = vec4(ink.rgb * l + spark.rgb * k, l + k) * qt_Opacity;
}
