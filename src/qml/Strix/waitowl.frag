// The owl of Strix as one line that runs through its outline, its wing, its feet and its feathers at once, each as long
// as it is; where it runs it is brightest. The numbers after the points say how far along the line they lie, 0 to 360.
// Compiled with: qsb --qt6 -o waitowl.frag.qsb waitowl.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix; float qt_Opacity;
    vec2 size;      // of the item, in pixels
    float unit;     // how large one pixel of the drawing is: it is 118 by 206, with 14 around it
    float way;      // 0 to 1
    float once;     // 1: it is drawn from nothing to its end; 0: the line leaves, comes back, and so on
    float awake;    // the eyes, whatever the line does
    float line;     // how wide the line is, in pixels of the drawing
    vec4 ink; vec4 eye;
};
float near = 99.0, tip = 99.0, from, upto;
// One piece of the line, as far as it is to be seen; its round end is part of it
void part(vec2 p, vec2 a, vec2 b, vec2 s, float lo, float hi) {
    vec2 r = (vec2(lo, hi) - s.x) / (s.y - s.x);
    if (r.y < 0.0 || r.x > 1.0) return;
    vec2 e = b - a;
    near = min(near, length(p - a - e * clamp(dot(p - a, e) / dot(e, e), max(r.x, 0.0), min(r.y, 1.0))));
    if (r.y <= 1.0) tip = min(tip, length(p - a - e * r.y));
}
void seg(vec2 p, vec2 a, vec2 b, float s, float t) {
    part(p, a, b, vec2(s, t), from, upto);
    part(p, a, b, vec2(s, t), from + 360.0, upto + 360.0);
}
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size / unit + vec2(79.0, 127.0);
    float px = 1.0 / unit, open;
    if (once > 0.5) {
        // Drawn: slow at both ends, and at last the eyes open
        float t = min(way / 0.82, 1.0);
        from = 0.0; upto = 360.0 * smoothstep(0.0, 1.0, t) + 0.01;
        open = smoothstep(0.80, 0.98, way);
        
    } else {
        // The line leaves with its end and comes back with its head, while it runs on
        float t = way * 2.0, off = 365.0 - 360.0 * way;
        if (t < 1.0) { from = 1.0 + 358.0 * smoothstep(0.0, 1.0, t) - off; upto = 360.0 - off; }
        else { from = -off; upto = 359.0 * smoothstep(0.0, 1.0, t - 1.0) - off; }
        float whole = upto - from;
        from = mod(from, 360.0) - 360.0; upto = from + whole;
        open = 0.12 + 0.88 * smoothstep(0.30, 0.45, way) * (1.0 - smoothstep(0.62, 1.0, way));
    }
    open = max(open, awake);
    // The outline
    seg(p, vec2(110.0, 199.0), vec2(120.5, 178.0), 0.0, 18.79); seg(p, vec2(120.5, 178.0), vec2(127.4, 148.0), 18.79, 43.42);
    seg(p, vec2(127.4, 148.0), vec2(128.6, 118.0), 43.42, 67.45); seg(p, vec2(128.6, 118.0), vec2(126.5, 92.5), 67.45, 87.92);
    seg(p, vec2(126.5, 92.5), vec2(127.6, 78.0), 87.92, 99.56); seg(p, vec2(127.6, 78.0), vec2(127.0, 66.0), 99.56, 109.17);
    seg(p, vec2(127.0, 66.0), vec2(123.4, 53.5), 109.17, 119.58); seg(p, vec2(123.4, 53.5), vec2(121.6, 41.0), 119.58, 129.68);
    seg(p, vec2(121.6, 41.0), vec2(120.0, 29.5), 129.68, 138.97); seg(p, vec2(120.0, 29.5), vec2(114.0, 40.0), 138.97, 148.65);
    seg(p, vec2(114.0, 40.0), vec2(109.4, 47.6), 148.65, 155.76); seg(p, vec2(109.4, 47.6), vec2(101.0, 46.4), 155.76, 162.55);
    seg(p, vec2(101.0, 46.4), vec2(93.0, 46.2), 162.55, 168.95); seg(p, vec2(93.0, 46.2), vec2(85.0, 46.4), 168.95, 175.36);
    seg(p, vec2(85.0, 46.4), vec2(76.6, 47.6), 175.36, 182.15); seg(p, vec2(76.6, 47.6), vec2(72.0, 40.0), 182.15, 189.26);
    seg(p, vec2(72.0, 40.0), vec2(66.5, 29.5), 189.26, 198.74); seg(p, vec2(66.5, 29.5), vec2(64.6, 41.0), 198.74, 208.07);
    seg(p, vec2(64.6, 41.0), vec2(62.8, 53.5), 208.07, 218.17); seg(p, vec2(62.8, 53.5), vec2(58.6, 66.0), 218.17, 228.73);
    seg(p, vec2(58.6, 66.0), vec2(57.6, 78.0), 228.73, 238.36); seg(p, vec2(57.6, 78.0), vec2(57.5, 90.0), 238.36, 247.96);
    seg(p, vec2(57.5, 90.0), vec2(51.5, 103.0), 247.96, 259.42); seg(p, vec2(51.5, 103.0), vec2(41.0, 127.0), 259.42, 280.38);
    seg(p, vec2(41.0, 127.0), vec2(32.0, 154.0), 280.38, 303.16); seg(p, vec2(32.0, 154.0), vec2(29.0, 178.0), 303.16, 322.51);
    seg(p, vec2(29.0, 178.0), vec2(30.5, 202.0), 322.51, 341.75); seg(p, vec2(30.5, 202.0), vec2(36.5, 224.0), 341.75, 360.0);
    // The wing and the feet
    seg(p, vec2(69.5, 95.5), vec2(65.0, 121.0), 0.0, 70.7); seg(p, vec2(65.0, 121.0), vec2(62.0, 148.0), 70.7, 144.88);
    seg(p, vec2(62.0, 148.0), vec2(57.5, 178.0), 144.88, 227.71); seg(p, vec2(57.5, 178.0), vec2(50.0, 205.0), 227.71, 304.23);
    seg(p, vec2(50.0, 205.0), vec2(42.5, 224.0), 304.23, 360.0); seg(p, vec2(110.0, 199.0), vec2(96.0, 206.0), 0.0, 91.36);
    seg(p, vec2(96.0, 206.0), vec2(70.0, 206.0), 91.36, 243.12); seg(p, vec2(70.0, 206.0), vec2(50.0, 205.0), 243.12, 360.0);
    // The feathers; many small lines have no heads
    float head = tip;
    seg(p, vec2(78.0, 112.0), vec2(80.5, 113.13), 0.0, 11.25); seg(p, vec2(80.5, 113.13), vec2(83.0, 113.5), 11.25, 22.5);
    seg(p, vec2(83.0, 113.5), vec2(85.5, 113.13), 22.5, 33.75); seg(p, vec2(85.5, 113.13), vec2(88.0, 112.0), 33.75, 45.0);
    seg(p, vec2(96.0, 114.0), vec2(98.5, 115.13), 45.0, 56.25); seg(p, vec2(98.5, 115.13), vec2(101.0, 115.5), 56.25, 67.5);
    seg(p, vec2(101.0, 115.5), vec2(103.5, 115.13), 67.5, 78.75); seg(p, vec2(103.5, 115.13), vec2(106.0, 114.0), 78.75, 90.0);
    seg(p, vec2(78.0, 132.0), vec2(80.5, 133.13), 90.0, 101.25); seg(p, vec2(80.5, 133.13), vec2(83.0, 133.5), 101.25, 112.5);
    seg(p, vec2(83.0, 133.5), vec2(85.5, 133.13), 112.5, 123.75); seg(p, vec2(85.5, 133.13), vec2(88.0, 132.0), 123.75, 135.0);
    seg(p, vec2(96.0, 134.0), vec2(98.5, 135.13), 135.0, 146.25); seg(p, vec2(98.5, 135.13), vec2(101.0, 135.5), 146.25, 157.5);
    seg(p, vec2(101.0, 135.5), vec2(103.5, 135.13), 157.5, 168.75); seg(p, vec2(103.5, 135.13), vec2(106.0, 134.0), 168.75, 180.0);
    seg(p, vec2(78.0, 152.0), vec2(80.5, 153.13), 180.0, 191.25); seg(p, vec2(80.5, 153.13), vec2(83.0, 153.5), 191.25, 202.5);
    seg(p, vec2(83.0, 153.5), vec2(85.5, 153.13), 202.5, 213.75); seg(p, vec2(85.5, 153.13), vec2(88.0, 152.0), 213.75, 225.0);
    seg(p, vec2(96.0, 154.0), vec2(98.5, 155.13), 225.0, 236.25); seg(p, vec2(98.5, 155.13), vec2(101.0, 155.5), 236.25, 247.5);
    seg(p, vec2(101.0, 155.5), vec2(103.5, 155.13), 247.5, 258.75); seg(p, vec2(103.5, 155.13), vec2(106.0, 154.0), 258.75, 270.0);
    seg(p, vec2(78.0, 172.0), vec2(80.5, 173.13), 270.0, 281.25); seg(p, vec2(80.5, 173.13), vec2(83.0, 173.5), 281.25, 292.5);
    seg(p, vec2(83.0, 173.5), vec2(85.5, 173.13), 292.5, 303.75); seg(p, vec2(85.5, 173.13), vec2(88.0, 172.0), 303.75, 315.0);
    seg(p, vec2(96.0, 174.0), vec2(98.5, 175.13), 315.0, 326.25); seg(p, vec2(98.5, 175.13), vec2(101.0, 175.5), 326.25, 337.5);
    seg(p, vec2(101.0, 175.5), vec2(103.5, 175.13), 337.5, 348.75); seg(p, vec2(103.5, 175.13), vec2(106.0, 174.0), 348.75, 360.0);
    float wide = 0.5 * max(line, px);
    float a = 1.0 - smoothstep(wide - 0.5 * px, wide + 0.5 * px, near);
    a = max(a, 0.34 * exp(-max(near - wide, 0.0) / 3.4));
    // The head of the line
    a = max(a, 0.5 * exp(-max(head - wide, 0.0) / 4.0) * step(head, 98.0) * (1.0 - awake));
    vec4 o = vec4(ink.rgb, 1.0) * a;
    // The eyes
    float d = min(length(p - vec2(106.3, 65.8)), length(p - vec2(79.7, 65.8))) - 6.2;
    float b = open * max(1.0 - smoothstep(-0.5 * px, 0.5 * px, d), 0.45 * open * exp(-max(d, 0.0) / 4.5));
    o = vec4(eye.rgb, 1.0) * b + o * (1.0 - b);
    fragColor = o * qt_Opacity;
}
