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

    // Warm golden glow for torches/lanterns
    float blockLight = clamp((lmcoord.x - 0.05) * 1.1, 0.0, 1.0);
    light = mix(light, light * vec3(1.25, 0.95, 0.65), blockLight * blockLight * 0.45);

    // Subtle crisp sunlight warmth on open-sky blocks
    float skyLight = clamp(lmcoord.y, 0.0, 1.0);
    light *= mix(vec3(0.92, 0.95, 1.05), vec3(1.06, 1.02, 0.96), skyLight);

    color.rgb *= light;

    // Push fog back (0.82 to 1.0 of far) so trees and terrain stay crisp
    float fogFactor = clamp((fogFragCoord - far * 0.82) / (far * 0.18), 0.0, 1.0);
    fogFactor = fogFactor * fogFactor * (3.0 - 2.0 * fogFactor);
    color.rgb = mix(color.rgb, fogColor * vec3(0.95, 1.0, 1.06), fogFactor);

    gl_FragColor = color;
}
