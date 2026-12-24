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
    vec3 light = texture2D(lightmap, lmcoord).rgb;

    color.rgb = mix(color.rgb, vec3(0.14, 0.42, 0.68), 0.25) * light;
    color.a = clamp(color.a * 0.78, 0.25, 0.85);

    float fogFactor = clamp((fogFragCoord - far * 0.68) / (far * 0.32), 0.0, 1.0);
    color.rgb = mix(color.rgb, fogColor, fogFactor * fogFactor);

    gl_FragColor = color;
}
