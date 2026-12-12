shader_type spatial;
render_mode diffuse_burley,specular_schlick_ggx;
uniform sampler2D grit : filter_linear_mipmap,repeat_enable;
uniform bool is_view = false;
instance uniform vec4 gait=vec4(0.0);
vec2 pivot(vec2 p,float a){
	float c=cos(a),s=sin(a);
	return mat2(vec2(c,s),vec2(-s,c))*p;
}
varying vec3 pos;
varying vec3 norm;
void vertex(){
	float part=UV2.x;
	if(part>0.5){
		float phase=gait.x;
		float amp=gait.y;
		float breath=gait.z;
		float lean=gait.w;
		if(part<4.5){
			float side=(abs(part-1.)<.1||abs(part-3.)<.1)?1.:-1.;
			float swing=sin(phase)*side;
			float thigh=(.46*swing+.105)*amp;
			float knee=-(.13+.7*max(0.,-side*cos(phase)))*amp;
			if(part<2.5){
				VERTEX.yz=pivot(VERTEX.yz-vec2(.42,0.),knee)+vec2(.42,0.);
				NORMAL.yz=pivot(NORMAL.yz,knee);
			}
			VERTEX.yz=pivot(VERTEX.yz-vec2(.86,0.),thigh)+vec2(.86,0.);
			NORMAL.yz=pivot(NORMAL.yz,thigh);
		}else{
			float tilt=-.11*amp+lean;
			VERTEX.yz=pivot(VERTEX.yz-vec2(.91,0.),tilt)+vec2(.91,0.);
			NORMAL.yz=pivot(NORMAL.yz,tilt);
			float twist=.083*cos(phase)*amp;
			if(part>6.5){twist+=breath*.056;}
			VERTEX.xz=pivot(VERTEX.xz,twist);
			NORMAL.xz=pivot(NORMAL.xz,twist);
			VERTEX.y+=.012*breath+amp*(.028*cos(phase*2.)-.022);
			if(part>5.5 && part<6.5){VERTEX.y+=.008*breath+.012*amp*sin(phase*2.);}
		}
	}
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
