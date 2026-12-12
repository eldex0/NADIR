shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D grit : filter_linear_mipmap,repeat_enable;
uniform bool is_view = false;
varying vec3 pos;
varying vec3 norm;
void vertex(){
	pos=VERTEX;
	norm=NORMAL;
	POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
	if(is_view){
		vec4 v=MODELVIEW_MATRIX*vec4(VERTEX,1.);
		v.xyz*=0.29;
		POSITION=PROJECTION_MATRIX*v;
	}
}
void fragment(){
	vec3 w=abs(norm);
	vec2 uv= w.y>max(w.x,w.z)?pos.xz:(w.x>w.z?pos.zy:pos.xy);
	uv*=is_view?2.1:0.14;
	float a=texture(grit,uv).r;
	float b=texture(grit,uv*12.).g;
	float dirty=0.86+a*0.22+0.12*(b-.5);
	vec3 col=pow(COLOR.rgb,vec3(2.2));
	ALBEDO=col*dirty;
	ROUGHNESS=.54+(.5-a)*.22;
	METALLIC=col.g<.12?.36:.14;
	if(COLOR.a<.5){
		EMISSION=col*3.4;
	}
	if(is_view){EMISSION+=col*.16;}
}

