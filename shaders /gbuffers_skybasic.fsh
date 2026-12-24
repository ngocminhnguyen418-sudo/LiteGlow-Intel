#version 120

uniform vec3 fogColor;
uniform vec3 skyColor;
uniform vec3 upPosition;

varying vec4 starData;
varying vec3 viewDir;

void main() {
    if (starData.a > 0.5) {
        gl_FragColor = vec4(starData.rgb, 1.0);
        return;
    }

    float upDot = clamp(dot(normalize(viewDir), normalize(upPosition)), 0.0, 1.0);
    float grad = smoothstep(0.0, 0.65, upDot);
    vec3 finalSky = mix(fogColor, skyColor * vec3(0.95, 1.0, 1.08), grad);

    gl_FragColor = vec4(finalSky, 1.0);
}
