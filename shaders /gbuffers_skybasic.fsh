#version 120

uniform vec3 fogColor;
uniform vec3 upPosition;
uniform vec3 sunPosition;
uniform float frameTimeCounter;

varying vec4 starData;
varying vec3 viewDir;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void main() {
    if (starData.a > 0.5) {
        gl_FragColor = vec4(starData.rgb, 1.0);
        return;
    }

    vec3 dir = normalize(viewDir);
    float upDot = clamp(dot(dir, normalize(upPosition)), 0.0, 1.0);

    // Rich anime blue zenith fading into a bright pastel horizon
    vec3 zenith = vec3(0.22, 0.44, 0.85);
    vec3 horizon = vec3(0.76, 0.84, 0.96);
    vec3 sky = mix(horizon, zenith, pow(upDot, 0.55));

    // Soft glowing sun haze
    float sunDot = clamp(dot(dir, normalize(sunPosition)), 0.0, 1.0);
    sky += vec3(1.0, 0.92, 0.85) * (pow(sunDot, 12.0) * 0.28 + pow(sunDot, 70.0) * 0.42);

    // Fast 2-layer procedural cumulus clouds (zero raymarching)
    if (upDot > 0.02) {
        vec2 uv = dir.xz / (upDot + 0.18) * 1.45 + vec2(frameTimeCounter * 0.012, 0.0);
        float c1 = noise(uv * 1.2);
        float c2 = noise(uv * 2.6 + vec2(3.1, 1.7));
        float cloud = smoothstep(0.50, 0.78, c1 * 0.72 + c2 * 0.28);
        vec3 cloudColor = mix(vec3(0.78, 0.84, 0.94), vec3(1.0, 0.98, 0.96), smoothstep(0.52, 0.76, c1));
        sky = mix(sky, cloudColor, cloud * smoothstep(0.02, 0.18, upDot) * 0.92);
    }

    gl_FragColor = vec4(sky, 1.0);
}
