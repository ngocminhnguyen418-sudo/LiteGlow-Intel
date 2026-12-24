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

    // Deeper crystal-clear ocean tint
    vec3 deepTint = vec3(0.04, 0.30, 0.58);
    vec3 baseWater = mix(color.rgb, deepTint, 0.42) * light;

    // Cheap faked Fresnel sky reflection based on view distance
    float fresnel = smoothstep(4.0, 28.0, fogFragCoord);
    vec3 skyReflect = mix(vec3(0.55, 0.78, 1.0), fogColor * 1.15, 0.35);
    baseWater = mix(baseWater, skyReflect, fresnel * 0.48);

    // Dual-layer sunlit surface sparkle (branchless)
    float s1 = sin(texcoord.x * 55.0 + frameTimeCounter * 1.9) *
               cos(texcoord.y * 55.0 - frameTimeCounter * 1.5);
    float s2 = sin(texcoord.x * 28.0 - frameTimeCounter * 1.2) *
               cos(texcoord.y * 28.0 + frameTimeCounter * 1.7);
    float sparkle = max(s1 + s2 * 0.5, 0.0);
    baseWater += vec3(0.14, 0.19, 0.24) * (sparkle * sparkle);

    color.rgb = baseWater;
    color.a = clamp(color.a * 0.74 + fresnel * 0.14, 0.38, 0.90);

    float fogFactor = clamp((fogFragCoord - far * 0.84) / (far * 0.16), 0.0, 1.0);
    color.rgb = mix(color.rgb, fogColor * vec3(0.95, 1.0, 1.08), fogFactor * fogFactor);

    gl_FragColor = color;
}
