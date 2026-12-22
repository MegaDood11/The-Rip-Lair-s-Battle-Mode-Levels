#version 120
uniform sampler2D iChannel0;

uniform sampler2D foregroundBuffer;
uniform sampler2D blocksBuffer;
uniform sampler2D bgoBuffer;

uniform vec4 shadowColor;

uniform vec2 resolution;

uniform float strength;

const float pixelSize = 2.0;

#define SHADOW_CHECK_ITERATIONS 16

float getShadowStrength()
{
	vec2 checkPosition = gl_TexCoord[0].xy;
	float strength = 0.0;

	for (int iteration = 0; iteration < SHADOW_CHECK_ITERATIONS; iteration++)
	{
		checkPosition.x += pixelSize/resolution.x;
		checkPosition.y -= pixelSize/resolution.y;

		float foregroundAlpha = texture2D(foregroundBuffer, checkPosition).a;
		float bgoAlpha = texture2D(bgoBuffer, checkPosition).a;

		strength = max(strength, foregroundAlpha*(1.0 - bgoAlpha));
	}

	return strength;
}

void main()
{
	vec4 c = texture2D(iChannel0, gl_TexCoord[0].xy);

	float foregroundAlpha = texture2D(foregroundBuffer, gl_TexCoord[0].xy).a;
	float blocksAlpha = texture2D(blocksBuffer, gl_TexCoord[0].xy).a;

	vec4 tint = mix(vec4(1.0),shadowColor,blocksAlpha*(1.0 - foregroundAlpha)*getShadowStrength());
	tint = mix(tint,mix(vec4(1.0),shadowColor,0.5),(1.0 - min(1.0,strength*2.0))*blocksAlpha);

	gl_FragColor = c*tint*gl_Color;
}