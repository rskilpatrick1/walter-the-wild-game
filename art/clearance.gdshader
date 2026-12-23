shader_type spatial;
render_mode unshaded, depth_prepass_alpha, cull_disabled;
// Branches and flags pass between the player and the camera. Fade the
// complete assembly as a unit, based on the distance along the trail.
varying vec3 paint;
varying float weight;
void vertex(){
	vec3 diff=CAMERA_POSITION_WORLD-MODEL_MATRIX[3].xyz;
	float along=dot(diff,normalize(MODEL_MATRIX[2].xyz));
	float d=length(diff);
	float up=(MODEL_NORMAL_MATRIX*NORMAL).y;
	vec3 light=normalize(vec3(-.46,.81,.38));
	float sun=smoothstep(-.58,.9,dot(MODEL_NORMAL_MATRIX*NORMAL,light));
	vec3 base=COLOR.rgb*(vec3(.69,.64,.733)+vec3(.419,.353,.183)*sun+.118*up);
	paint=mix(base,vec3(.681,.818,.73),smoothstep(7.,58.,d));
	weight=smoothstep(5.42,7.75,along);
}
void fragment(){
	ALBEDO=paint;
	ALPHA=weight;
}
