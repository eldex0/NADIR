extends Node3D
const Arena=preload("res://arena.gd")
const Models=preload("res://models.gd")
const Hud=preload("res://hud.gd")
const Sound=preload("res://sound.gd")
const U=Vector3.UP
const waves=[[0,0,0,0,0],[0,1,0,0,1,0,0],[2,0,1,0,2,1,0,1],[1,2,0,1,2,0,1,2,1,0],[3,0,1,0,2,1,2]]
var arena=Arena.new()
var hud=Hud.new()
var sound=Sound.new()
var cam=Camera3D.new()
var player=CharacterBody3D.new()
var gun=MeshInstance3D.new()
var mascot=MeshInstance3D.new()
var guns=[]
var bots=[]
var enemies=[]
var balls=[]
var fx=[]
var effects={}
var phase="menu"
var previous="menu"
var lang_from="menu"
var opt={"lang":"fr","sens":1.0,"quality":3,"limit":144,"fov":75,"volume":65,"music":35,"fps":true,"full":true,"best":0,"level":1}
var bench=OS.get_cmdline_user_args().has("--bench")
var auto_test=OS.get_cmdline_user_args().has("--test")
var testing=false
var frame=0
var time=0.
var elapsed=0.
var wave=0
var left=0
var next_spawn=0.
var killed=0
var score=0
var combo=0
var chain=0.
var life=100.
var capacity=100.
var power=1.
var boost=1.65
var yaw=0.
var pitch=0.
var roll=0.
var ang=Vector2.ZERO
var step_t=0.
var jumps=0
var jump=false
var dash=false
var dash_t=0.
var dash_cd=0.
var dash_dir=Vector3.ZERO
var ads=0.
var recoil=0.
var kick=0.
var flash=0.
var mode=0
var ammo=[32,7]
var clip=[32,7]
var cooldown=0.
var reload_t=0.
var swap_t=0.
var hit_t=0.
var kill_t=0.
var hurt_t=0.
var hurt_dir=0.
var safe=0.
var notice=""
var notice_t=0.
var end_t=0.
var shots=0
var hits=0
var new_record=false
var run_seed=0
var fire_request=false
var test_aim=false
var test_shots=0
var test_start=0
var test_frames=[]
var test_index=0
var test_timer=0.
var test_last=0
var closing=false
var last_pos=Vector3.ZERO
func shutdown():
	if closing:return
	closing=true
	set_process(false)
	set_physics_process(false)
	sound.silence()
	await get_tree().create_timer(.14).timeout
	get_tree().quit()
func _ready():
	get_tree().auto_accept_quit=false
	testing=bench or auto_test
	Input.use_accumulated_input=false
	var cfg=ConfigFile.new()
	var path=OS.get_executable_path().get_base_dir().path_join("language.txt")
	if not testing:
		opt.lang=OS.get_locale_language()
		if FileAccess.file_exists(path):opt.lang=FileAccess.get_file_as_string(path).strip_edges()
	if not testing and cfg.load("user://profil.cfg")==OK:
		for k in opt:opt[k]=cfg.get_value("profil",k,opt[k])
	var noise=FastNoiseLite.new()
	noise.frequency=.026
	noise.fractal_octaves=5
	var img=noise.get_seamless_image(512,512)
	img.generate_mipmaps()
	var tex=ImageTexture.create_from_image(img)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://metal.gdshader")
	mat.set_shader_parameter("grit",tex)
	add_child(arena)
	arena.setup(mat,tex)
	add_child(player)
	var shape=CollisionShape3D.new()
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=.37
	shape.shape.height=1.78
	shape.position.y=.89
	player.add_child(shape)
	player.collision_layer=2
	add_child(cam)
	cam.near=.023
	cam.far=290
	cam.add_child(gun)
	gun.cast_shadow=0
	gun.extra_cull_margin=2.
	var weapon_mat=mat.duplicate()
	weapon_mat.set_shader_parameter("is_view",true)
	for k in 2:guns.append(Models.blaster(k,weapon_mat))
	for k in 4:bots.append(Models.drone(k,mat))
	add_child(mascot)
	mascot.mesh=bots[0]
	add_child(sound)
	hud.g=self
	add_child(hud)
	apply_settings()
	menu()
	print("NADIR GPU ",RenderingServer.get_video_adapter_name()," / ",get_viewport().size)
func apply_settings():
	var q=int(opt.quality)
	get_viewport().scaling_3d_scale=[.67,.84,1.,1.][q]
	get_viewport().msaa_3d=Viewport.MSAA_2X if q==3 else Viewport.MSAA_DISABLED
	get_viewport().screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA if q in [1,2] else Viewport.SCREEN_SPACE_AA_DISABLED
	arena.world.environment.glow_enabled=q>0
	arena.sun.shadow_enabled=q>0
	arena.sun.directional_shadow_max_distance=42. if q<2 else 65.
	Engine.max_fps=0 if testing else int(opt.limit)
	if not testing:
		var intended=DisplayServer.WINDOW_MODE_FULLSCREEN if opt.full else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode()!=intended:
			DisplayServer.window_set_mode(intended)
			if not opt.full:
				DisplayServer.window_set_size(Vector2i(1440,810))
				DisplayServer.window_set_position((DisplayServer.screen_get_size()-Vector2i(1440,810))/2)
	sound.level(opt.volume,opt.music,testing)
func save():
	if testing:return
	var cfg=ConfigFile.new()
	for k in opt:cfg.set_value("profil",k,opt[k])
	cfg.save("user://profil.cfg")
func set_phase(s):
	phase=s
	hud.hover=-1
	hud.buttons.clear()
	if not testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if s=="play" else Input.MOUSE_MODE_VISIBLE
	fire_request=false
	jump=false
	dash=false
	sound.action(s=="play")
func clear_objects():
	for list in [enemies,balls,fx]:
		for item in list:item.obj.queue_free()
		list.clear()
func menu():
	clear_objects()
	set_phase("menu")
	mascot.visible=true
	gun.visible=false
	cam.fov=57
	cam.position=Vector3(-1,2.4,14.4)
	cam.rotation=Vector3(.124,-.026,0)
func start():
	clear_objects()
	score=0
	killed=0
	elapsed=0.
	hits=0
	shots=0
	new_record=false
	wave=0
	life=100.
	capacity=100.
	power=1.
	boost=1.65
	yaw=0.
	pitch=.038
	roll=0.
	step_t=0.
	jumps=0
	mode=0
	gun.mesh=guns[0]
	gun.visible=true
	mascot.visible=false
	player.position=Vector3(0,.02,14)
	last_pos=player.position
	player.velocity=Vector3.ZERO
	ang=Vector2.ZERO
	ads=0.
	run_seed=0
	for k in ["hurt_t","hit_t","kill_t","flash","recoil","kick","swap_t","dash_t","cooldown","safe"]:set(k,0.)
	begin_wave()
	view(0.)
func begin_wave():
	wave+=1
	left=waves[wave-1].size()
	next_spawn=.15
	ammo=clip.duplicate()
	life=minf(capacity,life+35)
	reload_t=0.
	dash_cd=0.
	chain=0.
	combo=0
	notice="wave" if wave<5 else "boss"
	notice_t=1.85
	end_t=-1.
	set_phase("play")
	sound.play("wave")
func finish(win):
	new_record=score>opt.best
	opt.best=maxi(score,opt.best)
	save()
	set_phase("win" if win else "dead")
	sound.play("win" if win else "dead")
func act(id):
	sound.play("click")
	if id.begins_with("locale_"):
		hud.select_language(id.trim_prefix("locale_"))
		save()
		set_phase(lang_from)
		return
	match id:
		"languages":
			lang_from=phase
			set_phase("languages")
		"return_language":set_phase(lang_from)
		"play":start()
		"menu":menu()
		"resume":set_phase("play")
		"quit":shutdown()
		"opts":
			previous=phase
			set_phase("opts")
		"back":
			save()
			set_phase(previous)
		"level":
			opt.level=(int(opt.level)+1)%3
			save()
		"p0","p1","p2":
			if id=="p0":power+=.25
			if id=="p1":
				capacity+=30.
				life=capacity
			if id=="p2":boost*=.75
			begin_wave()
		_:
			var change=1 if id.ends_with("+") else -1
			var key=id.left(-1)
			match key:
				"quality":opt.quality=posmod(int(opt.quality)+change,4)
				"limit":
					var caps=[60,90,120,144,165,240,0]
					opt.limit=caps[posmod(caps.find(int(opt.limit))+change,caps.size())]
				"fps","full":opt[key]=not opt[key]
				"sens":opt.sens=clampf(snappedf(opt.sens+change*.1,.1),.2,3.)
				"volume","music":opt[key]=clampi(int(opt[key])+change*5,0,100)
				"fov":opt.fov=clampi(int(opt.fov)+change*5,60,95)
			apply_settings()
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and phase=="play" and not testing:set_phase("pause")
func _input(e):
	if testing or closing:return
	if e is InputEventMouseMotion and phase=="play":
		var delta=e.screen_relative*.0021*opt.sens*(1.-ads*.42)
		yaw-=delta.x
		pitch=clampf(pitch-delta.y,-1.47,1.47)
		ang=(ang+delta*.14).limit_length(.036)
	if e is InputEventMouseButton and e.pressed:
		if phase=="play":
			if e.button_index==MOUSE_BUTTON_LEFT:fire_request=true
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:swap()
		elif e.button_index==MOUSE_BUTTON_LEFT:
			var id=hud.at(e.position)
			if id!="":act(id)
	if e is InputEventKey and e.pressed and not e.echo:
		var key=e.physical_keycode
		if key==KEY_F11:act("full+");save()
		if key==KEY_F3:act("fps+");save()
		match phase:
			"languages":
				if key==KEY_ESCAPE:act("return_language")
			"menu":
				if key==KEY_L:act("languages")
				if key==KEY_ENTER:start()
			"play":
				match key:
					KEY_ESCAPE:set_phase("pause")
					KEY_SPACE:jump=true
					KEY_SHIFT:dash=true
					KEY_R:reload_now()
					KEY_E:swap()
					KEY_1,KEY_2:
						if mode!=key-KEY_1:swap()
			"pause":
				if key in [KEY_ESCAPE,KEY_ENTER]:set_phase("play")
			"opts":
				if key==KEY_L:act("languages")
				if key==KEY_ESCAPE:act("back")
			"win","dead":
				if key==KEY_ENTER:start()
				if key==KEY_ESCAPE:menu()
			"upgrade":
				if key in [KEY_1,KEY_2,KEY_3]:act("p"+str(key-KEY_1))
func swap():
	if swap_t>0:return
	mode=1-mode
	gun.mesh=guns[mode]
	reload_t=0.
	swap_t=.29
	cooldown=maxf(cooldown,.23)
	sound.play("swap")
func reload_now():
	if reload_t<=0 and ammo[mode]<clip[mode] and swap_t<=0:
		reload_t=[1.31,1.66][mode]
		sound.play("reload")
func _physics_process(dt):
	if phase!="play":return
	elapsed+=dt
	for key in ["dash_t","dash_cd","safe","swap_t","hurt_t","hit_t","kill_t","notice_t","chain","flash"]:
		set(key,maxf(0.,get(key)-dt))
	cooldown=maxf(-dt,cooldown-dt)
	if reload_t>0:
		reload_t=maxf(0.,reload_t-dt)
		if reload_t==0:ammo[mode]=clip[mode];sound.play("swap")
	if safe<=0:life=minf(capacity,life+5.*dt)
	last_pos=player.position
	movement(dt)
	cam.position=player.position+U*1.59
	cam.rotation=Vector3(pitch+kick,yaw,roll)
	if (fire_request or (not testing and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))) and cooldown<=0 and reload_t<=0 and swap_t<=0:
		if ammo[mode]>0:shoot()
		else:reload_now()
	fire_request=false
	if ammo[mode]==0 and cooldown<=0:reload_now()
	next_spawn-=dt
	if left>0 and next_spawn<=0 and enemies.size()<6:
		spawn(waves[wave-1][waves[wave-1].size()-left])
		left-=1
		next_spawn=1.08-wave*.094
	update_bots(dt)
	update_balls(dt)
	if life<=0:
		finish(false)
		return
	if left==0 and enemies.is_empty():
		if end_t<0.:
			end_t=1.25
			for b in balls:b.obj.queue_free()
			balls.clear()
			score+=wave*250
			notice="secure"
			notice_t=1.2
			sound.play("wave")
		end_t-=dt
		if end_t<=0.:
			if wave==5:finish(true)
			else:set_phase("upgrade")
func movement(dt):
	var dir=Vector3.ZERO
	if not testing:
		dir=Vector3(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),0,int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized().rotated(U,yaw)
	elif bench:dir=Vector3(sin(elapsed*1.7),0,0)
	if player.is_on_floor():jumps=0
	if jump and jumps<2:
		player.velocity.y=8.6
		jumps+=1
		sound.play("jump")
	jump=false
	if dash and dash_cd<=0.:
		dash_cd=boost
		dash_t=.158
		dash_dir=dir if dir.length()>.1 else Vector3.FORWARD.rotated(U,yaw)
		sound.play("dash")
	dash=false
	var vel=player.velocity
	var h=Vector3(vel.x,0,vel.z).move_toward(dir*(8.1-3.85*ads),dt*(62. if player.is_on_floor() else 31.))
	vel=h+U*(vel.y-23.*dt)
	if dash_t>0:vel=dash_dir*25.+U*maxf(0.,vel.y)
	player.velocity=vel
	player.move_and_slide()
	step_t+=h.length()*dt*1.76
	roll=lerpf(roll,-dir.rotated(U,-yaw).x*.026,dt*9.)
func view(dt):
	var aiming=(Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) if not testing else test_aim) and reload_t<=0 and swap_t<=0 and dash_t<=0
	ads=move_toward(ads,1. if aiming else 0.,dt*6.8)
	kick*=exp(-dt*13.)
	recoil*=exp(-dt*16.)
	ang*=exp(-dt*11.)
	cam.fov=lerpf(opt.fov,52.,ads)+dash_t*53+recoil*1.9
	var interp=Engine.get_physics_interpolation_fraction()
	cam.position=last_pos.lerp(player.position,interp)+U*(1.59+.012*sin(step_t*2.)*(1.-ads))
	cam.rotation=Vector3(pitch+kick,yaw,roll)
	var reload_f=sin(PI*reload_t/[1.31,1.66][mode])
	var drop=reload_f+sin(PI*swap_t/.29)*.9+dash_t*2.7
	var bob=Vector3(sin(step_t)*.014-ang.x,.012*cos(2*step_t)+sin(time*2.5)*.003+ang.y,0)
	gun.position=(Vector3(.235,-.259,-.47)+bob).lerp(Vector3(0,-.191,-.451),ads)+Vector3(-reload_f*.055,-drop*.144,recoil*.067)
	gun.rotation=Vector3(recoil*.1+reload_f*.43-drop*.31,.104*(1.-ads)+reload_f*.48,-reload_f*.89-.044*(1.-ads))
func _process(dt):
	time+=dt
	frame+=1
	if mascot.visible:
		mascot.position=Vector3(.74,3.12+.114*sin(time*1.68),10.53)
		mascot.rotation=Vector3(.092,-.54+.15*sin(time*.8),-.21+.057*cos(time))
	if phase=="play":
		view(dt)
		update_fx(dt)
	hud.queue_redraw()
	if testing:check_run(dt)
func ray(a,b):
	var query=PhysicsRayQueryParameters3D.create(a,b,1)
	var result=get_world_3d().direct_space_state.intersect_ray(query)
	return b if result.is_empty() else result.position
func spawn(kind):
	var obj=MeshInstance3D.new()
	obj.mesh=bots[kind]
	add_child(obj)
	var points=[Vector3(1,3,-2),Vector3(-10,3,-5),Vector3(11,3,-10),Vector3(-3,4,-18),Vector3(17,4,8),Vector3(-16,3,6),Vector3(8,3,17),Vector3(-9,3,16)]
	var p=points[run_seed%8]
	run_seed+=1
	if kind==3:p=Vector3(0,6,0)
	if p.distance_to(player.position)<10:p=-p; p.y=4
	obj.position=p
	var scale_f=[1.,.81,1.12,2.38][kind]
	obj.scale=Vector3.ONE*scale_f
	var hp=[65.,44.,135.,1180.][kind]*[.82,1.,1.24][opt.level]
	var lamp=orb(Color("ff511e"))
	obj.add_child(lamp)
	lamp.position.z=.67
	lamp.visible=false
	enemies.append({"obj":obj,"kind":kind,"hp":hp,"max":hp,"seed":run_seed*2.35,"radius":scale_f*.76,"cd":1.45+randf(),"hurt":0.,"lamp":lamp,"target":Vector3.ZERO,"locked":false,"sight":true,"check":0.})
func update_bots(dt):
	for e in enemies:
		var obj=e.obj
		var p=obj.position
		var k=e.kind
		var t=elapsed+e.seed
		e.hurt=maxf(0.,e.hurt-dt)
		var dest=cam.position-p
		var dir=Vector3(dest.x,0,dest.z).normalized()
		var gap=[9.,4.,13.,12.][k]
		var v=dir*clampf((dest.length()-gap)*.5,-2.8,[3.55,6.1,2.8,2.4][k])+dir.cross(U)*sin(t*1.41)*[2.26,3.8,1.65,1.6][k]
		var alt=[2.5,1.82,4.14,5.6][k]+sin(t*2.1)*.52
		if not e.sight:alt+=2.9
		for other in enemies:
			if other==e:continue
			var sep=p-other.obj.position
			if sep.length()<e.radius+other.radius+1.:v+=sep.normalized()*3.
		for block in arena.blocks:
			var d=(p-block[0]).abs()-block[1]*.5
			if maxf(d.x,d.z)<e.radius+.52:alt=maxf(alt,block[1].y+e.radius+.36)
			if maxf(d.x,d.z)<e.radius and p.y<block[1].y+e.radius:
				if d.x>d.z:v.x=signf(p.x-block[0].x)*2.
				else:v.z=signf(p.z-block[0].z)*2.
		v.y=clampf((alt-p.y)*4.,-4.,5.2)
		p+=v*dt*(.3 if e.cd<.48 else 1.)
		p.x=clampf(p.x,-20.,20.)
		p.z=clampf(p.z,-20.,20.)
		obj.position=p
		if dest.length()>.08:
			obj.look_at(cam.position,U,true)
			obj.rotate_object_local(Vector3.BACK,sin(t*1.8)*.16+e.hurt*2.)
		e.check-=dt
		if e.check<=0:
			e.sight=ray(p,cam.position).distance_to(cam.position)<.05
			e.check=.16
		e.cd-=dt
		if e.cd<.53 and not e.locked:
			if not e.sight:e.cd=.6;continue
			e.locked=true
			e.target=cam.position+player.velocity*.14-U*.3
			sound.play("warn",-.5)
		e.lamp.visible=e.locked
		if e.locked:e.lamp.scale=Vector3.ONE*(.36-e.cd*.45)
		if e.cd<=0:
			var aim=(e.target-p).normalized()
			for i in range(-2,3) if k==3 else (range(-1,2) if k==2 else [0]):
				projectile(p,aim.rotated(U,i*.146),k)
			e.cd=([2.46,1.97,2.83,1.48][k]+randf()*.51)*[1.22,1.,.83][opt.level]
			e.locked=false
			sound.play("enemy")
func projectile(p,dir,k):
	var obj=orb(Color("ff3d08"))
	if not effects.has("energy"):
		var energy=ShaderMaterial.new()
		energy.shader=preload("res://energy.gdshader")
		effects["energy"]=energy
	obj.material_override=effects["energy"]
	add_child(obj)
	obj.position=p
	obj.scale=Vector3.ONE*(.35 if k<2 else .43)
	var v=dir*[11.5,10.,15.,13.][k]*[.82,1.,1.19][opt.level]
	balls.append({"obj":obj,"v":v,"damage":[12.,9.,15.,14.][k],"ttl":5.})
func update_balls(dt):
	for i in range(balls.size()-1,-1,-1):
		var b=balls[i]
		var o=b.obj
		var from=o.position
		var next=from+b.v*dt
		var p=ray(from,next)
		o.position=p
		b.ttl-=dt
		var dif=p-player.position
		dif.y-=clampf(dif.y,.33,1.58)
		var contact=dif.length()<.53
		if contact and dash_t<=0 and hurt_t<.23:
			life=maxf(0,life-b.damage*[.64,1.,1.32][opt.level])
			hurt_dir=atan2(-b.v.x,b.v.z)+yaw
			hurt_t=.39
			safe=4.8
			chain=0.
			sound.play("hurt")
		if contact or b.ttl<=0 or p.distance_squared_to(next)>.00001:
			o.queue_free()
			balls.remove_at(i)
		elif Engine.get_physics_frames()%4==0:line(p,p-b.v*.036,.046,Color("ff682e"),.094)
func shoot():
	ammo[mode]-=1
	cooldown+=[.095,.59][mode]
	flash=.064
	kick+=[.008,.043][mode]*(1.-ads*.53)
	recoil=[.62,1.21][mode]*(1.-ads*.57)
	sound.play("pulse" if mode==0 else "burst")
	var a=cam.position
	var muzzle=gun.global_transform*Vector3(0,.026,-.695)
	var tint=Color("69ecff") if mode==0 else Color("ffaf46")
	spark(muzzle,tint,.128,.062,Vector3.ZERO)
	for j in (1 if mode==0 else 10):
		shots+=1
		var dir=-cam.basis.z
		if mode==1 and j>0:
			var offset=Vector2.from_angle(j*2.4)*sqrt(j/9.)*(.142-.06*ads)
			dir=(dir+cam.basis.x*offset.x+cam.basis.y*offset.y).normalized()
		var target=ray(a,a+dir*90.)
		var dist=a.distance_to(target)
		var victim=null
		for e in enemies:
			var delta=e.obj.position-a
			var h=delta.dot(dir)
			var r=e.radius*e.radius-(delta.length_squared()-h*h)
			if r>0 and h>0 and h-sqrt(r)<dist:
				dist=maxf(.1,h-sqrt(r))
				victim=e
		var end=a+dir*dist
		if dist>1.3:line(muzzle,end,.013 if mode==0 else .009,tint,.062)
		if victim!=null:
			hits+=1
			hit_t=.115
			victim.hp-=[23.,15.][mode]*power
			victim.hurt=.08
			if victim.hp<=0:
				combo=mini(5,combo+1) if chain>0 else 1
				chain=3.0
				score+=[100,125,225,1200][victim.kind]*combo
				kill_t=.31
				killed+=1
				for l in (36 if victim.kind==3 else 14):
					var v=Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1))
					spark(victim.obj.position,Color("ff6122") if l%2 else tint,randf_range(.065,.24),randf_range(.24,.56),v*7.)
				sound.play("kill")
				victim.obj.queue_free()
				enemies.erase(victim)
			elif j==0:sound.play("hit")
		if dist<80:
			for k in (4 if mode==0 else 1):
				spark(end,tint,.062,.16,Vector3(randf_range(-2.,2.),randf()*3.,randf_range(-2.,2.)))
func effect_mesh(col,round_shape):
	var key=col.to_html()+str(round_shape)
	if not effects.has(key):
		var m
		if round_shape:
			m=SphereMesh.new()
			m.radial_segments=10
			m.rings=5
			m.height=1.
			m.radius=.5
		else:m=BoxMesh.new()
		var material=StandardMaterial3D.new()
		material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color=col*2.4
		m.material=material
		effects[key]=m
	return effects[key]
func orb(col):
	var obj=MeshInstance3D.new()
	obj.cast_shadow=0
	obj.mesh=effect_mesh(col,true)
	return obj
func spark(p,col,r,ttl,vel):
	var obj=orb(col)
	add_child(obj)
	obj.position=p
	obj.scale=Vector3.ONE*r
	fx.append({"obj":obj,"v":vel,"ttl":ttl,"time":ttl,"scale":obj.scale})
func line(a,b,r,col,ttl):
	if a.distance_squared_to(b)<.00001:return
	var obj=MeshInstance3D.new()
	obj.mesh=effect_mesh(col,false)
	obj.cast_shadow=0
	add_child(obj)
	obj.position=(a+b)*.5
	obj.look_at(b,Vector3.RIGHT if absf((a-b).normalized().y)>.98 else U)
	obj.scale=Vector3(r,r,a.distance_to(b))
	fx.append({"obj":obj,"v":Vector3.ZERO,"ttl":ttl,"time":ttl,"scale":obj.scale})
func update_fx(dt):
	for i in range(fx.size()-1,-1,-1):
		var item=fx[i]
		item.ttl-=dt
		if item.ttl<=0:
			item.obj.queue_free()
			fx.remove_at(i)
		else:
			item.obj.position+=item.v*dt
			var s=item.ttl/item.time
			item.obj.scale=item.scale*Vector3(s,s,1. if item.scale.z>1. else s)
func grab(title):
	await RenderingServer.frame_post_draw
	var pic=get_viewport().get_texture().get_image()
	pic.save_png("user://"+title+".png")
	print(title," ",pic.get_size()," ",OS.get_user_data_dir())
func check_run(dt):
	if frame==32 and bench:grab("menu")
	if frame==48:
		start()
		if bench:
			wave=4
			left=waves[3].size()
			notice="wave"
	if bench and phase=="play":
		life=100.
		if elapsed>3.1 and test_index==0:
			test_index=1
			grab("game")
		if elapsed>4. and elapsed<4.86:test_aim=true
		else:test_aim=false
		if elapsed>4.52 and test_index==1:
			test_index=2
			grab("aim")
		if elapsed>4.9:fire_request=true
		if elapsed>5. and test_last>0:
			if test_start==0:test_start=test_last
			test_frames.append((Time.get_ticks_usec()-test_last)*.001)
		test_last=Time.get_ticks_usec()
		if elapsed>16.:
			test_frames.sort()
			print("1080p window ",DisplayServer.window_get_size()," scale ",get_viewport().scaling_3d_scale," avg fps ",test_frames.size()*1000000./(test_last-test_start)," seconds ",(test_last-test_start)*.000001," bots ",enemies.size()," shots ",shots)
			print("RESULT ",get_viewport().size," frames ",test_frames.size()," median ms ",test_frames[test_frames.size()/2]," p95 ",test_frames[int(test_frames.size()*.95)]," draw calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," shots ",shots)
			shutdown()
	if auto_test and frame>48:simulate(dt)
func report(ok,label):
	if not ok:
		push_error("FAIL "+label)
		get_tree().quit(1)
	else:print("OK ",label)
func simulate(dt):
	test_timer+=dt
	if test_timer>180.:
		report(false,"TIMEOUT "+phase+" wave "+str(wave))
		return
	if test_index==0:
		report(phase=="play" and wave==1 and ammo[0]==32,"start")
		set_phase("pause")
		act("opts")
		act("sens+")
		report(opt.sens>1.0,"settings")
		act("back")
		report(phase=="pause","pause")
		act("resume")
		jump=true
		test_index=1
	elif test_index==1 and elapsed>.24:
		report(player.position.y>1.,"jump")
		jump=true
		test_index=2
	elif test_index==2 and elapsed>.44:
		report(jumps==2,"double jump")
		dash=true
		swap()
		test_index=3
	elif test_index==3 and elapsed>.8:
		report(player.position.z<10.5 and dash_cd>0,"dash")
		report(mode==1,"switch")
		fire_request=true
		test_index=4
	elif test_index==4 and elapsed>.95:
		report(ammo[1]==6,"shot")
		reload_now()
		test_index=5
	elif test_index==5 and elapsed>2.8:
		report(ammo[1]==7 and reload_t==0,"reload")
		life=1
		test_index=6
	elif test_index==6 and phase=="dead":
		report(life<=0,"defeat")
		act("play")
		report(wave==1 and life==100 and score==0,"restart")
		test_index=7
	elif test_index==7:
		if phase=="play":
			var best=100.
			var focus=null
			for e in enemies:
				var p=e.obj.position
				var distance=p.distance_to(cam.position)
				if e.sight and distance<best:
					focus=e
					best=distance
			if focus!=null:
				var dir=(focus.obj.position-cam.position).normalized()
				pitch=asin(dir.y)-kick
				yaw=atan2(-dir.x,-dir.z)
				fire_request=true
		elif phase=="upgrade":
			print("CLEAR ",wave," after ",elapsed," sec, score ",score," life ",life)
			act("p"+str([0,1,2,0][wave-1]))
		elif phase=="win":
			report(killed==37 and capacity==130 and power==1.5 and boost<1.65,"victory 37 enemies + all upgrades")
			print("COMPLETE ",elapsed," sec, score ",score," life ",life," shots ",shots)
			act("menu")
			report(phase=="menu" and enemies.is_empty() and balls.is_empty(),"return to menu")
			get_tree().quit()
		elif phase=="dead":
			report(false,"player died wave "+str(wave))





