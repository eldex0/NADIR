extends Node3D
const Forge=preload("res://forge.gd")
const ivory=Color("dfded5")
const pale=Color("98a9b5")
const slate=Color("48596a")
const dark=Color("222c39")
const black=Color("101925")
const red=Color("f24318")
const gold=Color("ffac2b")
const glow=Color("53efff40")
const lamp=Color("ff743340")
const up=Vector3.UP
const right=Vector3.RIGHT
const front=Vector3.BACK
var f=Forge.new()
var mat
var sun
var world
var body=StaticBody3D.new()
var blocks=[]
var wind=[]
var rng=RandomNumberGenerator.new()
func solid(p,s):
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	shape.shape.size=s
	shape.position=p
	body.add_child(shape)
func label(txt,p,angle,scale_px,col,font=preload("res://fonts/tomorrow_Tomorrow-BlackItalic.ttf")):
	var l=Label3D.new()
	l.font=font
	l.text=txt
	l.font_size=128
	l.outline_size=0
	l.modulate=col
	l.pixel_size=scale_px/100.
	l.position=p
	l.rotation.y=angle
	l.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(l)
	return l
func setup(m,noise):
	mat=m
	rng.seed=7437
	add_child(body)
	world=WorldEnvironment.new()
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	var sky=ShaderMaterial.new()
	sky.shader=preload("res://sky.gdshader")
	sky.set_shader_parameter("grit",noise)
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("b8d7ff")
	env.ambient_light_energy=0.62
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled=true
	env.fog_density=.0029
	env.fog_light_color=Color("efc9b8")
	env.fog_light_energy=1.1
	env.fog_sky_affect=.03
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure=1.18
	env.tonemap_white=4.
	env.adjustment_enabled=true
	env.adjustment_contrast=1.09
	env.adjustment_saturation=1.1
	env.glow_enabled=true
	env.glow_intensity=.37
	env.glow_hdr_threshold=1.05
	world.environment=env
	add_child(world)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-39,144,0)
	sun.light_color=Color("ffdebd")
	sun.light_energy=2.28
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=65
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_normal_bias=1.3
	add_child(sun)
	horizon()
	f.make(self,mat).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f=Forge.new()
	floor_tiles()
	for i in 4:
		var b=Basis(up,i*PI*.5)
		f.frame(b*Vector3(0,0,-22),b)
		solid(b*Vector3(0,4,-22.3),(b*Vector3(45,10,.6)).abs())
		wall(i,b)
	f.frame()
	for a in [-1,1]:
		for z in [-1,1]:
			bunker(Vector3(7*a,0,9*z),Vector3(4.5,2.7,3.8),true)
			bunker(Vector3(4.15*a,0,9*z),Vector3(1.6,1.14,3.4),false)
			bunker(Vector3(16*a,0,13*z),Vector3(3.2,1.55,3.2),false)
			bunker(Vector3(11.9*a,0,3.25*z),Vector3(2.6,1.22,2.5),false)
		bunker(Vector3(15*a,0,0),Vector3(4.2,4.35,5),true)
		bunker(Vector3(4.6*a,0,0),Vector3(2,1.26,3.2),false)
		bunker(Vector3(0,0,17*a),Vector3(5,1.2,1.8),false)
	f.make(self,mat)
	f=null

func horizon():
	for i in 78:
		var a=TAU*i/78.
		var dist=rng.randf_range(68,160)
		var p=Vector3(cos(a)*dist,-43,sin(a)*dist)
		var h=rng.randf_range(38,63)
		f.tube(p,p+Vector3(4,h,-3),rng.randf_range(18,36),Color("758298"),7,1.)
		f.tube(p+Vector3(2,h*.85,-1.5),p+Vector3(4,h,-3),5,ivory,7,.6)
	for i in 40:
		var a=TAU*i/40.
		var d=rng.randf_range(45,88)
		var p=Vector3(cos(a)*d,0,sin(a)*d)
		var h=rng.randf_range(6,27)
		if p.z<0 and p.x>0 and p.x<d*.65:h*=.39
		var sz=rng.randf_range(2,6)
		f.frame(p,Basis(up,-a))
		f.box(Vector3(0,h-31,0),Vector3(sz,60,sz),slate,.32)
		f.box(Vector3(0,h-4,0),Vector3(sz+.35,6,sz+.35),ivory if i%4 else red,.24)
		for j in 4:
			f.box(Vector3(0,h-8-j*1.6,0),Vector3(sz+.16,.32,sz+.16),black)
		f.box(Vector3(0,h-.6,0),Vector3(sz*.7,1.4,sz*.7),black)
		f.tube(Vector3.ZERO,up*(h+6.),.1,pale)
		f.tube(up*(h+6.),up*(h+6.6),.17,lamp)
	f.frame()
	for i in [-1,1]:
		for j in 4:
			var p=Vector3(i*(35+j*6),13+j*2,36-j*25)
			f.tube(p-35*up,p,.96,ivory,10,.47)
			var g=Forge.new()
			g.tube(-front,front,.74,red)
			for k in 3:
				g.frame(Vector3.ZERO,Basis(front,TAU*k/3))
				g.tube(up*.4,Vector3(.8,9,0),.57,ivory,6,.16)
				g.tube(Vector3(.8,9,0),Vector3(.9,10,0),.16,red,6,.09)
			var fan=g.make(self,mat)
			fan.position=p
			fan.rotation.y=-i*.9
			fan.cast_shadow=0
			wind.append(fan)
		for t in [1,2]:
			f.box(Vector3(0,2*t-4,i*(32+t*5)),Vector3(180,1.5,3),slate)
			f.box(Vector3(0,2*t-3,i*(32+t*5)),Vector3(180,.35,3.2),ivory)
func _process(dt):
	for fan in wind:fan.rotate_object_local(front,dt*.26)
func floor_tiles():
	solid(Vector3(0,-.55,0),Vector3(46,1.1,46))
	f.box(Vector3(0,-.22,0),Vector3(45,.4,45),black)
	for i in range(-5,6):
		for j in range(-5,6):
			var p=Vector3(i*4,-.085,j*4)
			var light=abs(i)<=1 or abs(j)<=1
			var col=Color("909ba2") if light else Color("697988")
			f.box(p,Vector3(3.983,.17,3.983),col.darkened(rng.randf_range(.0,.105)),.026)
			for a in [-1,1]:
				for b in [-1,1]:
					f.box(p+Vector3(1.79*a,.085,1.84*b),Vector3(.19,.008,.047),slate)
			if (i+j)%3==0:
				for k in 7:f.box(p+Vector3(1.62-k*.062,.086,1.4),Vector3(.032,.01,.46),dark)
	for a in [-1,1]:
		for x in [2.28,10.36,18.42]:
			f.box(Vector3(x*a,.008,0),Vector3(.083,.012,44),ivory if x<11 else gold)
			for j in range(-10,11):
				f.box(Vector3((x+.21)*a,.008,j*2),Vector3(.26,.012,.06),ivory)
		for z in [-1,1]:
			f.box(Vector3(a*12,.009,z*6.37),Vector3(19,.012,.10),gold)
			for j in 7:
				f.box(Vector3(a*(3.25+j*.36),.01,z*11.35),Vector3(.18,.013,.66),ivory,0,Basis(up,a*z*-.45))
		for j in range(-21,22,4):
			f.box(Vector3(a*20.8,.009,j),Vector3(.26,.012,3.97),dark)
			f.box(Vector3(a*20.8,.019,j),Vector3(.094,.012,2.24),glow)
	f.tube(up*.016,up*.036,3.28,dark,48)
	f.tube(up*.036,up*.045,3.08,red,48)
	f.tube(up*.045,up*.055,2.9,slate,48)
	for k in 32:
		var b=Basis(up,k*TAU/32.)
		f.box(b*Vector3(0,.061,2.67),Vector3(.085,.01,.24 if k%4==0 else .09),ivory,0,b)
	for a in [-1,1]:
		f.box(Vector3(a*.58,.07,0),Vector3(.55,.01,2.),ivory,0,Basis(up,.48))
	f.box(Vector3(0,.07,0),Vector3(.51,.01,2.),ivory,0,Basis(up,-.44))
func wall(i,b):
	f.box(Vector3(0,.52,-.22),Vector3(44,1.04,.63),slate,.06)
	f.box(Vector3(0,1.02,-.22),Vector3(44,.16,.68),ivory,.03)
	for a in [-1,1]:
		for k in range(5,22,2):
			f.box(Vector3(a*k,.61,.094),Vector3(1.94,.55,.06),pale,.018)
			f.box(Vector3(a*k,.18,.1),Vector3(1.7,.035,.04),glow)
		for k in [6,12,18,21]:
			f.box(Vector3(k*a,1.32,-.1),Vector3(.15,.91,.16),dark)
		for y in [1.32,1.71]:f.tube(Vector3(a*4,y,-.1),Vector3(a*22,y,-.1),.036,dark,6)
		var x=a*(12.5 if i%2 else 16.8)
		var h=(10.7 if a==1 else 14.6) if i%2==0 else 8.3
		f.box(Vector3(x,h*.5-3,-3),Vector3(5.3,h+6,5.2),slate,.26)
		f.box(Vector3(x,h-3,-2.9),Vector3(5.45,5.9,5.49),ivory,.28)
		f.box(Vector3(x,h-1.6,-2.86),Vector3(5.51,1.44,5.65),red,.14)
		f.box(Vector3(x+a*1.27,h-5,-.05),Vector3(.92,9.6,.6),dark,.11)
		for j in 8:f.box(Vector3(x-a*.54,h-2.85-j*.27,-.11),Vector3(1.76,.126,.14),black)
		for j in 3:
			var pole=Vector3(x-1+j*.73,h,-3)
			f.tube(pole,pole+up*(3+j),.065,black)
			f.tube(pole+up*(3+j),pole+up*(3.36+j),.09,lamp)
		for cable in 3:
			var last=Vector3(x,h-.6,-2)
			for j in range(1,17):
				var t=j/16.
				var q=Vector3(lerpf(x,24.*a,t),lerpf(h-.6,9.,t)-(3.+cable*.53)*sin(t*PI),-2+12*t)
				f.tube(last,q,.046,black,5)
				last=q
	var h=5.3 if i%2==0 else 3.8
	f.box(Vector3(0,h*.5-1,-3.3),Vector3(10,h+2,6.6),dark,.18)
	f.box(Vector3(0,h-.76,-3.25),Vector3(10.3,1.64,6.71),ivory,.14)
	f.box(Vector3(-3.41,h*.5,-.18),Vector3(2.82,h+.48,.72),red,.15)
	f.box(Vector3(.8,(h-1.64)*.5,.034),Vector3(5.,h-1.64,.18),black,.04)
	for j in 10:f.box(Vector3(.8,(h-1.8)*.1*(j+.5),.136),Vector3(4.74,(h-1.8)*.09,.04),slate)
	f.box(Vector3(.8,h-1.77,.195),Vector3(4.76,.078,.08),glow)
	for j in 4:f.box(Vector3(4.15,.84+j*.52,.06),Vector3(1.2,.23,.1),red,0,Basis(front,.3))
	label("0"+str(7+i) if i<3 else "10",b*Vector3(-3.4,h-.98,-21.76),i*PI*.5,1.21,ivory)
	label(["N A D I R","O U E S T","A R C H E","E S T"][i],b*Vector3(.9,h-.78,-21.85),i*PI*.5,.57,dark)
func bunker(p,s,big):
	var h=s.y
	var center=p+up*h*.5
	solid(center,s)
	blocks.append([p,s])
	var shade=MeshInstance3D.new()
	shade.mesh=PlaneMesh.new()
	shade.mesh.size=Vector2(s.x+2,s.z+2)
	var sm=ShaderMaterial.new()
	sm.shader=preload("res://contact.gdshader")
	sm.set_shader_parameter("extent",shade.mesh.size)
	shade.material_override=sm
	shade.position=p+up*.032
	shade.cast_shadow=0
	add_child(shade)
	f.box(center,s-Vector3(.08,.02,.08),dark,.14)
	f.box(center+up*.04,s*Vector3(1,.74,1),ivory if big else slate,.12)
	f.box(p+up*(h-.096),Vector3(s.x,.18,s.z),pale,.05)
	for a in [-1,1]:
		var z=(s.z*.5+.005)*a
		if big:
			f.box(p+Vector3(s.x*.23,h*.51,z),Vector3(s.x*.31,h*.735,.05),red)
			for j in 3:
				f.box(p+Vector3(-s.x*.30,h*.69-j*.11,z),Vector3(.76,.064,.046),dark)
			f.box(p+Vector3(-s.x*.17,h*.33,z),Vector3(.94,.24,.046),dark)
			f.box(p+Vector3(-s.x*.17,h*.33,z*1.016),Vector3(.77,.053,.04),glow)
		else:
			f.box(p+Vector3(0,h*.69,z),Vector3(s.x-.35,.145,.05),gold)
		for b in [-1,1]:
			f.box(p+Vector3((s.x*.5-.16)*b,h*.5,(s.z*.5-.12)*a),Vector3(.4,h+.015,.38),dark,.062)
			f.box(p+Vector3((s.x*.5-.16)*b,h*.76,(s.z*.5-.12)*a),Vector3(.42,.165,.41),red if big else ivory,.03)
		for j in 3:
			f.box(p+Vector3(a*s.x*.5,h*.4,j*.18-.18),Vector3(.05,h*.31,.1),dark)


