shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D brush: repeat_enable, filter_linear_mipmap;
uniform float seconds;
varying vec2 here;
varying float distance_to_camera;

float eddy(vec2 p){
	return texture(brush,p).r;
}
float bank(vec2 p){
	return abs(p.y+.123*sin(p.x*1.36)+.066*sin(p.x*3.62)+.102*sin(p.x*.783))-.962-.053*cos(6.36*p.x);
}
void vertex(){
	here=VERTEX.xz;
	float bend=smoothstep(2.7,7.,abs(here.x));
	float wave=sin(5.4*here.x-5.*seconds+2.*here.y)+.66*sin(11.73*here.y+2.*seconds-here.x);
	float brink=smoothstep(-.02,.089,bank(here))*(1.-smoothstep(.088,.241,bank(here)));
	VERTEX.y=.022+wave*.006+bend*.019+brink*.039;
	distance_to_camera=distance(CAMERA_POSITION_WORLD,(MODEL_MATRIX*vec4(VERTEX,1.)).xyz);
}
void fragment(){
	vec2 p=here;
	float t=seconds;
	float bank_d=-bank(p)+.09*(eddy(p*.49)-.5);
	float cutoff=-.163+.098*(eddy(p*.871)-.493);
	if(bank_d<cutoff) discard;
	vec2 advect=vec2(p.x*.34-t*.421,p.y*.794-.18*cos(p.x*2.-t));
	float swells=eddy(advect*.52);
	float chop=eddy(advect*vec2(.97,1.9)+vec2(.14*t,.14*swells));
	float ripple=eddy(vec2(p.x*.213-.071*t,p.y*2.37+.08*chop+.071*sin(p.x*2.-t)));
	float wave=.34*swells+.28*chop+.38*ripple;
	float depth=smoothstep(.02,.72,bank_d);
	vec3 shoal=vec3(.267,.709,.617);
	vec3 pool=vec3(.026,.326,.394);
	vec3 water=mix(shoal,pool,.78*depth);
	water=mix(water,vec3(.274,.752,.843),smoothstep(.19,.84,wave)*.84);
	float reflection=eddy(vec2(.09*p.x+.068*chop,.19*p.y+.06*swells));
	water+=vec3(.15,.164,.15)*(reflection-.38);
	float canopy=smoothstep(.461,.676,reflection+.176*(chop-.51)+.21*(ripple-.39));
	water=mix(water,vec3(.052,.315,.255),canopy*.579);
	water+=vec3(.112,.142,.128)*smoothstep(.492,.638,wave);
	// Long shards of sky broken by current. Foam clings to both banks.
	float glint=smoothstep(.68,.78,.31*chop+.69*ripple);
	float lip=(1.-smoothstep(.013,.065,abs(bank_d-.089+.096*(swells-.5))))*smoothstep(.245,.71,chop);
	float crease=(1.-smoothstep(.015,.054,abs(wave-.564)))*smoothstep(.516,.834,swells);
	float wake=smoothstep(.57,.77,chop)*smoothstep(2.48,3.94,abs(p.x));
	float white=max(max(lip,wake),max(glint*.84,.56*crease));
	water=mix(water,vec3(.91,1.,.969),white);
	water*=.54+.46*smoothstep(0.,.125,bank_d);
	if(bank_d<0.){
		float wet=smoothstep(0.,.118,-bank_d);
		vec3 soil=mix(vec3(.263,.147,.084),vec3(.765,.505,.293),wet);
		float pebble=eddy(p*1.681);
		soil*=(.69+.56*pebble);
		water=mix(soil,vec3(.305,.442,.157),smoothstep(2.72,3.61,abs(p.x)));
	}
	ALBEDO=mix(water,vec3(.66,.844,.77),.8*smoothstep(7.,58.,distance_to_camera));
}
