shader_type sky;
void sky(){
	float h=clamp(EYEDIR.y,0.,1.);
	vec3 c=mix(vec3(1.,.943,.755),vec3(.305,.73,.892),smoothstep(.016,.296,h));
	float sun=distance(EYEDIR,normalize(vec3(-.24,.223,-1.)));
	c=mix(c,vec3(1.,.987,.805),.47*exp(-sun*5.)+.55*(1.-smoothstep(.049,.052,sun)));
	float a=atan(EYEDIR.x,EYEDIR.z);
	float ridge=.073+.046*sin(a*8.)+.017*cos(19.*a)+.009*sin(41.*a);
	c=mix(c,vec3(.61,.801,.745),.55*(1.-smoothstep(ridge-.002,ridge,h)));
	COLOR=c;
}
