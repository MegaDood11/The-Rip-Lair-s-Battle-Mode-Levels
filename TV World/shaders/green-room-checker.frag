#version 120

uniform sampler2D iChannel0;
uniform vec2 size;
uniform vec2 worldPosition;
uniform vec2 groupOrigin;
uniform vec2 groupSize;

vec3 rgb(float r,float g,float b)
{
    return vec3(r,g,b)/255.0;
}

void main()
{
    vec2 uv = gl_TexCoord[0].xy;
    vec2 scenePosition = worldPosition + uv*size;
    vec2 point = scenePosition - groupOrigin;

    vec2 checkerCell = floor(point/20.0);
    float lightSquare = 1.0 - mod(checkerCell.x + checkerCell.y,2.0);

    vec3 lightPeach = rgb(255.0,213.0,168.0);
    vec3 tileTint = rgb(134.0,216.0,159.0);

    float checkerAlpha = lightSquare;
    vec3 premultipliedColor = lightPeach*checkerAlpha;
    float outputAlpha = checkerAlpha;

    float tintAlpha = (1.0 - step(20.0,point.y))*0.3;
    premultipliedColor = tileTint*tintAlpha + premultipliedColor*(1.0 - tintAlpha);
    outputAlpha = tintAlpha + outputAlpha*(1.0 - tintAlpha);

    vec3 outputColor = vec3(0.0);
    if (outputAlpha > 0.0)
    {
        outputColor = premultipliedColor/outputAlpha;
    }

    gl_FragColor = vec4(outputColor,outputAlpha)*texture2D(iChannel0,uv)*gl_Color;
}
