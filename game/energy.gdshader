shader_type spatial;
render_mode unshaded;
void fragment(){
	float intensity=pow(max(0.,dot(NORMAL,VIEW)),5.);
	ALBEDO=mix(vec3(1.,.017,.003),vec3(3.,1.4,.42),intensity);
}
