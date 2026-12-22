#version 120

#define PALETTE_COLORS 0.0

uniform sampler2D iChannel0;

uniform sampler2D paletteImage;
uniform float paletteY;
uniform float paletteFade;

#include "shaders/logic.glsl"

float colorsAreCloseEnough(vec4 a,vec4 b)
{
	return le(abs(a.r - b.r) + abs(a.g - b.g) + abs(a.b - b.b) + abs(a.a - b.a),0.0001);
}

vec4 applyPalette(sampler2D paletteImage, float paletteY, vec4 base)
{
	vec4 outputColor = base;

	#if PALETTE_COLORS > 0.0
	float replacementX = -1.0;

	for (int paletteIndex = 0; paletteIndex < int(PALETTE_COLORS); paletteIndex++)
	{
		float paletteX = (float(paletteIndex) + 0.5)/float(PALETTE_COLORS);

		vec4 basePaletteColor = texture2D(paletteImage, vec2(paletteX, 0.0));

		replacementX = mix(replacementX, paletteX, colorsAreCloseEnough(basePaletteColor, base));
	}

	vec4 replacementPaletteColor = texture2D(paletteImage, vec2(replacementX, paletteY));
	float foundReplacement = ge(replacementX,0.0);

	outputColor = mix(outputColor, replacementPaletteColor, foundReplacement);
	#endif

	return outputColor;
}

void main()
{
	vec4 c = texture2D(iChannel0, gl_TexCoord[0].xy);

	gl_FragColor = mix(c,applyPalette(paletteImage,paletteY,c),paletteFade)*gl_Color;
}