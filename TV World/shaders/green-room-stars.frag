#version 120

uniform sampler2D iChannel0;
uniform sampler2D starTexture;
uniform float time;
uniform float speed;
uniform vec2 size;
uniform vec2 worldPosition;
uniform vec2 groupOrigin;
uniform vec2 groupSize;

vec3 rgb(float r,float g,float b)
{
    return vec3(r,g,b)/255.0;
}

float sampleRow(vec2 point,vec2 origin)
{
    vec2 spriteSize = vec2(668.0,26.0);
    vec2 localPoint = point - origin;

    if (localPoint.x < 0.0 || localPoint.y < 0.0
    || localPoint.x >= spriteSize.x || localPoint.y >= spriteSize.y)
        return 0.0;

    return texture2D(starTexture,localPoint/spriteSize).a;
}

void main()
{
    vec2 uv = gl_TexCoord[0].xy;
    vec2 scenePosition = worldPosition + uv*size;
    vec2 point = scenePosition - groupOrigin;
    float height = max(groupSize.y,1.0);
    float verticalAmount = clamp(point.y/height,0.0,1.0);

    vec3 wallDark = rgb(99.0,142.0,152.0);
    vec3 wallLight = rgb(168.0,228.0,131.0);
    vec3 starDark = rgb(102.0,131.0,157.0);
    vec3 starLight = rgb(140.0,180.0,151.0);
    vec3 outputColor = mix(wallDark,wallLight,verticalAmount);

    float movement = time*speed;
    float xAdjustment = -mod(movement,80.0);
    float yAdjustment = mod(movement,88.0);
    float rowIndex = floor((point.y + 40.0 - yAdjustment)/44.0);
    float rowY = -40.0 + yAdjustment + rowIndex*44.0;
    float rowX = xAdjustment + rowIndex*40.0 - 200.0;
    float repeatedX = mod(point.x - rowX,720.0);
    float rowAlpha = sampleRow(vec2(repeatedX,point.y),vec2(0.0,rowY));
    float faintX = mod(point.x - rowX - 40.0,720.0);
    rowAlpha = max(rowAlpha,sampleRow(vec2(faintX,point.y),vec2(0.0,rowY))*0.25);

    vec3 starColor = mix(starDark,starLight,verticalAmount);
    float depthFade = mix(1.0,0.68,verticalAmount);
    outputColor = mix(outputColor,starColor,rowAlpha*depthFade);

    gl_FragColor = vec4(outputColor,1.0)*texture2D(iChannel0,uv)*gl_Color;
}
