shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D brush: repeat_enable, filter_linear_mipmap;
uniform float seconds;
varying vec2 here;
varying float range_to_eye;
void vertex(){
	here=VERTEX.xz;
	range_to_eye=length((MODEL_MATRIX*vec4(VERTEX,1.)).xyz-CAMERA_POSITION_WORLD);
}
float n(vec2 p){return texture(brush,p).r;}
void fragment(){
	vec2 p=here;
	float t=seconds*.17;
	float gust=n(p*.094+vec2(t*.13,0.));
	float ripples=n(vec2(.067*p.x-t*.34,1.73*p.y+.43*gust));
	float chop=n(p*vec2(.11,2.54)+vec2(.13*t,.36*t+.353*ripples));
	float crest=.54*ripples+.46*chop;
	float sky=smoothstep(.21,.77,.57*gust+.43*crest);
	vec3 lake=mix(vec3(.14,.51,.58),vec3(.32,.726,.788),sky);
	float reflection=n(vec2(p.x*.065+.039*chop,p.y*.047+.088*crest));
	lake=mix(lake,vec3(.153,.453,.418),smoothstep(.54,.73,reflection)*.61);
	lake=mix(lake,vec3(.783,.95,.936),.48*smoothstep(.647,.774,crest));
	lake+=vec3(.22,.19,.115)*smoothstep(.69,.77,ripples)*smoothstep(.42,.71,reflection);
	ALBEDO=mix(lake,vec3(.78,.894,.799),.66*smoothstep(21.,94.,range_to_eye));
}
