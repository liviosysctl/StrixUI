// The owl of DotOwl.qml in dots, on the graphics card. The screen is a grid of dots `pitch` apart;
// each dot is as large as the owl is light there. The owl comes from an atlas of frames: the light
// in one texture, in the other its region (red) and that region blurred (green). Two frames are
// mixed, so a slow owl still moves smoothly. Around the owl its edge frays in drifting patches and
// a faint mist trails to the left; the pointer makes the dots near it grow, a press runs out as a
// wave, and a fine ring of dots in the accent stands around the head. When the theme comes, the
// dots are set from the top, each first as a square pixel that settles into its round dot.
// Compiled with: qsb --qt6 --qsbversion 9 -o dotowl.frag.qsb dotowl.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float pitch;      // between two dots, in pixels
    float time;       // seconds
    float revealAt;   // when the dots began to be set, in the same seconds
    float glow;       // the soft light around each dot
    float lift;       // 1 lights the middle of the ground (the light variant)
    vec2 size;        // of the item, in pixels
    vec4 rect;        // where the owl's frame lies: x, y, width, height in pixels
    vec4 frames;      // the two frames shown and how much of the second: first, second, mix
    vec4 grid;        // the atlas: columns, rows, and one frame's size in texels
    vec4 fade;        // how far the owl fades out at its frame's left, right, top and bottom edge
    vec4 ground;
    vec4 ink;
    vec4 accent;
    vec4 ring;        // centre x, y and radius in pixels; w 1 shows it
    vec4 pointer;     // x, y in pixels, z how present it is
    vec4 wave0;       // a press: x, y, when, strength
    vec4 wave1;
    vec4 wave2;
    vec4 wave3;
};
layout(binding = 1) uniform sampler2D lightTex;
layout(binding = 2) uniform sampler2D shapeTex;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
    float v = 0.0, a = 0.5;
    for (int i = 0; i < 4; i++) { v += a * noise(p); p = p * 2.03 + 17.1; a *= 0.5; }
    return v;
}

// Light, region and soft region of frame i at u (0 to 1 across the owl's frame)
vec3 cellAt(float i, vec2 u) {
    float col = mod(i, grid.x), row = floor(i / grid.x);
    vec2 edge = vec2(0.5) / grid.zw;
    vec2 uv = (vec2(col, row) + clamp(u, edge, vec2(1.0) - edge)) / grid.xy;
    return vec3(texture(lightTex, uv).r, texture(shapeTex, uv).rg);
}

// The owl at u, the two frames mixed; outside its frame, and towards the edges the frame cuts it
// off, the region fades
vec3 owlAt(vec2 u) {
    vec3 s = mix(cellAt(frames.x, u), cellAt(frames.y, u), frames.z);
    vec4 f = max(fade, vec4(0.001));
    float inside = smoothstep(0.0, f.x, u.x) * (1.0 - smoothstep(1.0 - f.y, 1.0, u.x))
        * smoothstep(0.0, f.z, u.y) * (1.0 - smoothstep(1.0 - f.w, 1.0, u.y))
        * step(0.0, u.x) * step(u.x, 1.0) * step(0.0, u.y) * step(u.y, 1.0);
    return vec3(s.x, s.y * inside, s.z * inside);
}

float wave(vec4 w, vec2 cell) {
    float age = time - w.z;
    if (age < 0.0 || age > 2.5) return 0.0;
    float front = length(cell - w.xy) - age * 1.8 * 1000.0 * pitch / 6.0;
    return exp(-pow(front / (pitch * 3.0), 2.0)) * exp(-age * 1.6) * w.w;
}

void main() {
    vec2 frag = qt_TexCoord0 * size;
    vec2 index = floor(frag / pitch);
    vec2 cell = (index + 0.5) * pitch;
    vec2 u = (cell - rect.xy) / rect.zw;

    vec3 s = owlAt(u);
    float light = s.x, region = s.y, near = s.z;
    // Further out, a little to the left: where the mist gathers
    float wide = owlAt(u + vec2(-0.05, -0.01)).z;

    float v = pow(light, 0.8) * region * 1.15;
    // The edge frays: its dots thin out in drifting patches
    float drift = fbm(index * 0.11 + vec2(time * 0.18, -time * 0.07));
    v *= smoothstep(0.15, 0.6, near + (drift - 0.5) * 0.7);
    // Mist around the owl and trailing to the left, moving slowly
    float wisp = smoothstep(0.5, 0.85, fbm(vec2(index.x * 0.035 + time * 0.12, index.y * 0.09)));
    v += wisp * clamp(wide * 2.2 - region, 0.0, 1.0) * 0.3;

    // The pointer: dots near it grow, and the grid shows around it. Presses run out as waves
    float d2 = dot(cell - pointer.xy, cell - pointer.xy);
    float lens = exp(-d2 / (2.0 * pow(170.0 * pitch / 6.0, 2.0))) * pointer.z;
    float waves = wave(wave0, cell) + wave(wave1, cell) + wave(wave2, cell) + wave(wave3, cell);

    // The ring: a fine circle of dots in the accent around the head
    float onRing = ring.w > 0.5 ? 1.0 - smoothstep(pitch * 0.4, pitch * 0.9, abs(length(cell - ring.xy) - ring.z)) : 0.0;
    float ringDot = onRing * 0.5;
    float isRing = step(v, ringDot) * step(0.01, ringDot);
    v = max(v, ringDot);
    v *= 1.0 + 0.55 * lens + 0.8 * waves;

    // Set from the top when the theme comes: each dot pops a moment after the one above it,
    // first as a square pixel, then settles into its round dot
    float age = time - revealAt;
    float appear = (cell.y / size.y) * 1.1 + hash(index) * 0.35;
    float k = clamp((age - appear) / 0.28, 0.0, 1.0);
    float pop = k < 1.0 ? smoothstep(0.0, 1.0, k) * (1.0 + 0.6 * sin(k * 3.1416)) : 1.0;
    bool square = k > 0.0 && k < 0.7;

    float r = 0.5 * pitch * sqrt(clamp(v, 0.0, 1.0)) * 0.95 * pop;
    vec2 off = abs(frag - cell);
    float dist = square ? max(off.x, off.y) * 1.15 : length(frag - cell);
    float disc = 1.0 - smoothstep(r - 0.6, r + 0.6, dist);
    float halo = exp(-dist * dist / max(r * r * 2.6, 0.01)) * 0.3 * glow * (1.0 - smoothstep(0.6, 1.0, max(off.x, off.y) / (0.5 * pitch)));
    // The grid itself, faint everywhere and clearer under the pointer and in a wave
    float dots = (1.0 - smoothstep(pitch * 0.09 - 0.5, pitch * 0.09 + 0.5, length(frag - cell))) * (0.1 + 0.35 * lens + 0.5 * waves) * step(0.0, age - appear * 0.5);

    vec3 tint = mix(ink.rgb, accent.rgb, isRing);
    vec2 q = (frag / size - 0.5) * vec2(size.x / size.y, 1.0);
    vec3 base = ground.rgb + lift * 0.05 * (1.0 - smoothstep(0.0, 0.9, length(q)));
    float flash = k > 0.0 && k < 1.0 ? 1.0 + 0.5 * sin(k * 3.1416) : 1.0;
    vec3 c = mix(base, tint, clamp(max(disc, dots) * flash, 0.0, 1.0));
    c += tint * halo;
    fragColor = vec4(c, 1.0) * qt_Opacity;
}
