shader_type spatial;
render_mode unshaded,depth_draw_never;
uniform vec2 extent;
void fragment(){
	vec2 d=max(vec2(0.),abs(UV-.5)*extent-.5*extent+1.);
	ALBEDO=vec3(.009,.014,.032);
	ALPHA=.62*pow(max(1.-length(d),0.),3.);
}
