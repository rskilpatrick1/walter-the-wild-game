shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
// Source colors from the model builder. All lighting is painted in sRGB
// for the project's Compatibility renderer.
uniform int surface = 0;
uniform mat4 to_body = mat4(1.);
varying vec3 coat;
uniform sampler2D brush: repeat_enable, filter_linear_mipmap;
uniform float rebound;
uniform vec3 toss;
uniform float pulse=0.;
uniform float breeze = 0.;
uniform vec4 gap;
uniform vec4 road[5];
uniform vec3 season = vec3(1.);
varying vec3 world;
varying vec3 local;
varying vec3 up_normal;
varying float tag;
varying vec3 pigment_color;
varying float mist;
varying vec3 haze;
varying float distance_from_eye;
float n(vec2 p){return texture(brush,p).r;}
float brushstroke(vec2 uv){
	return .6*n(uv)+.4*n(uv*2.23+vec2(.43,.75));
}
float segment(vec2 p,vec4 ends){
	vec2 a=p-ends.xy,b=ends.zw-ends.xy;
	return length(a-b*clamp(dot(a,b)/max(.01,dot(b,b)),0.,1.));
}
float softer(float a,float b){
	float h=max(1.2-abs(a-b),0.);
	return min(a,b)-h*h*.20833;
}
void vertex(){
	local=VERTEX;
	if(surface>=10 && surface<20) {
		coat=surface<12 ? local : (to_body*vec4(local,1.)).xyz;
		// Blend the shoulder and haunch shading into the curvature of the rib cage.
		if(surface>=12) {
			vec3 p=coat;
			float rump=min(p.z+.55,0.)*1.05;
			float chest=max(p.z-.48,0.)*.84;
			vec3 outward=normalize(vec3(p.x*1.24,p.y+.048,rump+chest));
			float blend=1.-smoothstep(.27,.395,length(vec3(p.x,.74*p.y,rump+chest)));
			if(surface>13) blend*=.61;
			NORMAL=normalize(mix(NORMAL,normalize(outward*mat3(to_body)),blend*.874));
		}
	}
	if(surface==21){
		float w=COLOR.a;
		float nape=1.-smoothstep(-.2,.19,local.y);
		float delay=sin(local.x*22.+11.*local.z);
		vec2 flare=normalize(local.xz+vec2(.0001))*w*nape*(.069*toss.z+.84*toss.y+.64*delay*rebound);
		VERTEX.xz+=flare;
		VERTEX.y+=w*(.31*nape+.15)*delay*rebound;
		float flutter=.012*sin(13.*breeze+8.*local.x+6.*local.z);
		VERTEX+=w*vec3(toss.x+flutter,toss.y+flutter*(1.+toss.z),-.062*toss.z-.21*toss.y);
		NORMAL=normalize(NORMAL+vec3(.08*toss.x,.9*toss.y,-.023*toss.z)*w);
	}
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	tag=COLOR.a;
	if(surface==4 && tag<.7) {
		float wind=sin(world.x*.8+world.z*.7+breeze*1.3)+.4*sin(world.x*1.5-world.z*1.2+breeze*2.2);
		VERTEX.x+=wind * min(.042, max(0.,VERTEX.y)*.067);
	}
	up_normal=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	float d=distance(world,CAMERA_POSITION_WORLD);
	distance_from_eye=d;
	mist=.37*smoothstep(6.,37.,d)+.63*smoothstep(22.,67.,d);
	if(surface==20) mist=.13*smoothstep(15.,53.,d)+.87*smoothstep(40.,143.,d);
	haze=mix(vec3(.49,.754,.779),vec3(1.,.941,.735),.66*smoothstep(10.,59.,d)+.3*smoothstep(1.,9.,world.y));
}
vec3 landscape(vec2 p){
	float big=n(p*.067);
	float mid=n(p*.238);
	float detail=n(p*1.15);
	float grain=n(p*3.9);
	float d=segment(p,road[0]);
	d=softer(d,segment(p,road[1]));
	d=softer(d,segment(p,road[2]));
	d=softer(d,segment(p,road[3]));
	d=softer(d,segment(p,road[4]));
	float width=d+(big-.5)*1.1+(mid-.5)*.54+(detail-.5)*.245;
	float topsoil=big*.37+mid*.33+detail*.2+grain*.1;
	vec3 grass=mix(vec3(.112,.31,.216),vec3(.56,.744,.246),smoothstep(.29,.67,topsoil))*season;
	grass*=1.-.19*smoothstep(4.,7.,width);
	float bank=smoothstep(2.6,3.45,width);
	vec3 dirt=mix(vec3(.826,.585,.359),vec3(.981,.773,.482),smoothstep(.27,.72,topsoil));
	dirt*=1.-.175*bank;
	dirt+=.045*smoothstep(.75,.83,grain)-.04*smoothstep(.706,.79,detail);
	dirt=mix(dirt,vec3(.67,.435,.244),.105*smoothstep(.6,.76,mid));
	vec3 c=mix(dirt,grass,smoothstep(3.18,3.43,width));
	return c*(1.-.20*(1.-smoothstep(.015,.16,abs(width-3.36))));
}
void fragment(){
	vec3 pigment=pow(max(COLOR.rgb,vec3(.00001)),vec3(.946));
	if(surface==1){
		float along=dot(world.xz,gap.xy);
		if(along>gap.z && along<gap.w) discard;
		pigment=landscape(world.xz);
	} else if(surface==4){
		// Striations run vertically down bark. Leaves and stone carry shorter marks.
		vec2 p=world.xz+world.y*vec2(.628,-.91);
		float body=brushstroke(p*.17);
		float grain=.53*n(p*1.31)+.47*n((world.zy+world.x*vec2(.4,.74))*1.49);
		if(tag>.84){
			float bark=brushstroke(vec2(world.x+world.z*.85,world.y*.11)+.16*body);
			pigment*=.81+.299*bark+.08*grain;
			pigment=mix(pigment,vec3(.24,.42,.17),.61*(1.-smoothstep(.1,.95,world.y+body-.5)));
		}else{
			pigment*=.85+.252*body+.053*grain;
			pigment+=vec3(.045,.034,.008)*smoothstep(.57,.72,grain);
		}
		pigment*=.71+.29*smoothstep(-.07,.55,world.y);
	} else if(surface==5){
		vec2 grain_uv=local.xy+vec2(local.z*.1,0.);
		pigment*=.88+.24*brushstroke(grain_uv*vec2(.71,2.61));
	}
	if(surface==7){
		vec2 uv=vec2(local.x+local.y*.52,local.z*.45+local.y*.89);
		float wisps=.56*n(uv*vec2(8.,2.52))+.44*n(uv*vec2(15.,4.7));
		pigment*=.882+.249*wisps;
	}
	if(surface==8 || surface==9){
		vec2 uv=surface==8 ? vec2(local.x+.73*local.z,local.y) : vec2(local.y-.32*local.z+.573*local.x,local.z-.41*local.x);
		float undercoat=n(uv*vec2(4.41,2.22));
		uv.x+=.031*undercoat;
		float hair=.54*n(uv*vec2(47.4,8.3))+.46*n(uv*vec2(71.2,9.8));
		pigment*=.59+.391*undercoat+.438*hair;
	}
	if(surface>=10 && surface<20){
		// The coat continues across the moving joints in torso coordinates.
		vec3 p=coat;
		vec2 uv=vec2(p.y-.27*p.z+.77*abs(p.x),p.z+.35*p.x);
		float lay=n(uv*3.41);
		uv.x+=.029*lay;
		float hair=.55*n(uv*vec2(46.,8.3))+.45*n(uv*vec2(77.,14.));
		float pattern=.47*n(uv*vec2(12.31,4.1))+.53*hair;
		vec3 fur;
		if(surface%2==0){
			float height=p.y+.171*(pattern-.5)+.05*cos(p.z*15.+p.y*7.);
			float saddle=smoothstep(-.22,.237,height);
			float collar=smoothstep(.139,.272,height+.123*cos(21.*p.z-12.*p.y))*smoothstep(-.1,.42,p.z);
			fur=mix(vec3(.756,.532,.32),vec3(.449,.416,.367),saddle);
			fur=mix(fur,vec3(.159,.122,.113),.494*collar+.247*saddle);
			float bib=max(smoothstep(.492,.756,p.z-.541*height),smoothstep(.209,.394,-height-.44*abs(p.x)));
			fur=mix(fur,vec3(.932,.817,.67),bib);
			fur*=.545+.671*pattern+.239*lay;
		} else {
			fur=mix(vec3(.112,.107,.144),vec3(.243,.239,.307),smoothstep(-.4,.36,p.y));
			fur*=.819+.362*hair;
		}
		float weight=1.;
		if(surface==12 || surface==13) weight=smoothstep(-.428,-.17,p.y);
		if(surface==14 || surface==15) {
			weight=1.-smoothstep(.624,.934,p.z);
			if(surface==14) fur=mix(fur,vec3(.857,.749,.621),.63*smoothstep(.12,.309,local.z-.417*local.y));
		}
		if(surface>=16){
			weight=smoothstep(-1.21,-.868,p.z);
			vec2 strands=vec2(local.x+.71*local.y,local.z);
			float guard=.6*n(strands*vec2(39.,4.9))+.4*n(strands*vec2(62.,8.15));
			pigment*=.569+.901*guard;
			if(surface==16) pigment=mix(pigment,vec3(.124,.101,.114),.79*smoothstep(.89,1.18,-local.z+.26*(guard-.5)));
		}
		pigment=mix(pigment,fur,weight);
	}
	pigment_color=pigment;
	ALBEDO=vec3(1.);
}
void light(){
	float lambert=dot(NORMAL,LIGHT);
	float sun=smoothstep(-.53,.94,lambert);
	float sky=clamp(up_normal.y*.5+.5,0.,1.);
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float lit=sun*ATTENUATION;
	vec3 shade=mix(vec3(.53,.427,.514),vec3(.76,.824,.90),sky);
	vec3 shine=vec3(.48,.376,.202);
	float rim=edge*(.16+.84*sky);
	vec3 c;
	if(surface==1 || surface==4 || surface==5){
		vec2 q=world.xz+world.y*vec2(.42,-.58);
		float mottling=.68*n(q*.046)+.32*n(q*.185);
		float pool=smoothstep(.369,.599,mottling);
		float bounce=.08+.25*pool+.67*ATTENUATION;
		float lightness=(.18+.82*sun)*bounce;
		shade=mix(vec3(.455,.48,.63),vec3(.645,.705,.805),sky);
		c=pigment_color*(shade+vec3(.549,.435,.3)*lightness);
		c+=vec3(.042,.039,.021)*smoothstep(.53,.67,mottling)*bounce;
		if(surface==4){
			c+=rim*vec3(.188,.179,.065)*(.4+.6*bounce);
			c+=vec3(.02,.054,.079)*(1.-pool);
		}
	} else {
		// A soft key keeps faces readable on either side of a bend.
		float portrait=clamp(dot(NORMAL,normalize(vec3(-.42,.68,.66))),0.,1.);
		float key=surface==3 ? .18*lit+.368*sun+.574*portrait : .58*lit+.54*portrait;
		c=pigment_color*(shade+shine*key);
		c+=rim*vec3(.274,.225,.142);
		c+=.049*vec3(1.,.473,.119)*(1.-sky);
		if(surface==2) c=pigment_color*(.814+.252*portrait)+.097*edge;
		if(surface==3 || surface==21) c=mix(c,vec3(1.,.874,.398),pulse*(.32+.53*edge));
	}
	DIFFUSE_LIGHT+=pow(max(mix(c,haze,mist),vec3(0.)),vec3(1.86));
}
