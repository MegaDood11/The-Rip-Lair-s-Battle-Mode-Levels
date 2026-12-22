#version 120

uniform vec2 iResolution;
uniform vec2 iOffset;
uniform vec2 iCam;
uniform sampler2D iChannel0;
uniform sampler2D iNoise;
uniform sampler2D iMask;
uniform float iDistortion;

void main() {
	vec2 res = iResolution;

	vec2 p = (gl_FragCoord.xy + iOffset + iCam);
	p.x = mod(p.x, res.x);
	p.y = mod(p.y, res.y);
	p /= res;

	vec2 xy = gl_FragCoord.xy / res;
	vec2 xyB = (gl_FragCoord.xy + iCam - iOffset) / res;
	vec2 offset = texture2D(iNoise, mod(xyB,vec2(1,1))).st;
	vec3 c = texture2D(iChannel0, mod(p+offset*iDistortion,vec2(1,1))).rgb;
	vec3 mask = texture2D(iMask,xy).rgb;
	float a = floor(clamp((mask.r * mask.b - mask.g - 1.0)*65025.0, -1.0, 0.0) + 1.0);

	gl_FragColor = vec4(c*a,a);
}