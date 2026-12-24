#version 120

uniform vec3 fogColor;
uniform vec3 skyColor;
uniform vec3 upPosition;
uniform vec3 sunPosition;

varying vec4 starData;
varying vec3 viewDir;

void main() {
    if (starData.a > 0.5) {
        gl_FragColor = vec4(starData.rgb, 1.0);
        return;
    }

    vec3 dir = normalize(viewDir);
    float upDot = clamp(dot(dir, normalize(upPosition)), 0.0, 1.0);

    // Rich azure zenith into sunlit horizon
    vec3 zenith = vec3(0.16, 0.45, 0.92);
    vec3 horizon = mix(fogColor, vec3(0.92, 0.94, 1.0), 0.48);
    vec3 finalSky = mix(horizon, zenith, pow(upDot, 0.55));

    // Soft glowing sun halo
    float sunDot = clamp(dot(dir, normalize(sunPosition)), 0.0, 1.0);
    float halo = pow(sunDot, 10.0) * 0.32 + pow(sunDot, 80.0) * 0.45;
    finalSky += vec3(1.0, 0.88, 0.65) * halo;

    gl_FragColor = vec4(finalSky, 1.0);
}
