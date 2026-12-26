// A cloth of fine dots that hangs in waves: a dot on a crest is bright, one in a trough nearly gone
// Compiled with: qsb --qt6 -o dotwave.frag.qsb dotwave.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // in pixels
    vec2 count;     // dots across and down, up to 80 down
    float wave;     // where the waves are, comes back to itself after ten pi
    float swing;    // how far a dot rises, in pixels
    float radius;   // of the corners of the card it lies in
    float power;    // how strong the light is
    vec4 ink;
};
void main() {
    vec2 p = qt_TexCoord0 * size;
    float a = 0.0;
    int rows = int(min(count.y, 80.0));
    for (int j = 0; j < rows; j++) {
        float v = float(j) / float(rows - 1);
        // The dot of this row that may lie here: the rows are moved, but not bent sideways
        float i = clamp(floor(((p.x / size.x - 0.02 - 0.10 * v) / 1.02) * (count.x - 1.0) + 0.5), 0.0, count.x - 1.0), u = i / (count.x - 1.0);
        float z = 0.5 * sin(u * 5.2 + wave + v * 2.2) + 0.5 * sin(v * 4.4 - wave * 0.8 + u * 2.0);
        vec2 at = vec2(size.x * (0.02 + 1.02 * u + 0.10 * v), size.y * (0.34 + 0.62 * v) - z * swing * (0.5 + v));
        float r = 0.55 + 0.75 * v;
        float s = 1.0 - smoothstep(r - 0.5, r + 0.5, length(p - at));
        if (s <= 0.0) continue;
        a += s * (1.0 - a) * clamp(0.1 + (z + 0.6) * 0.42, 0.03, 0.8) * clamp((at.x / size.x - 0.1) * 1.5, 0.0, 1.0);
    }
    vec2 q = abs(p - size * 0.5) - size * 0.5 + radius;
    a *= power * (1.0 - smoothstep(-1.0, 0.0, length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius)) * qt_Opacity;
    fragColor = vec4(ink.rgb * a, a);
}
