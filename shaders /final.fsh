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

    // Soft 4-tap dreamy bloom for clouds, blossoms, and water highlights
    vec2 offset = vec2(0.0028, 0.0044);
    vec3 blur = (
        texture2D(colortex0, texcoord + vec2( offset.x,  offset.y)).rgb +
        texture2D(colortex0, texcoord + vec2(-offset.x,  offset.y)).rgb +
        texture2D(colortex0, texcoord + vec2( offset.x, -offset.y)).rgb +
        texture2D(colortex0, texcoord + vec2(-offset.x, -offset.y)).rgb
    ) * 0.25;
    vec3 glow = max(blur - vec3(0.55), vec3(0.0));
    color += glow * 0.48;

    color = acesLite(color * 1.35);

    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    color = mix(vec3(luma), color, 1.36);

    // Subtle cool-shadow / soft-rose highlight balance
    vec3 shadowTint = vec3(0.90, 0.94, 1.08);
    vec3 highlightTint = vec3(1.06, 1.00, 0.98);
    color *= mix(shadowTint, highlightTint, smoothstep(0.18, 0.80, luma));

    color = clamp((color - 0.5) * 1.15 + 0.5, 0.0, 1.0);

    gl_FragColor = vec4(color, 1.0);
}
