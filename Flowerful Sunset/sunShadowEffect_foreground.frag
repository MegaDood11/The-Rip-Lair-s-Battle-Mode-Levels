#version 120
uniform sampler2D iChannel0;

uniform sampler2D bgoBuffer;

uniform vec2 resolution;

uniform vec4 shadowColor;
uniform vec4 highlightColor;

uniform float strength;

const float pixelSize = 2.0;

void main()
{
	vec4 c = texture2D(iChannel0, gl_TexCoord[0].xy);

	vec4 above = texture2D(iChannel0, gl_TexCoord[0].xy + vec2(0.0,-pixelSize/resolution.y));
	float isHighlight = c.a*(1.0 - above.a);

	float bgoAlpha = texture2D(bgoBuffer, gl_TexCoord[0].xy).a;

	gl_FragColor = mix(c*shadowColor,highlightColor*c.a,isHighlight*min(1.0,strength*2.0)*(1.0 - bgoAlpha));
	gl_FragColor *= gl_Color;
}