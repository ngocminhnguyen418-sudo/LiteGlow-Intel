#version 120

#define WAVING_FOLIAGE 1

varying vec2 texcoord;
varying vec2 lmcoord;
varying vec4 glcolor;
varying float fogFragCoord;
varying vec3 vNormal;

attribute vec4 mc_Entity;

uniform float frameTimeCounter;
uniform vec3 cameraPosition;

void main() {
    texcoord = (gl_TextureMatrix[0] * gl_MultiTexCoord0).xy;
    lmcoord  = (gl_TextureMatrix[1] * gl_MultiTexCoord1).xy;
    glcolor  = gl_Color;
    vNormal  = normalize(gl_NormalMatrix * gl_Normal);

    vec4 position = gl_Vertex;

#if WAVING_FOLIAGE == 1
    int id = int(mc_Entity.x + 0.5);
    bool isFoliage = (id == 31 || id == 175 || id == 18 || id == 161);
    if (isFoliage) {
        vec3 worldPos = position.xyz + cameraPosition;
        float wave = sin(frameTimeCounter * 2.2 + worldPos.x * 1.4 + worldPos.z * 1.4) * 0.035;
        float weight = clamp(gl_MultiTexCoord0.y, 0.0, 1.0);
        position.x += wave * (id == 18 || id == 161 ? 0.6 : weight);
    }
#endif

    vec4 mvPos = gl_ModelViewMatrix * position;
    fogFragCoord = length(mvPos.xyz);
    gl_Position = gl_ProjectionMatrix * mvPos;
}
