#version 120

uniform sampler2D iChannel0;
uniform float uTime;
uniform float uSpeed;

vec3 hsv2rgb(vec3 c)
{
    vec4 K = vec4(1.0,2.0/3.0,1.0/3.0,3.0);
    vec3 p = abs(fract(c.xxx + K.xyz)*6.0 - K.www);

    return c.z*mix(K.xxx,clamp(p - K.xxx,0.0,1.0),c.y);
}

void main()
{
    vec4 sourceColor = texture2D(iChannel0,gl_TexCoord[0].xy);

    if(sourceColor.a <= 0.0)
    {
        discard;
    }

    float horizontalPosition = gl_TexCoord[0].x;
    vec3 rainbowColor = hsv2rgb(vec3((uTime*uSpeed) + horizontalPosition,1.0,1.0));

    // Apply the rainbow to the actual sign pixels, while preserving the source
    // sprite's per-pixel intensity and anti-aliased edges.
    vec3 finalColor = rainbowColor * sourceColor.rgb;

    gl_FragColor = vec4(finalColor,sourceColor.a) * gl_Color;
}
