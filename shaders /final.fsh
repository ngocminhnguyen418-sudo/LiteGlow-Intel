#version 120

uniform sampler2D colortex0;
varying vec2 texcoord;

vec3 acesLite(vec3 x) {
    const float a = 2.51;
    const float b = 0.03;
    const float c = 2.43;
    const float d = 0.59;
    const float e = 0.14;
    return clamp((x * (a * x + b)) / (x * (c * x + d) + e), 0.0, 1.0);
}

void main() {
    vec3 color = texture2D(colortex0, texcoord).rgb;
    color = acesLite(color * 1.12);
    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    color = mix(vec3(luma), color, 1.22);
    color = clamp((color - 0.5) * 1.06 + 0.5, 0.0, 1.0);
    gl_FragColor = vec4(color, 1.0);
}
