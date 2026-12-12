shader_type canvas_item;
uniform int screen;
uniform float damage;
void fragment(){
	vec2 v=UV-.5;
	float r=dot(v,v);
	vec4 color=vec4(.014,.028,.063,r*.55);
	if(screen==1){
		color.a=.03+.92*(1.-smoothstep(.06,.68,UV.x))+.23*smoothstep(.72,1.,UV.y);
		color.a=min(.976,color.a);
	}else if(screen==2){
		color.a=.78+r*.32;
	}else{
		color.rgb=mix(color.rgb,vec3(.86,.06,.0),damage*1.4);
		color.a+=r*damage*2.;
	}
	COLOR=color;
}
