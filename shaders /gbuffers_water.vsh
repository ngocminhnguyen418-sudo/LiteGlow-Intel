#version 120

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying float fogFragCoord;

uniform float frameTimeCounter;
uniform vec3 cameraPosition;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor  = gl_Color;

    vec4 position = gl_Vertex;
    vec3 worldPos = position.xyz + cameraPosition;
    float ripple = sin(worldPos.x * 1.6 + frameTimeCounter * 2.4) *
                   cos(worldPos.z * 1.6 + frameTimeCounter * 1.9) * 0.032;
    position.y += ripple;

    vec4 mvPos = gl_ModelViewMatrix * position;
    fogFragCoord = length(mvPos.xyz);
    gl_Position = gl_ProjectionMatrix * mvPos;
}
