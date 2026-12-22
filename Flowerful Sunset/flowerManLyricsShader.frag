#version 120
uniform sampler2D iChannel0;

uniform float thresholdX;

uniform vec4 insideColorLeft;
uniform vec4 outlineColorLeft;

uniform vec4 insideColorRight;
uniform vec4 outlineColorRight;

uniform float additive;

#include "shaders/logic.glsl"

void main()
{
	vec4 base = texture2D(iChannel0, gl_TexCoord[0].xy);

	float isRight = gt(gl_FragCoord.x, thresholdX);

	vec4 insideColor = mix(insideColorLeft,insideColorRight,isRight);
	vec4 outlineColor = mix(outlineColorLeft,outlineColorRight,isRight);

	vec4 c = mix(outlineColor,insideColor,base.r)*base.a;
	
	gl_FragColor = c*gl_Color;
	gl_FragColor.a *= (1.0 - additive);
}