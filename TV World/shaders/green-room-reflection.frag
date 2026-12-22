#version 120

uniform sampler2D iChannel0;
uniform vec2 size;
uniform vec2 worldPosition;
uniform vec2 groupOrigin;
uniform vec2 groupSize;
uniform vec2 cameraPosition;

const float PI = 3.14159265358979323846;

vec3 rgb(float r,float g,float b)
{
    return vec3(r,g,b)/255.0;
}

float rotatedRectangle(vec2 point,vec2 center,vec2 dimensions,float angle)
{
    float c = cos(angle);
    float s = sin(angle);
    vec2 offset = point - center;
    vec2 localPoint = vec2(
        c*offset.x + s*offset.y,
       -s*offset.x + c*offset.y
    );
    vec2 halfSize = dimensions*0.5;

    float insideX = 1.0 - step(halfSize.x,abs(localPoint.x));
    float insideY = 1.0 - step(halfSize.y,abs(localPoint.y));
    return insideX*insideY;
}

void blendLayer(inout vec3 color,vec3 layerColor,float alpha)
{
    color = mix(color,layerColor,clamp(alpha,0.0,1.0));
}

void main()
{
    vec2 uv = gl_TexCoord[0].xy;
    vec2 scenePosition = worldPosition + uv*size;
    vec2 point = scenePosition - groupOrigin;

    float baseX = (cameraPosition.x - groupOrigin.x)*0.5;
    float angle = PI*0.25;

    vec3 peachBase = rgb(244.0,182.0,136.0);
    vec3 gradA = rgb(219.0,252.0,199.0);
    vec3 gradB = rgb(161.0,219.0,134.0);
    vec3 blendA = rgb(235.0,206.0,158.0);
    vec3 blendB = rgb(187.0,235.0,164.0);

    vec3 outputColor = peachBase;

    float broadA = rotatedRectangle(point,vec2(baseX + 60.0,280.0),vec2(600.0,200.0),angle);
    float broadB = rotatedRectangle(point,vec2(baseX + 660.0,320.0),vec2(480.0,200.0),angle);
    blendLayer(outputColor,gradA,max(broadA,broadB));

    float darkBand = rotatedRectangle(point,vec2(baseX + 164.0,290.0),vec2(600.0,56.0),angle);
    blendLayer(outputColor,gradB,darkBand);

    float lineA = rotatedRectangle(point,vec2(baseX + 55.0,280.0),vec2(408.0,8.0),angle);
    float lineB = rotatedRectangle(point,vec2(baseX + 337.0,280.0),vec2(408.0,8.0),angle);
    float lineC = rotatedRectangle(point,vec2(baseX + 654.0,320.0),vec2(460.0,8.0),angle);
    blendLayer(outputColor,blendA,max(max(lineA,lineB),lineC)*0.5);

    float lineD = rotatedRectangle(point,vec2(baseX + 171.0,280.0),vec2(400.0,4.0),angle);
    float lineE = rotatedRectangle(point,vec2(baseX + 251.0,280.0),vec2(400.0,4.0),angle);
    blendLayer(outputColor,blendB,max(lineD,lineE)*0.5);

    gl_FragColor = vec4(outputColor,1.0)*texture2D(iChannel0,uv)*gl_Color;
}
