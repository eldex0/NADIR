shader_type sky;
uniform sampler2D grit : filter_linear_mipmap,repeat_enable;
uniform int sector = 0;
uniform vec4 horizon : source_color;
uniform vec4 zenith : source_color;
void sky(){
	vec3 ray=EYEDIR;
	vec3 sun=normalize(vec3(.29,.37,-1.));
	float d=length(ray-sun);
	float y=clamp(ray.y,0.,1.);
	vec3 color=mix(vec3(1.34,.83,.55),vec3(.21,.5,.75),smoothstep(.0,.32,y));
	color=mix(color,vec3(.022,.10,.26),smoothstep(.22,.78,y));
	vec2 uv=ray.xz/(y+.04)*vec2(.045,.15);
	float mist=texture(grit,uv).x*.6+texture(grit,uv*2.7).x*.26+texture(grit,uv*6.).x*.14;
	color=mix(color,vec3(1.66,1.35,1.17),smoothstep(.51,.73,mist)*smoothstep(.01,.22,y)*.84);
	float disc=.181;
	float edge=abs(d-disc);
	color+=vec3(1.,.51,.2)*(.025/(edge+.015)+.25*exp(-d*3.));
	if(d<disc){
		color=mix(vec3(.032,.068,.12),vec3(.35,.25,.23),smoothstep(.49,.04,y))+vec3(.52,.23,.12)*pow(d/disc,14.);
	}
	color+=vec3(5.,2.8,1.6)*smoothstep(.007,0.,edge);
	color+=vec3(1.,.55,.29)*exp(-length(ray-sun+vec3(.12,.133,-.012))*33.)*4.;
	if(sector!=0){
		float y2=smoothstep(.01,.65,y);
		vec3 sky=mix(horizon.rgb*1.6,zenith.rgb,y2);
		vec3 cloud=mix(horizon.rgb,vec3(1.),sector==9?.8:.18);
		sky=mix(sky,cloud*1.52,smoothstep(.49,.74,mist)*smoothstep(.0,.22,y));
		if(sector==7){
			sky*=.39+mist*mist*1.7;
		}else if(sector==9 || sector==2 || sector==4 || sector==1){
			vec3 star=normalize(vec3(sector==9?0.0:-.4,sector==9?.28:.49,-1.));
			float r=length(ray-star);
			sky+=vec3(1.,.78,.44)*(.065/(r+.02)+4.*(1.-smoothstep(.101,.107,r)));
		}else{
			sky+=horizon.rgb*.08/(edge+.025);
			if(d<disc){sky*=.12+.44*pow(d/disc,8.);}
		}
		color=sky;
	}
	COLOR=color;
}
