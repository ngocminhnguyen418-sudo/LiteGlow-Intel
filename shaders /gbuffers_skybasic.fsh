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

    vec3 dir = normalize(viewDir);
    float upDot = clamp(dot(dir, normalize(upPosition)), 0.0, 1.0);

    // Rich deep-blue zenith blending into a soft sunlit horizon
    vec3 zenith = vec3(0.18, 0.48, 0.92);
    vec3 horizon = mix(fogColor, vec3(0.85, 0.92, 1.0), 0.45);
    float grad = pow(upDot, 0.55);

    vec3 finalSky = mix(horizon, zenith, grad);
    gl_FragColor = vec4(finalSky, 1.0);
}
