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

    // Deep glossy slate-blue water base
    vec3 deepSlate = vec3(0.08, 0.14, 0.26);
    vec3 baseWater = mix(color.rgb * 0.55, deepSlate, 0.65) * light;

    // Strong Fresnel sky reflection at grazing angles
    float fresnel = smoothstep(2.0, 26.0, fogFragCoord);
    vec3 skyReflect = vec3(0.68, 0.78, 0.95);
    baseWater = mix(baseWater, skyReflect, fresnel * 0.58);

    // Layered animated ripple highlights
    float r1 = sin(texcoord.x * 42.0 + frameTimeCounter * 2.1) *
               cos(texcoord.y * 36.0 - frameTimeCounter * 1.6);
    float r2 = sin(texcoord.x * 24.0 - frameTimeCounter * 1.3 + texcoord.y * 18.0);
    float ridge = smoothstep(0.25, 0.85, r1 * 0.6 + r2 * 0.4);
    baseWater += vec3(0.32, 0.38, 0.48) * ridge * 0.55;

    color.rgb = baseWater;
    color.a = clamp(color.a * 0.82 + fresnel * 0.12, 0.55, 0.95);

    float fogFactor = clamp((fogFragCoord - far * 0.85) / (far * 0.15), 0.0, 1.0);
    color.rgb = mix(color.rgb, fogColor * vec3(0.92, 0.96, 1.06), fogFactor * fogFactor);

    gl_FragColor = color;
}
