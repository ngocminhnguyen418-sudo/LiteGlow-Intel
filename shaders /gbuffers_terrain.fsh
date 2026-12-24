#version 120

uniform sampler2D texture;
uniform sampler2D lightmap;
uniform vec3 fogColor;
uniform float far;

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying float fogFragCoord;

void main() {
    vec4 color = texture2D(texture, texcoord) * glcolor;
    if (color.a < 0.1) discard;

    vec3 light = texture2D(lightmap, lmcoord).rgb;
    float blockLight = clamp((lmcoord.x - 0.05) * 1.1, 0.0, 1.0);
    vec3 warmTint = vec3(1.18, 0.96, 0.72);
    light = mix(light, light * warmTint, blockLight * blockLight * 0.35);

    color.rgb *= light;

    float fogFactor = clamp((fogFragCoord - far * 0.68) / (far * 0.32), 0.0, 1.0);
    fogFactor = fogFactor * fogFactor * (3.0 - 2.0 * fogFactor);
    color.rgb = mix(color.rgb, fogColor, fogFactor);

    gl_FragColor = color;
}
