#version 120

uniform sampler2D texture;
uniform sampler2D lightmap;
uniform vec3 fogColor;
uniform vec3 sunPosition;
uniform float far;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying float fogFragCoord;
varying vec3 vNormal;

void main() {
    vec4 color = texture2D(texture, texcoord) * glcolor;
    if (color.a < 0.1) discard;

    vec3 light = texture2D(lightmap, lmcoord).rgb;

    // 1. Directional sunlit warmth vs. cool ambient shade (faked shadows)
    vec3 sunDir = normalize(sunPosition);
    float ndl = clamp(dot(normalize(vNormal), sunDir), 0.0, 1.0);
    float skyLight = clamp(lmcoord.y, 0.0, 1.0);

    vec3 sunTint = vec3(1.16, 1.04, 0.88);
    vec3 shadeTint = vec3(0.82, 0.89, 1.06);
    vec3 dirLight = mix(shadeTint, sunTint, ndl);
    light *= mix(vec3(1.0), dirLight, skyLight * 0.65);

    // 2. Rich golden-amber torch, glowstone & lantern light
    float blockLight = clamp((lmcoord.x - 0.04) * 1.15, 0.0, 1.0);
    float torchCurve = blockLight * blockLight * (3.0 - 2.0 * blockLight);
    vec3 torchColor = vec3(1.42, 0.96, 0.56);
    light = mix(light, light * torchColor, torchCurve * 0.72);

    color.rgb *= light;

    // 3. Soft horizon fog
    float fogFactor = clamp((fogFragCoord - far * 0.82) / (far * 0.18), 0.0, 1.0);
    fogFactor = fogFactor * fogFactor * (3.0 - 2.0 * fogFactor);
    color.rgb = mix(color.rgb, fogColor * vec3(0.95, 1.0, 1.06), fogFactor);

    gl_FragColor = color;
}
