// Large figures in the light of the sky: bright where it comes from, going out on the far side
// Compiled with: qsb --qt6 -o letters.frag.qsb letters.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf { mat4 qt_Matrix; float qt_Opacity; vec2 way; vec4 ink; float least; };
layout(binding = 1) uniform sampler2D source;
void main() {
    vec4 t = texture(source, qt_TexCoord0);
    float s = dot(qt_TexCoord0 - 0.5, way) + 0.5;
    float l = mix(least, 1.0, smoothstep(0.0, 1.0, s));
    fragColor = vec4(mix(vec3(1.0), ink.rgb, 0.55) * t.rgb * l, t.a * mix(0.72, 1.0, smoothstep(0.0, 1.0, s))) * qt_Opacity;
}
