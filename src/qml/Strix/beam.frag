// Two lights that run around the edge of a card, always opposite each other: a bright head, and behind it the light
// goes out. They keep one speed all the way, whatever the card's shape is, also around its corners.
// Compiled with: qsb --qt6 -o beam.frag.qsb beam.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the card, in pixels
    float air;      // room around it for the light that falls beside it
    float radius;
    float line;     // how wide the line is; it lies inside the edge
    float span;     // how long a light is, as a share of the way around
    float way;      // 0 to 1, once around
    float glow;     // how much light falls beside the line
    vec4 ink; vec4 ember;
};
void main() {
    vec2 h = size * 0.5, p = qt_TexCoord0 * (size + 2.0 * air) - air - h;
    float r = min(radius, min(h.x, h.y));
    vec2 f = h - r, q = abs(p) - f;
    float d = min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r;
    float px = max(fwidth(d), 0.001);
    // How far along the edge the nearest point of it lies: from the left end of the top, clockwise
    float arc = 1.5707963 * r, half1 = 2.0 * f.x + 2.0 * f.y + 2.0 * arc, s;
    // The left and the lower side are the right and the upper one turned by half
    bool turned = q.x > q.y || min(q.x, q.y) > 0.0 ? p.x < 0.0 : p.y > 0.0;
    vec2 u = turned ? -p : p;
    if (min(q.x, q.y) > 0.0) s = u.y < 0.0 ? 2.0 * f.x + r * atan(u.x - f.x, -(u.y + f.y)) : 2.0 * f.x + arc + 2.0 * f.y + r * atan(u.y - f.y, u.x - f.x);
    else s = q.x > q.y ? 2.0 * f.x + arc + u.y + f.y : u.x + f.x;
    if (turned) s += half1;
    float whole = 2.0 * half1;
    // The nearer one of the two, and where in it: -1 at its end, 1 at its head
    float one = mod(s - way * whole + 0.5 * whole, whole) - 0.5 * whole;
    float two = mod(s - way * whole, whole) - 0.5 * whole;
    vec3 c = abs(one) < abs(two) ? ink.rgb : ember.rgb;
    float x = (abs(one) < abs(two) ? one : two) / (0.5 * span * whole);
    float lit = smoothstep(-1.0, 0.25, x) * (1.0 - smoothstep(0.86, 1.0, x));
    float edge = smoothstep(-line - 0.5 * px, -line + 0.5 * px, d) * (1.0 - smoothstep(-0.5 * px, 0.5 * px, d));
    float beside = exp(-max(-line - d, d) / 6.0) * (1.0 - edge) * smoothstep(1.15, 0.6, abs(x)) * (d > 0.0 ? 0.30 * (1.0 - smoothstep(0.4 * air, air, d)) : 0.24);
    float a = lit * edge + glow * lit * beside;
    fragColor = vec4(c, 1.0) * a * qt_Opacity;
}
