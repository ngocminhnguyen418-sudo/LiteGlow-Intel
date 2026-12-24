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

    // 4-tap lightweight bloom for sunlit leaves, sky, and water sparkles
    vec2 offset = vec2(0.0022, 0.0036);
    vec3 blur = (
        texture2D(colortex0, texcoord + vec2( offset.x,  offset.y)).rgb +
        texture2D(colortex0, texcoord + vec2(-offset.x,  offset.y)).rgb +
        texture2D(colortex0, texcoord + vec2( offset.x, -offset.y)).rgb +
        texture2D(colortex0, texcoord + vec2(-offset.x, -offset.y)).rgb
    ) * 0.25;
    vec3 glow = max(blur - vec3(0.58), vec3(0.0));
    color += glow * 0.42;

    // Filmic tone mapping
    color = acesLite(color * 1.38);

    // Rich saturation without crushing dark caves
    float luma = dot(color, vec3(0.2126, 0.7152, 0.0722));
    color = mix(vec3(luma), color, 1.52);

    // Warm sunlit highlights + cool moody shadows
    vec3 shadowTint = vec3(0.93, 0.97, 1.07);
    vec3 highlightTint = vec3(1.08, 1.02, 0.92);
    color *= mix(shadowTint, highlightTint, smoothstep(0.18, 0.78, luma));

    // Crisp contrast
    color = clamp((color - 0.5) * 1.16 + 0.5, 0.0, 1.0);

    // Very subtle cinematic vignette
    vec2 centered = texcoord - 0.5;
    float vig = 1.0 - dot(centered, centered) * 0.45;
    color *= clamp(vig, 0.78, 1.0);

    gl_FragColor = vec4(color, 1.0);
}
