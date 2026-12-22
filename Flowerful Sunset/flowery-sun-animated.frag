#version 120
uniform sampler2D iChannel0;

uniform sampler2D mainTexture;

uniform float frameCount;
uniform float frame;

uniform vec4 lightColor;
uniform vec4 darkColor;

void main()
{
	vec2 xy = gl_TexCoord[0].xy;

	xy.y = (xy.y + frame)/frameCount;

	vec4 c = texture2D(mainTexture, xy);
	
	gl_FragColor = mix(darkColor,lightColor,c.r)*c.a*gl_Color;
}