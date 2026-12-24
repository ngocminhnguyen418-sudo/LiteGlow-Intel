#version 120

uniform sampler2D texture;
uniform sampler2D lightmap;
uniform vec3 fogColor;
uniform float far;
uniform float frameTimeCounter;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying float fogFragCoord;

void main() {
    vec4 color = texture2D(texture, texcoord) * glcolor;
    vec3 light = texture2D(lightmap, lmcoord).rgb;

    // Deeper, clearer turquoise-blue water tint
    vec3 deepTint = vec3(0.08, 0.36, 0.62);
    color.rgb = mix(color.rgb, deepTint, 0.35) * light;

    // Cheap branchless shimmer (zero texture lookups)
    float shimmer = sin(texcoord.x * 45.0 + frameTimeCounter * 1.8) *
                    cos(texcoord.y * 45.0 - frameTimeCounter * 1.4);
    color.rgb += vec3(0.06, 0.09, 0.12) * max(shimmer, 0.0);

    color.a = clamp(color.a * 0.72, 0.35, 0.82);

    float fogFactor = clamp((fogFragCoord - far * 0.82) / (far * 0.18), 0.0, 1.0);
    color.rgb = mix(color.rgb, fogColor, fogFactor * fogFactor);

    gl_FragColor = color;
}
