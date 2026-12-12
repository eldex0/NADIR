extends Node3D
const Arena=preload("res://arena.gd")
const Models=preload("res://models.gd")
const Hud=preload("res://hud.gd")
const Sound=preload("res://sound.gd")
const U=Vector3.UP
const waves=[[0,0,0,0,0],[0,1,0,0,1,0,0],[2,0,1,4,2,1,0,1],[1,2,4,1,2,0,1,2,1,0],[3,4,1,0,2,1,2],[1,4,2,1,4,2,1,4,0,2],[2,4,2,1,4,2,0,4,1,2,4],[4,2,4,1,4,2,4,0,2,4],[2,4,4,1,4,2,4,2,4,1,4],[3,4,2,4,4,2,4,1,4,4]]
const chapters=10
const version="1.5.0"
const repo="eldex0/NADIR"
var story=[
	{"zones":[{"at":Vector3(1,0,-2),"units":[0,1]},{"at":Vector3(-10,0,-5),"units":[0,0,1]}]},
	{"zones":[{"at":Vector3(-13,0,7),"units":[0,2,1]},{"at":Vector3(14,0,-9),"units":[1,2,0,2]},{"at":Vector3(0,0,-18),"units":[0,1,4,2]}]},
	{"zones":[{"at":Vector3(14,0,7),"units":[2,1,4,2]},{"at":Vector3(-15,0,-13),"units":[1,4,2,0,4]},{"at":Vector3(0,0,-11),"units":[0,2,4,2,1]}]},
	{"zones":[{"at":Vector3(-14,0,9),"units":[4,2,1,0]},{"at":Vector3(10,0,-10),"units":[2,4,1,4,2]},{"at":Vector3(0,0,0),"units":[3,4,2,1,4]}]},
	{"zones":[{"at":Vector3(-13,0,0),"units":[2,0,4,1,2]},{"at":Vector3(13,0,-11),"units":[4,1,2,4]},{"at":Vector3(0,0,-19),"units":[2,4,1,4,0,2]}]},
	{"zones":[{"at":Vector3(13,0,0),"units":[2,2,4,1,4]},{"at":Vector3(-15,0,-13),"units":[4,0,2,4,1,2]},{"at":Vector3(1,0,-8),"units":[4,2,4,1,4,1]}]},
	{"zones":[{"at":Vector3(-10,0,11),"units":[4,4,2,1,2,4]},{"at":Vector3(11,0,0),"units":[2,4,0,4,2,1]},{"at":Vector3(-10,0,-16),"units":[4,4,1,2,4,2]}]},
	{"zones":[{"at":Vector3(13,0,6),"units":[4,1,4,2,4,0,2]},{"at":Vector3(-16,0,-9),"units":[2,4,4,1,4,2,4]},{"at":Vector3(4,0,-18),"units":[4,2,4,2,4,1,4]}]},
	{"zones":[{"at":Vector3(13,0,5),"units":[4,4,2,1,2,4,4]},{"at":Vector3(-12,0,-7),"units":[4,1,4,2,4,2,4]},{"at":Vector3(0,0,0),"units":[4,4,4,2,4,1,4]}]},
	{"zones":[{"at":Vector3(-16,0,0),"units":[4,2,4,1,4,2,4]},{"at":Vector3(12,0,-15),"units":[4,4,1,4,2,4,4]},{"at":Vector3(0,0,0),"units":[3,4,4,2,4,2,4]}]}
]
var wpn=[
	{"name":"VECTOR","shape":0,"dmg":23.,"cd":.095,"clip":32,"pel":1,"reload":1.31,"col":Color("69ecff"),"price":0,"kick":.008,"recoil":.62,"wd":.013,"shot":"pulse"},
	{"name":"NOVA","shape":1,"dmg":15.,"cd":.59,"clip":7,"pel":10,"reload":1.66,"col":Color("ffaf46"),"price":0,"kick":.043,"recoil":1.21,"wd":.009,"shot":"burst"},
	{"name":"RAIL","shape":0,"dmg":115.,"cd":.95,"clip":5,"pel":1,"reload":2.1,"col":Color("ff552e"),"price":500,"kick":.061,"recoil":1.6,"wd":.02,"shot":"burst"},
	{"name":"TORRENT","shape":1,"dmg":9.,"cd":.052,"clip":48,"pel":1,"reload":1.15,"col":Color("7dffa8"),"price":350,"kick":.005,"recoil":.38,"wd":.01,"shot":"pulse"},
	{"name":"LANCE","shape":0,"dmg":34.,"cd":.28,"clip":18,"pel":1,"reload":1.7,"col":Color("6ff5ff"),"price":150,"kick":.02,"recoil":.8,"wd":.014,"shot":"pulse"},
	{"name":"HALO","shape":1,"dmg":12.,"cd":.42,"clip":10,"pel":5,"reload":1.9,"col":Color("ffd166"),"price":220,"kick":.03,"recoil":1.,"wd":.012,"shot":"burst"},
	{"name":"WRAITH","shape":0,"dmg":55.,"cd":.52,"clip":8,"pel":1,"reload":2.,"col":Color("b28dff"),"price":300,"kick":.034,"recoil":1.3,"wd":.017,"shot":"burst"},
	{"name":"VIPER","shape":0,"dmg":7.,"cd":.07,"clip":36,"pel":1,"reload":1.3,"col":Color("9dff6f"),"price":260,"kick":.006,"recoil":.45,"wd":.009,"shot":"pulse"},
	{"name":"HAMMER","shape":1,"dmg":20.,"cd":.62,"clip":6,"pel":8,"reload":2.2,"col":Color("ff8a3d"),"price":420,"kick":.05,"recoil":1.45,"wd":.015,"shot":"burst"},
	{"name":"SABLE","shape":0,"dmg":90.,"cd":1.1,"clip":4,"pel":1,"reload":2.3,"col":Color("c9d4e2"),"price":460,"kick":.06,"recoil":1.7,"wd":.019,"shot":"burst"},
	{"name":"COMET","shape":0,"dmg":28.,"cd":.21,"clip":14,"pel":1,"reload":1.5,"col":Color("8ef0ff"),"price":340,"kick":.018,"recoil":.72,"wd":.013,"shot":"pulse"},
	{"name":"RIFT","shape":1,"dmg":16.,"cd":.33,"clip":12,"pel":3,"reload":1.8,"col":Color("ff6fd8"),"price":520,"kick":.028,"recoil":1.05,"wd":.014,"shot":"burst"},
	{"name":"TALON","shape":0,"dmg":44.,"cd":.4,"clip":10,"pel":1,"reload":1.6,"col":Color("ffe066"),"price":400,"kick":.03,"recoil":.95,"wd":.016,"shot":"pulse"},
	{"name":"ECHO","shape":1,"dmg":11.,"cd":.12,"clip":30,"pel":1,"reload":1.25,"col":Color("9ff5ff"),"price":200,"kick":.009,"recoil":.5,"wd":.01,"shot":"pulse"},
	{"name":"BOLT","shape":0,"dmg":26.,"cd":.16,"clip":20,"pel":1,"reload":1.4,"col":Color("7dffa8"),"price":380,"kick":.015,"recoil":.65,"wd":.012,"shot":"pulse"},
	{"name":"MIRAGE","shape":1,"dmg":18.,"cd":.3,"clip":15,"pel":2,"reload":1.7,"col":Color("d6b8ff"),"price":560,"kick":.022,"recoil":.9,"wd":.012,"shot":"burst"},
	{"name":"GALE","shape":0,"dmg":13.,"cd":.09,"clip":40,"pel":1,"reload":1.35,"col":Color("a8ffd6"),"price":300,"kick":.007,"recoil":.42,"wd":.009,"shot":"pulse"},
	{"name":"TITAN","shape":0,"dmg":150.,"cd":1.35,"clip":3,"pel":1,"reload":2.6,"col":Color("ff7a4d"),"price":900,"kick":.07,"recoil":1.85,"wd":.022,"shot":"burst"},
	{"name":"SPARK","shape":1,"dmg":9.,"cd":.06,"clip":44,"pel":1,"reload":1.2,"col":Color("ffe9a3"),"price":480,"kick":.005,"recoil":.35,"wd":.008,"shot":"pulse"},
	{"name":"NOCTURNE","shape":0,"dmg":62.,"cd":.7,"clip":9,"pel":1,"reload":1.95,"col":Color("7f8cff"),"price":700,"kick":.04,"recoil":1.35,"wd":.016,"shot":"burst"},
	{"name":"AURORA","shape":1,"dmg":24.,"cd":.26,"clip":16,"pel":2,"reload":1.6,"col":Color("7dffe0"),"price":640,"kick":.02,"recoil":.78,"wd":.013,"shot":"burst"},
	{"name":"OBSIDIAN","shape":0,"dmg":120.,"cd":1.05,"clip":6,"pel":1,"reload":2.15,"col":Color("8f9bb3"),"price":1200,"kick":.055,"recoil":1.55,"wd":.018,"shot":"burst"},
	{"name":"ZEPHYR","shape":1,"dmg":15.,"cd":.11,"clip":32,"pel":1,"reload":1.4,"col":Color("b6f2ff"),"price":760,"kick":.008,"recoil":.5,"wd":.01,"shot":"pulse"},
	{"name":"VORTEX","shape":0,"dmg":40.,"cd":.35,"clip":12,"pel":3,"reload":1.75,"col":Color("ff6a8a"),"price":1500,"kick":.03,"recoil":1.1,"wd":.014,"shot":"burst"}
]
var skins=[
	Color("ece9df"),Color("20262f"),Color("d8d2c4"),Color("1d3a34"),
	Color("6ff5ff"),Color("ff552e"),Color("ffb347"),Color("7dffa8"),
	Color("b28dff"),Color("ff6fd8"),Color("9dff6f"),Color("8ef0ff"),
	Color("ffd166"),Color("c9d4e2"),Color("ff8a3d"),Color("7f8cff"),
	Color("ffe066"),Color("a8ffd6"),Color("ff7a4d"),Color("7dffe0"),
	Color("8f9bb3"),Color("b6f2ff"),Color("ff6a8a"),Color("d4ff4d")
]
var skin_price=[0,150,250,400,500,600,650,700,750,800,850,900,950,1000,1100,1150,1200,1250,1300,1400,1500,1600,1700,1800]
var arena=Arena.new()
var surface_material
var surface_noise
var hud=Hud.new()
var sound=Sound.new()
var cam=Camera3D.new()
var player=CharacterBody3D.new()
var gun=MeshInstance3D.new()
var mascot=MeshInstance3D.new()
var bots=[]
var ally_mesh=[]
var gun_cache={}
var view_mat
var zone=0
var beacon=null
var beacon_at=Vector3.ZERO
var beacon_on=false
# Each character describes one zone in chapter order.
const OBJECTIVES=["cc","chc","csc","rsc","hcr","shh","rhr","hss","rhs","hre"]
const OBJECTIVE_KEYS={"c":"secure","h":"hold_zone","s":"rush_zone","r":"relay","e":"evac"}
const HOLD_TIME=4.
const RUSH_TIME=9.
var objective="c"
var objective_time=0.
var objective_leg=0
var bonus_timer=0.
var heat_center=Vector3.ZERO
var heat_time=0.
var heat_stage=0
var guidance=[]
var guide_cell=Vector2i(-99,-99)
var squad=[]
var enemies=[]
var balls=[]
var fx=[]
var effects={}
var phase="menu"
var previous="menu"
var lang_from="menu"
var opt={"last_ip":"","gear":0,"records":{},"times":{},"wins":0,"losses":0,"lifetime":0,"streak":0,"revivals":0,"longest":0,"shards":0,"cleared":0,"motion":true,"tips":true,"contrast":false,"invert":false,"reticle":0,"sector":0,"lang":"fr","sens":1.0,"quality":3,"limit":144,"fov":75,"volume":65,"music":35,"fps":true,"full":true,"best":[[0,0,0],[0,0,0],[0,0,0],[0,0,0]],"level":1,"gamemode":0,"chapter":1,"unlock":1,"credits":0,"wpns":[],"skins":[],"skin":0}
var bench=OS.get_cmdline_user_args().has("--bench")
var auto_test=OS.get_cmdline_user_args().has("--test")
var testing=false
var profile_path="user://profil.cfg"
var frame=0
var time=0.
var elapsed=0.
var wave=0
var table=waves[0]
var total=waves.size()
var tough=1.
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
var ammo=[]
var clip=[]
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
var test_move=Vector3.ZERO
var closing=false
var last_pos=Vector3.ZERO
const HUMAN_CENTER=.99
func render_pos(e,alpha):
	var p=e.prev.lerp(e.pos,alpha)
	return p-U*HUMAN_CENTER if e.kind==4 else p
var net=false
var is_host=false
var client=false
var peers={}
var net_orbs=[]
var eid_next=1
var snap_t=0.
var snap_age=0.
var remote_mode=-1
var prior_mode=0
var remote_ready=false
var host_paused=false
var net_pulse=0.
var bonus_wave=0
const DASH_SECONDS=.158
const HIT_GRACE=.16
const CONNECT_TIMEOUT=8.
var pending=0.
var session_level=-1
var run_mode=0
var session_mode=0
var run_level=1
var run_credits=0
var previous_record=0
var top_combo=0
var step_meter=0.
var low_timer=0.
var best_time=false
var prior_seconds=0.
var hp_lag=100.
var stride_side=1
var overview=false
var map_record=false
var air_time=0.
var jump_buffer=0.
var grace=0.
var pad_cooldown=0.
var lift_time=0.
var lift_dir=Vector3.ZERO
var reviving=-1
var landing=0.
var recover_t=0.
var save_error=false
var atlas_from="menu"
var atlas_pos=0
var rescue_used=false
var rescued=0
var shard=null
var shard_at=Vector3.ZERO
var reward_timer=0.
var skill=[0,0,0]
var focus_loss=false
func record_key():
	return "%d-%d-%d-%d"%[int(opt.gamemode),arena.sector,run_level,run_mode if int(opt.gamemode)==3 else 0]
func best_map():
	return int(opt.records.get(record_key(),0))
func is_extreme():
	return run_level==2
func healing():
	return (3. if is_extreme() else 5.)*(float(net_mode_data().regen) if net else 1.)
func can_join(address):
	var parts=address.split(".")
	if parts.size()!=4 or not address.is_valid_ip_address():return false
	for part in parts:
		if not part.is_valid_int() or str(int(part))!=part:return false
	return int(parts[0])>0 and int(parts[0])<224
func cancel_join(reason=""):
	net_close()
	menu()
	hud.net_status=reason
	set_phase("net")
func network_clock(dt):
	if not client:return
	if not remote_ready:
		pending-=dt
		if pending<=0.:cancel_join("timeout")
	elif snap_age>9.:cancel_join("lost")

const SNAP_INTERVAL=1./16.
func session_slot():
	return int(net_mode_data().gun) if net and (is_host or remote_ready) else -1
func match_slot():
	var choice=session_slot()
	mode=choice if choice>=0 else prior_mode
	if choice<0 and int(opt.wpns[mode])!=1:mode=0
	gun.mesh=gun_mesh()
	reload_t=0.
var net_port=7777
var update_state="idle"
var update_tag=""
var update_url=""
var update_sha256=""
var update_http=null
var update_file=""
var net_mode=0
var net_modes=[
	{"n":"mcoop","waves":10,"tough":0.,"regen":1.,"cap":6,"gun":-1,"hurt":1.},
	{"n":"mhorde","waves":0,"tough":.09,"regen":1.,"cap":7,"gun":-1,"hurt":1.},
	{"n":"mblitz","waves":0,"tough":.07,"regen":1.,"cap":8,"gun":-1,"hurt":1.},
	{"n":"mnemesis","waves":5,"tough":.05,"regen":.6,"cap":4,"gun":-1,"hurt":1.},
	{"n":"mduel","waves":5,"tough":0.,"regen":0.,"cap":6,"gun":-1,"hurt":1.},
	{"n":"msniper","waves":6,"tough":.04,"regen":0.,"cap":5,"gun":2,"hurt":1.},
	{"n":"mdefense","waves":8,"tough":.05,"regen":.5,"cap":8,"gun":-1,"hurt":1.},
	{"n":"mchaos","waves":8,"tough":.1,"regen":1.,"cap":8,"gun":-1,"hurt":1.},
	{"n":"mrush","waves":6,"tough":.06,"regen":1.,"cap":9,"gun":-1,"hurt":1.},
	{"n":"mtrain","waves":0,"tough":0.,"regen":1.,"cap":6,"gun":-1,"hurt":0.}
]
func shutdown():
	if closing:return
	if not testing and profile_path!="" and not opt.wpns.is_empty():save()
	closing=true
	net_close()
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
	if testing and profile_path=="user://profil.cfg":profile_path=""
	if profile_path!="":
		var loaded=cfg.load(profile_path)
		if loaded!=OK and FileAccess.file_exists(profile_path+".bak"):loaded=cfg.load(profile_path+".bak")
		if loaded==OK:
			for k in opt:
				var val=cfg.get_value("profil",k,opt[k])
				if typeof(val)==typeof(opt[k]) or ((val is float or val is int) and (opt[k] is float or opt[k] is int) and is_finite(float(val))):
					opt[k]=val
	opt.quality=clampi(int(opt.quality),0,3)
	opt.sens=clampf(float(opt.sens),.2,3.) if is_finite(float(opt.sens)) else 1.
	opt.fov=clampi(int(opt.fov),60,95)
	opt.volume=clampi(int(opt.volume),0,100)
	opt.music=clampi(int(opt.music),0,100)
	opt.reticle=clampi(int(opt.reticle),0,3)
	opt.shards=int(opt.shards)&1023
	opt.cleared=int(opt.cleared)&1023
	if not int(opt.limit) in [0,60,90,120,144,165,240]:opt.limit=144
	for stat in ["wins","losses","lifetime","streak","revivals","longest"]:opt[stat]=maxi(0,int(opt[stat]))
	for key in opt.times.keys():
		if not opt.times[key] is float or not is_finite(opt.times[key]) or opt.times[key]<=0.:opt.times.erase(key)
	if can_join(opt.last_ip):hud.ip=opt.last_ip
	for key in opt.records.keys():
		if not opt.records[key] is int or opt.records[key]<0:opt.records.erase(key)
	if not (opt.best is Array) or opt.best.size()==0:opt.best=[]
	elif not (opt.best[0] is Array):opt.best=[opt.best]
	if opt.best.size()>4:opt.best=opt.best.slice(0,4)
	for i in 4:
		if i>=opt.best.size():opt.best.append([0,0,0])
		elif not (opt.best[i] is Array) or opt.best[i].size()!=3:opt.best[i]=[0,0,0]
	opt.level=clampi(int(opt.level),0,2)
	opt.gamemode=clampi(int(opt.gamemode),0,3)
	opt.sector=clampi(int(opt.sector),0,chapters-1)
	if testing:
		if OS.get_cmdline_user_args().has("--extreme"):opt.level=2
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--sector="):
				opt.sector=clampi(int(arg.trim_prefix("--sector="))-1,0,chapters-1)
				print("QA map ",opt.sector+1)
	opt.unlock=clampi(int(opt.unlock),1,chapters)
	opt.chapter=clampi(int(opt.chapter),1,int(opt.unlock))
	if not (opt.wpns is Array) or opt.wpns.size()!=wpn.size():
		var old_w=opt.wpns if opt.wpns is Array else []
		opt.wpns=[]
		for i in wpn.size():opt.wpns.append(1 if (i<old_w.size() and old_w[i]==1) else 0)
	if not (opt.skins is Array) or opt.skins.size()!=skins.size():
		var old_s=opt.skins if opt.skins is Array else []
		opt.skins=[]
		for i in skins.size():opt.skins.append(1 if (i<old_s.size() and old_s[i]==1) else 0)
	for i in wpn.size():opt.wpns[i]=1 if opt.wpns[i]==1 else 0
	for i in skins.size():opt.skins[i]=1 if opt.skins[i]==1 else 0
	opt.wpns[0]=1
	opt.wpns[1]=1
	opt.gear=clampi(int(opt.gear),0,wpn.size()-1)
	if opt.wpns[opt.gear]==0:opt.gear=0
	mode=opt.gear
	for row in opt.best:
		for j in 3:
			if not row[j] is int or row[j]<0:row[j]=0
	opt.skins[0]=1
	opt.skin=clampi(int(opt.skin),0,skins.size()-1)
	if int(opt.skins[int(opt.skin)])!=1:opt.skin=0
	for w in wpn:
		clip.append(int(w["clip"]))
		ammo.append(int(w["clip"]))
	opt.credits=maxi(0,int(opt.credits))
	var noise=FastNoiseLite.new()
	noise.frequency=.026
	noise.fractal_octaves=5
	var img=noise.get_seamless_image(512,512)
	img.generate_mipmaps()
	var tex=ImageTexture.create_from_image(img)
	var mat=ShaderMaterial.new()
	mat.shader=preload("res://metal.gdshader")
	mat.set_shader_parameter("grit",tex)
	surface_material=mat
	surface_noise=tex
	add_child(arena)
	arena.setup(mat,tex,selected_sector())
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
	view_mat=mat.duplicate()
	view_mat.set_shader_parameter("is_view",true)
	for k in 4:bots.append(Models.drone(k,mat))
	bots.append(Models.human(2,mat))
	for k in 3:ally_mesh.append(Models.human(k,mat))
	make_beacon()
	add_child(mascot)
	mascot.mesh=bots[0]
	add_child(sound)
	hud.g=self
	add_child(hud)
	apply_settings()
	menu()
	check_update()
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
	if profile_path=="":return
	var cfg=ConfigFile.new()
	for k in opt:cfg.set_value("profil",k,opt[k])
	var tmp=profile_path+".tmp"
	var dir=DirAccess.open(profile_path.get_base_dir())
	save_error=true
	if dir==null or cfg.save(tmp)!=OK:return
	var name=profile_path.get_file()
	if dir.file_exists(name):
		var old=ConfigFile.new()
		if old.load(profile_path)==OK:
			if DirAccess.copy_absolute(ProjectSettings.globalize_path(profile_path),ProjectSettings.globalize_path(profile_path+".bak"))!=OK:return
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(profile_path))!=OK:
		push_warning("Cannot save NADIR profile")
		return
	save_error=false
func set_phase(s):
	overview=false
	phase=s
	hud.hover=-1
	hud.buttons.clear()
	if not testing:Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if s=="play" else Input.MOUSE_MODE_VISIBLE
	fire_request=false
	jump=false
	dash=false
	sound.action(s=="play")
func clear_objects():
	if is_instance_valid(shard):shard.queue_free()
	shard=null
	for list in [enemies,balls,fx]:
		for item in list:item.obj.queue_free()
		list.clear()
	for ally in squad:ally.obj.queue_free()
	squad.clear()
	if beacon!=null:beacon.visible=false
	beacon_on=false
func selected_sector():
	return int(opt.chapter)-1 if int(opt.gamemode)==2 else int(opt.sector)
func load_sector(index):
	if arena.sector==index:return
	arena.free()
	arena=Arena.new()
	add_child(arena)
	arena.setup(surface_material,surface_noise,index)
	var quality=int(opt.quality)
	arena.world.environment.glow_enabled=quality>0
	arena.sun.shadow_enabled=quality>0
	arena.sun.directional_shadow_max_distance=42. if quality<2 else 65.
func map_step(step):
	if net or int(opt.gamemode)==2:return
	opt.sector=posmod(int(opt.sector)+step,chapters)
	load_sector(selected_sector())
	save()
func menu():
	if net:net_close()
	session_level=-1
	run_level=int(opt.level)
	clear_objects()
	load_sector(selected_sector())
	set_phase("menu")
	mascot.visible=true
	gun.visible=false
	cam.fov=57
	cam.position=Vector3(-1,2.4,14.4)
	cam.rotation=Vector3(.124,-.026,0)
func brief():
	clear_objects()
	load_sector(selected_sector())
	set_phase("brief")
	mascot.visible=false
	gun.visible=false
	cam.fov=57
	cam.position=Vector3(-1,2.4,14.4)
	cam.rotation=Vector3(.124,-.026,0)
func chapter_data():
	return story[clampi(int(opt.chapter),1,chapters)-1]
func objective_for(index):
	return OBJECTIVES[int(opt.chapter)-1][index]
func mark_objective(at):
	beacon_at=at
	guide_cell=Vector2i(-99,-99)
	guidance.clear()
	if beacon!=null:beacon.position=at
func guide_objective():
	var here=arena.nearest(player.position)
	if guide_cell!=here:
		guide_cell=here
		guidance=arena.walk.get_id_path(here,arena.nearest(beacon_at))
func at_objective():
	var delta=player.position-beacon_at
	return absf(delta.y)<2. and Vector2(delta.x,delta.z).length()<=2.6
func make_beacon():
	beacon=Node3D.new()
	add_child(beacon)
	var col=MeshInstance3D.new()
	col.mesh=effect_mesh(Color("69ecff"),false)
	col.cast_shadow=0
	col.scale=Vector3(.14,3.2,.14)
	col.position.y=1.6
	beacon.add_child(col)
	var ring=MeshInstance3D.new()
	ring.mesh=effect_mesh(Color("69ecff"),false)
	ring.cast_shadow=0
	ring.scale=Vector3(2.6,.05,2.6)
	ring.position.y=.05
	beacon.add_child(ring)
	for i in 24:
		var angle=TAU*i/24.
		var tick=MeshInstance3D.new()
		tick.mesh=effect_mesh(Color("69ecff"),false)
		tick.cast_shadow=0
		tick.position=Vector3(0,.07,2.6).rotated(U,angle)
		tick.rotation.y=angle
		tick.scale=Vector3(.46,.065,.09)
		beacon.add_child(tick)
	beacon.visible=false
func story_zone():
	guidance.clear()
	guide_cell=Vector2i(-99,-99)
	var zones=chapter_data()["zones"]
	var z=zones[mini(zone,zones.size()-1)]
	wave=zone+1
	total=zones.size()
	table=z["units"]
	left=table.size()
	tough=1.
	next_spawn=.2
	ammo=clip.duplicate()
	life=minf(capacity,life+(15. if is_extreme() else 25.))
	reload_t=0.
	dash_cd=0.
	rescue_used=false
	chain=0.
	combo=0
	beacon_on=false
	objective=objective_for(zone)
	objective_time=0.
	objective_leg=0
	mark_objective(z["at"])
	if beacon!=null:beacon.visible=objective=="h"
	if objective=="h":guide_objective()
	notice="boss" if wave>=total and table.has(3) else "wave"
	notice_t=1.4
	end_t=-1.
	set_phase("play")
	sound.play("wave")
func update_mission(dt):
	if objective=="h":
		guide_objective()
		if at_objective() and objective_time<HOLD_TIME:
			objective_time=minf(HOLD_TIME,objective_time+dt)
			if objective_time>=HOLD_TIME:sound.play("fragment",-5.)
	if not enemies.is_empty() or left>0:return
	if not beacon_on:
		for b in balls:b.obj.queue_free()
		balls.clear()
		beacon_on=true
		if beacon!=null:beacon.visible=true
		if objective=="s":objective_time=RUSH_TIME
		score+=150
		save()
		notice="secure"
		notice_t=1.2
		sound.play("wave")
		guide_objective()
		return
	guide_objective()
	if objective=="s":objective_time=maxf(0.,objective_time-dt)
	if not at_objective():return
	if objective=="h" and objective_time<HOLD_TIME:return
	if objective in ["r","e"] and objective_leg==0:
		objective_leg=1
		var goal=Vector3(0,0,14) if objective=="e" else -beacon_at
		if goal.distance_to(beacon_at)<8.:goal=Vector3(12,0,10)
		mark_objective(arena.at_cell(arena.nearest(goal),0.))
		guide_objective()
		sound.play("aid",-4.)
		return
	if objective=="s" and objective_time>0.:
		score+=300
		opt.credits+=40
		bonus_timer=2.5
		sound.play("fragment",-4.)
		save()
	zone+=1
	if zone>=total:finish(true)
	else:story_zone()
func gun_mesh():
	var key=str(mode)+"_"+str(int(opt.skin))
	if not gun_cache.has(key):
		var w=wpn[mode]
		var col=skins[int(opt.skin)]
		gun_cache[key]=Models.blaster(int(w["shape"]),view_mat,col,w["col"],w["col"])
	return gun_cache[key]
func buy_slot(id):
	if not id.substr(2).is_valid_int():return
	var i=int(id.substr(2))
	if i<0 or i>=wpn.size():return
	var weapon=id.begins_with("bw")
	var cost=int(wpn[i].price) if weapon else int(skin_price[i])
	var owned=opt.wpns[i] if weapon else opt.skins[i]
	hud.shop_timer=1.65
	if not owned and int(opt.credits)<cost:
		hud.shop_note=hud.cap("credits")+"   −"+str(cost-int(opt.credits))
		sound.play("hurt",-14.)
		return
	hud.shop_note=hud.cap("equip")+"   /   "+(str(wpn[i].name) if weapon else "%02d"%(i+1))
	if id.begins_with("bw"):
		if i<0 or i>=wpn.size():return
		if int(opt.wpns[i])==1:mode=i
		elif int(opt.credits)>=int(wpn[i]["price"]):
			opt.credits=int(opt.credits)-int(wpn[i]["price"])
			opt.wpns[i]=1
			mode=i
			sound.play("win",-4.)
		else:sound.play("hurt",-14.)
		opt.gear=mode
		gun.mesh=gun_mesh()
	else:
		if i<0 or i>=skins.size():return
		if int(opt.skins[i])==1:opt.skin=i
		elif int(opt.credits)>=int(skin_price[i]):
			opt.credits=int(opt.credits)-int(skin_price[i])
			opt.skins[i]=1
			opt.skin=i
			sound.play("win",-4.)
		else:sound.play("hurt",-14.)
	save()
func shop_tab(id):
	hud.shop_timer=0.
	hud.shop_tab=id
	sound.play("tick")
func shop_page(step):
	hud.shop_timer=0.
	hud.shop_page=posmod(int(hud.shop_page)+step,3)
	sound.play("tick")
func start():
	clear_objects()
	run_level=session_level if client and session_level>=0 else int(opt.level)
	run_mode=net_mode
	bonus_wave=0
	reload_t=0.
	fire_request=false
	dash=false
	jump=false
	jump_buffer=0.
	grace=0.
	pad_cooldown=0.
	lift_time=0.
	reviving=-1
	air_time=0.
	landing=0.
	recover_t=0.
	reward_timer=0.
	heat_time=0.
	heat_stage=0
	heat_center=Vector3(0,0,14)
	bonus_timer=0.
	objective="c"
	run_credits=int(opt.credits)
	top_combo=0
	best_time=false
	prior_seconds=0.
	hp_lag=100.
	step_meter=0.
	low_timer=0.
	rescue_used=false
	rescued=0
	skill=[0,0,0]
	map_record=false
	previous_record=0
	if not client:load_sector(selected_sector())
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
	if net:
		if not client:prior_mode=mode
		match_slot()
	elif int(opt.wpns[clampi(mode,0,wpn.size()-1)])!=1:mode=0
	zone=0
	gun.mesh=gun_mesh()
	gun.visible=true
	mascot.visible=false
	player.position=Vector3(0,.02,14)
	last_pos=player.position
	player.velocity=Vector3.ZERO
	spawn_squad()
	ang=Vector2.ZERO
	ads=0.
	run_seed=0
	for k in ["hurt_t","hit_t","kill_t","flash","recoil","kick","swap_t","dash_t","cooldown","safe"]:set(k,0.)
	if int(opt.gamemode)==2:
		if not has_shard(arena.sector):
			shard_at=arena.decks[arena.sector%2]+U*1.03
			shard=MeshInstance3D.new()
			shard.mesh=effect_mesh(Color("ffd266"),false)
			shard.scale=Vector3.ONE*.48
			shard.position=shard_at
			shard.cast_shadow=0
			add_child(shard)
			for axis in [Vector3.UP,Vector3.RIGHT,Vector3.BACK]:
				var piece=MeshInstance3D.new()
				piece.mesh=effect_mesh(Color("68f5ff"),false)
				piece.scale=Vector3.ONE*.24+axis*1.83
				piece.cast_shadow=0
				shard.add_child(piece)
		story_zone()
	else:begin_wave()
	view(0.)
func blitz_wave(n):
	var out=[]
	var count=mini(9,2+int(n*.72))
	for i in count:
		var r=randi()%100
		if n%5==0 and i==0:out.append(3)
		elif r<18+mini(n*3,32):out.append(2)
		elif n>=4 and r>93:out.append(4)
		elif r<62:out.append(1)
		else:out.append(0)
	return out
func begin_wave():
	wave+=1
	if wave%5==1:rescue_used=false
	var m=int(opt.gamemode)
	if m==0:
		table=waves[mini(wave,waves.size())-1]
		total=waves.size()
		tough=1.
	elif m==1:
		table=blitz_wave(wave)
		total=0
		tough=1.+(wave-1)*.07
	elif m==3:
		var data=net_mode_data()
		table=net_wave_table(wave)
		total=int(data["waves"])
		tough=1.+(wave-1)*float(data["tough"])
	else:
		story_zone()
		return
	left=table.size()
	next_spawn=.15
	ammo=clip.duplicate()
	var heal=(20. if is_extreme() else 35.)*(float(net_mode_data().regen) if net else 1.)
	if is_host and life<=0.:life=60.
	else:life=minf(capacity,life+heal)
	if net and is_host:
		for p in peers.values():
			p.life=60. if p.life<=0. else minf(100.,p.life+heal)
			p.dodge=0.
	reload_t=0.
	dash_cd=0.
	chain=0.
	combo=0
	notice="boss" if table.has(3) else "wave"
	notice_t=1.85
	end_t=-1.
	set_phase("play")
	sound.play("wave")
func finish(win):
	if phase in ["win","dead"]:return
	var row=opt.best[int(opt.gamemode)]
	previous_record=int(row[run_level])
	map_record=score>best_map()
	if map_record:opt.records[record_key()]=score
	prior_seconds=float(opt.times.get(record_key(),0.))
	best_time=win and elapsed>0. and (prior_seconds==0. or elapsed<prior_seconds) and not net
	if best_time:opt.times[record_key()]=elapsed
	if win and int(opt.gamemode)==0:opt.credits+=300
	opt["wins" if win else "losses"]+=1
	opt.streak=maxi(int(opt.streak),top_combo)
	opt.lifetime+=killed
	opt.revivals+=rescued
	if int(opt.gamemode)==1:opt.longest=maxi(int(opt.longest),wave)
	if win and int(opt.gamemode)==2:opt.cleared=int(opt.cleared)|(1<<arena.sector)
	new_record=score>previous_record
	row[run_level]=maxi(score,previous_record)
	if win and int(opt.gamemode)==2:opt.unlock=maxi(int(opt.unlock),mini(int(opt.chapter)+1,chapters))
	save()
	if net and is_host:rpc("net_end",win)
	set_phase("win" if win else "dead")
	sound.play("win" if win else "dead")
func squad_names():
	var m=int(opt.gamemode)
	if m==3:return []
	var n=2 if m==0 else (1 if m==1 else [1,1,2,2,2,2,3,3,3,3][clampi(int(opt.chapter),1,chapters)-1])
	return ["VEGA","ORION","KESTREL"].slice(0,n)
func spawn_squad():
	var names=squad_names()
	for i in names.size():
		var obj=MeshInstance3D.new()
		obj.mesh=ally_mesh[i]
		add_child(obj)
		var p=arena.at_cell(arena.nearest(player.position+Vector3([-2.4,2.4,0.][i],0,-1.7 if i<2 else 2.)),.02)
		obj.position=p
		var hp=[56.,42.,32.][int(opt.level)]
		squad.append({"obj":obj,"pos":p,"prev":p,"hp":hp,"max":hp,"cd":randf(),"down":0.,"dead":false,"name":names[i]})
func update_squad(dt):
	for i in squad.size():
		var ally=squad[i]
		var obj=ally.obj
		var p=ally.pos
		if ally.down>0.:
			ally.down-=dt
			obj.rotation.x=lerpf(obj.rotation.x,1.42,dt*4.)
			if ally.down<=0.:
				ally.down=0.
				ally.dead=true
			continue
		if ally.dead:
			obj.rotation.x=1.42
			continue

		ally.repath=ally.get("repath",0.)-dt
		if ally.repath<=0.:
			var spot=player.position+Vector3([-2.7,2.7,0.][i],0,-1.9 if i<2 else 2.2).rotated(U,yaw)
			ally.route=arena.walk.get_id_path(arena.nearest(p),arena.nearest(spot))
			ally.node=1
			ally.repath=.32
		if ally.node<ally.route.size():
			var delta=arena.at_cell(ally.route[ally.node],p.y)-p
			p=p.move_toward(p+delta,dt*minf(8.6,2.+(ally.route.size()-ally.node)*.9))
			if delta.length()<.13:ally.node+=1
		p.x=clampf(p.x,-20.,20.)
		p.z=clampf(p.z,-20.,20.)
		ally.prev=ally.pos
		ally.pos=p
		var target=null
		var best=676.
		var origin=p+U*1.32
		ally.cd=maxf(0.,ally.cd-dt)
		for e in enemies:
			var d=e.pos.distance_squared_to(p)
			if d>=best or e.hp<=0.:continue
			# Drones are meshes. Only the scenery can obstruct this segment.
			if ally.cd<=0. and ray(origin,e.pos).distance_to(e.pos)>.025:continue
			best=d
			target=e
		if target!=null:
			var look=target.pos-p
			look.y=0.
			if look.length()>.1:obj.rotation.y=lerp_angle(obj.rotation.y,atan2(-look.x,-look.z),minf(1.,dt*12.))
			if ally.cd<=0.:
				ally.cd=1.65+randf()*.65
				line(origin,target.pos,.016,Color("9ff5ff"),.12)
				sound.play("pulse",-13.)
				target.hp-=5.
				target.hurt=.12
				if target.hp<=0.:
					killed+=1
					for l in 12:spark(target.pos,Color("ff6122") if l%2 else Color("9ff5ff"),randf_range(.05,.2),randf_range(.2,.45),Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1))*5.)
					sound.play("kill",-4.)
					target.obj.queue_free()
					enemies.erase(target)
		else:
			ally.cd=maxf(ally.cd,.12)
			obj.rotation.y=lerp_angle(obj.rotation.y,yaw,dt*3.)
func open_atlas():
	if not phase in ["menu","brief","net"]:return
	atlas_from=phase
	atlas_pos=selected_sector()
	set_phase("atlas")
func pick_map(n):
	if n<0 or n>=chapters or phase!="atlas":return
	if int(opt.gamemode)==2:
		if n>=int(opt.unlock):return
		opt.chapter=n+1
	else:opt.sector=n
	load_sector(n)
	save()
	if atlas_from=="brief":brief()
	else:set_phase(atlas_from)
func act(id):
	if id.begins_with("pick_"):
		pick_map(int(id.trim_prefix("pick_")))
		return
	sound.play("click")
	if (id.begins_with("bw") or id.begins_with("bs")) and id.length()>2:
		buy_slot(id)
		return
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
		"play":
			if int(opt.gamemode)==3:
				hud.net_status=""
				hud.replace_ip=true
				set_phase("net")
			elif int(opt.gamemode)==2 and phase!="brief":brief()
			else:start()
		"again":
			if int(opt.gamemode)==3:menu()
			else:start()
		"atlas":open_atlas()
		"atlas_back":set_phase(atlas_from)
		"stats":set_phase("stats")
		"net_mode_prev":net_mode_step(-1)
		"net_mode_next":net_mode_step(1)
		"update":start_update()
		"update_check":check_update(true)
		"net_host":host_game()
		"net_join":join_game()
		"net_cancel":cancel_join()
		"net_ip":hud.replace_ip=true
		"net_back":menu()
		"next":
			if int(opt.chapter)<int(opt.unlock):
				opt.chapter=int(opt.chapter)+1
				save()
				brief()
		"mode":
			if net:menu()
			opt.gamemode=(int(opt.gamemode)+1)%4
			load_sector(selected_sector())
			save()
		"map_prev":map_step(-1)
		"map_next":map_step(1)
		"chapter":
			opt.chapter=posmod(int(opt.chapter),int(opt.unlock))+1
			load_sector(selected_sector())
			save()
		"shop":
			previous=phase
			set_phase("shop")
		"tab_bw","tab_bs":shop_tab(id.trim_prefix("tab_"))
		"shop_prev":shop_page(-1)
		"shop_next":shop_page(1)
		"menu":menu()
		"resume":set_phase("play")
		"quit":shutdown()
		"settings_page":hud.settings_page=1-hud.settings_page
		"opts":
			hud.settings_page=0
			previous=phase
			set_phase("opts")
		"back":
			save()
			set_phase(previous)
		"level":
			opt.level=(int(opt.level)+1)%3
			save()
		"p0","p1","p2":
			if net or phase!="upgrade":return
			if id=="p2" and boost<=.32:return
			skill[int(id.right(1))]+=1
			if id=="p0":power+=.25
			if id=="p1":
				capacity+=30.
				life=capacity
			if id=="p2":boost=maxf(.32,boost*.75)
			begin_wave()
		_:
			var change=1 if id.ends_with("+") else -1
			var key=id.left(-1)
			match key:
				"quality":opt.quality=posmod(int(opt.quality)+change,4)
				"limit":
					var caps=[60,90,120,144,165,240,0]
					opt.limit=caps[posmod(caps.find(int(opt.limit))+change,caps.size())]
				"fps","full","motion","contrast","tips","invert":opt[key]=not opt[key]
				"reticle":opt.reticle=posmod(int(opt.reticle)+change,4)
				"sens":opt.sens=clampf(snappedf(opt.sens+change*.1,.1),.2,3.)
				"volume","music":opt[key]=clampi(int(opt[key])+change*5,0,100)
				"fov":opt.fov=clampi(int(opt.fov)+change*5,60,95)
			if key in ["quality","limit","full","volume","music"]:apply_settings()
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		focus_loss=true
		if not testing and sound.is_inside_tree():
			sound.focus(false)
			Engine.max_fps=30
		if phase=="play" and not testing:set_phase("pause")
	if what==NOTIFICATION_APPLICATION_FOCUS_IN:
		focus_loss=false
		if not testing and sound.is_inside_tree():
			sound.focus(true)
			Engine.max_fps=int(opt.limit)
func _input(e):
	if testing or closing:return
	handle_input(e)
func handle_input(e):
	if e is InputEventKey and not e.echo and e.physical_keycode==KEY_TAB and phase=="play":
		overview=e.pressed
		return
	if e is InputEventMouseMotion and phase=="play" and not host_paused:
		var delta=e.screen_relative*.0021*opt.sens*(1.-ads*.42)
		yaw-=delta.x
		pitch=clampf(pitch+delta.y*(1. if opt.invert else -1.),-1.47,1.47)
		ang=(ang+delta*.14).limit_length(.036)
	if e is InputEventMouseButton and e.pressed:
		if phase=="play":
			if host_paused or (net and life<=0.):return
			if e.button_index==MOUSE_BUTTON_LEFT:fire_request=true
			if e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:swap(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
		elif phase=="shop" and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:shop_page(-1 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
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
			"stats":
				if key in [KEY_ESCAPE,KEY_ENTER,KEY_P]:menu()
			"atlas":
				var count=int(opt.unlock) if int(opt.gamemode)==2 else chapters
				if key==KEY_ESCAPE:act("atlas_back")
				if key in [KEY_ENTER,KEY_SPACE]:pick_map(atlas_pos)
				if key in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
					if key in [KEY_LEFT,KEY_RIGHT]:
						atlas_pos=posmod(atlas_pos+(-1 if key==KEY_LEFT else 1),count)
					elif key==KEY_UP and atlas_pos>=5:atlas_pos-=5
					elif key==KEY_DOWN and atlas_pos+5<count:atlas_pos+=5
				if key>=KEY_1 and key<=KEY_9:pick_map(key-KEY_1)
				if key==KEY_0:pick_map(9)
			"menu":
				if key==KEY_TAB:open_atlas()
				if key==KEY_L:act("languages")
				if key==KEY_M:act("mode")
				if key==KEY_LEFT:map_step(-1)
				if key==KEY_RIGHT:map_step(1)
				if key==KEY_B:act("shop")
				if key==KEY_P:act("stats")
				if key==KEY_ENTER:act("play")
			"brief":
				if key==KEY_TAB:open_atlas()
				if key in [KEY_ENTER,KEY_SPACE]:act("play")
				if key==KEY_ESCAPE:menu()
			"play":
				match key:
					KEY_ESCAPE:set_phase("pause")
					KEY_SPACE:jump=true
					KEY_SHIFT:dash=true
					KEY_R:reload_now()
					KEY_E:swap()
					KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9:
						var slot=key-KEY_1
						if session_slot()<0 and slot<wpn.size() and int(opt.wpns[slot])==1 and mode!=slot:
							mode=slot
							gun.mesh=gun_mesh()
							reload_t=0.
							swap_t=.29
							cooldown=maxf(cooldown,.23)
							sound.play("swap")
			"pause":
				if key in [KEY_ESCAPE,KEY_ENTER]:set_phase("play")
			"opts":
				if key==KEY_TAB:act("settings_page")
				if key==KEY_L:act("languages")
				if key==KEY_ESCAPE:act("back")
			"joining":
				if key==KEY_ESCAPE:cancel_join()
			"net":
				if key==KEY_TAB:open_atlas()
				if key==KEY_BACKSPACE:
					hud.ip="" if hud.replace_ip or e.ctrl_pressed else hud.ip.left(-1)
					hud.replace_ip=false
				elif key==KEY_A and e.ctrl_pressed:hud.replace_ip=true
				elif key==KEY_V and e.ctrl_pressed:
					var pasted=DisplayServer.clipboard_get().strip_edges()
					if can_join(pasted):
						hud.ip=pasted
						hud.replace_ip=false
						hud.net_status=""
					else:hud.net_status="bad_ip"
				elif key==KEY_DELETE:
					hud.ip=""
					hud.replace_ip=false
				elif key==KEY_ENTER:join_game()
				elif key==KEY_ESCAPE:menu()
				elif key==KEY_H:host_game()
				elif key==KEY_UP:map_step(-1)
				elif key==KEY_DOWN:map_step(1)
				elif key==KEY_LEFT:net_mode_step(-1)
				elif key==KEY_RIGHT:net_mode_step(1)
				else:
					var ch=char(e.unicode)
					if e.unicode>0 and ("0123456789.").contains(ch):
						if hud.replace_ip:hud.ip=""
						hud.replace_ip=false
						hud.net_status=""
						if hud.ip.length()<15:hud.ip+=ch
			"shop":
				if key==KEY_ESCAPE:act("back")
				if key==KEY_TAB:act("tab_bs" if hud.shop_tab=="bw" else "tab_bw")
				if key in [KEY_LEFT,KEY_A]:act("shop_prev")
				if key in [KEY_RIGHT,KEY_D]:act("shop_next")
			"win","dead":
				if key==KEY_ENTER:act("again")
				if key==KEY_ESCAPE:menu()
			"upgrade":
				if key in [KEY_1,KEY_2,KEY_3]:act("p"+str(key-KEY_1))
func swap(direction=1):
	if swap_t>0 or session_slot()>=0:return
	var next=0
	for i in range(1,wpn.size()):
		var m=posmod(mode+i*direction,wpn.size())
		if int(opt.wpns[m])==1:
			next=m
			break
	if next==mode:return
	mode=next
	gun.mesh=gun_mesh()
	reload_t=0.
	swap_t=.29
	cooldown=maxf(cooldown,.23)
	sound.play("swap")
func reload_now():
	if reload_t<=0 and ammo[mode]<clip[mode] and swap_t<=0:
		reload_t=float(wpn[mode]["reload"])
		sound.play("reload")
func _physics_process(dt):
	if is_host and net and phase in ["pause","opts","languages"]:
		net_pulse-=dt
		if net_pulse<=0.:
			send_snap()
			net_pulse=.4
	if phase!="play" or host_paused:return
	elapsed+=dt
	low_timer=maxf(0.,low_timer-dt)
	if life>0. and life<capacity*.23 and low_timer<=0.:
		low_timer=2.4
		sound.play("critical",-12.)
	hp_lag=maxf(life,move_toward(hp_lag,life,dt*22.))
	optional_goals(dt)
	bonus_timer=maxf(0.,bonus_timer-dt)
	for key in ["dash_t","dash_cd","safe","swap_t","hurt_t","hit_t","kill_t","notice_t","chain","flash"]:
		set(key,maxf(0.,get(key)-dt))
	cooldown=maxf(-dt,cooldown-dt)
	if reload_t>0:
		reload_t=maxf(0.,reload_t-dt)
		if reload_t==0:ammo[mode]=clip[mode];sound.play("swap")
	if client:
		net_client(dt)
		return
	if life>0.:
		if safe<=0:life=minf(capacity,life+healing()*dt)
		play_local(dt)
	else:
		clear_actions()
	next_spawn-=dt
	var cap=8 if int(opt.gamemode)==1 else (7 if is_extreme() else 6)
	if int(opt.gamemode)==3:cap=int(net_mode_data()["cap"])
	if left>0 and next_spawn<=0 and enemies.size()<cap:
		if int(opt.gamemode)==2:spawn(table[table.size()-left],beacon_at)
		else:spawn(table[table.size()-left])
		left-=1
		next_spawn=maxf(.22,1.08-wave*.094)*(.8 if is_extreme() else 1.)
		if int(opt.gamemode)==3:next_spawn*=.72
	update_bots(dt)
	update_squad(dt)
	update_balls(dt)
	if is_extreme() and int(opt.gamemode) in [0,1] and not enemies.is_empty():
		update_heat(dt)
	if net and is_host:
		for p in peers.values():
			p.inv=maxf(0.,p.inv-dt)
			p.dodge=maxf(0.,p.dodge-dt)
			p.safe=maxf(0.,p.safe-dt)
			if p.life>0. and p.safe==0.:p.life=minf(100.,p.life+dt*healing())
		snap_t+=dt
		if snap_t>=SNAP_INTERVAL:
			snap_t-=SNAP_INTERVAL
			send_snap()
	if life<=0 and (not is_host or not peers.values().any(func(m):return m.life>0.)):
		finish(false)
		return
	if int(opt.gamemode)==2:
		update_mission(dt)
		return
	if left==0 and enemies.is_empty():
		complete_wave(dt)
func complete_wave(dt):
	if end_t<0.:
		end_t=1.25
		for b in balls:b.obj.queue_free()
		balls.clear()
		award_wave(wave)
		if is_host:rpc("award_wave",wave)
		notice="secure"
		notice_t=1.2
		sound.play("wave")
	end_t-=dt
	if end_t<=0.:
		if int(opt.gamemode)==3:
			if total>0 and wave>=total:finish(true)
			else:begin_wave()
		elif int(opt.gamemode)==1:
			if wave%5==0:set_phase("upgrade")
			else:begin_wave()
		elif wave>=total:finish(true)
		else:set_phase("upgrade")
# Extreme solo arenas vent heat under stationary players. Moving clears it.
func update_heat(dt):
	if player.position.distance_to(heat_center)>=2.5:
		heat_center=player.position
		heat_time=0.
		heat_stage=0
	var before=heat_time
	heat_time+=dt
	if before<3.5 and heat_time>=3.5:sound.play("warn",-2.)
	if heat_time>=6.:
		heat_time=0.
		life=maxf(0.,life-(24.+12.*heat_stage))
		heat_stage=mini(heat_stage+1,3)
		safe=6.
		hurt_t=.39
		sound.play("hurt")
func has_shard(index):
	return bool(int(opt.shards)&(1<<index))
func shard_count():
	var n=0
	for i in chapters:
		if has_shard(i):n+=1
	return n
func nearby_lift():
	if player.position.y>.38 or lift_time>0. or pad_cooldown>0.:return -1
	for i in arena.lifts.size():
		if player.position.distance_squared_to(arena.lifts[i])<2.1:return i
	return -1
func squad_support(dt,holding):
	var before=reviving
	reviving=-1
	if rescue_used or net:return
	var nearest=2.7
	for i in squad.size():
		var ally=squad[i]
		var d=ally.pos.distance_to(player.position)
		if ally.dead and ally.down<=0. and d<nearest and ray(player.position+U,ally.pos+U).distance_to(ally.pos+U)<.1:
			reviving=i
			nearest=d
	if before!=reviving:recover_t=0.
	if reviving<0 or not holding or hurt_t>0. or dash_t>0. or fire_request or (not testing and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		recover_t=0.
		return
	recover_t+=dt
	if recover_t>=1.15:
		var mate=squad[reviving]
		mate.dead=false
		mate.down=0.
		mate.hp=mate.max*.6
		mate.obj.rotation.x=0.
		mate.repath=0.
		mate.cd=.48
		rescue_used=true
		rescued+=1
		recover_t=0.
		reviving=-1
		sound.play("aid",-3.)
func optional_goals(dt):
	if shard!=null:
		shard.rotation=Vector3(.68,time*1.68,.64)
		shard.position=shard_at+U*sin(time*2.7)*.13
		if (player.position+U).distance_to(shard_at)<1.72 and player.position.y>3.:
			opt.shards=int(opt.shards)|(1<<arena.sector)
			var bonus=250 if shard_count()==10 else 75
			opt.credits+=bonus
			reward_timer=3.
			sound.play("fragment",-4.)
			shard.queue_free()
			shard=null
			save()
	reward_timer=maxf(0.,reward_timer-dt)
	squad_support(dt,not testing and Input.is_physical_key_pressed(KEY_F))
func movement(dt):
	var dir=Vector3.ZERO
	if not testing:
		dir=Vector3(int(Input.is_physical_key_pressed(KEY_D))-int(Input.is_physical_key_pressed(KEY_A)),0,int(Input.is_physical_key_pressed(KEY_S))-int(Input.is_physical_key_pressed(KEY_W))).normalized().rotated(U,yaw)
	elif bench:dir=Vector3(sin(elapsed*1.7),0,0)
	else:dir=test_move
	var ground=player.is_on_floor()
	pad_cooldown=maxf(0.,pad_cooldown-dt)
	landing=move_toward(landing,0.,dt*3.)
	lift_time=maxf(0.,lift_time-dt)
	jump_buffer=.125 if jump else maxf(0.,jump_buffer-dt)
	jump=false
	if ground:
		if air_time>.32:
			landing=minf(.42,air_time*.36)
			sound.play("land",-8.)
		air_time=0.
		grace=.11
		jumps=0
	else:
		air_time+=dt
		grace=maxf(0.,grace-dt)
		if grace<=0. and jumps==0:jumps=1
	if jump_buffer>0. and lift_time<=0.:
		var pad=nearby_lift()
		if pad>=0:
			lift_time=.96
			pad_cooldown=1.6
			var target=arena.decks[pad]-player.position
			lift_dir=Vector3(target.x,0,target.z)/lift_time
			player.velocity.y=15.
			jumps=2
			jump_buffer=0.
			dash_t=0.
			sound.play("lift",-6.)
		elif jumps<2:
			player.velocity.y=8.6
			jumps+=1
			jump_buffer=0.
			sound.play("jump")
	if dash and dash_cd<=0. and lift_time<=0.:
		dash_cd=boost
		dash_t=DASH_SECONDS
		if client:snap_t=SNAP_INTERVAL
		dash_dir=dir if dir.length()>.1 else Vector3.FORWARD.rotated(U,yaw)
		sound.play("dash")
	dash=false
	var vel=player.velocity
	var h=Vector3(vel.x,0,vel.z).move_toward(dir*(8.1-3.85*ads),dt*(62. if ground else 31.))
	if lift_time>0.:h=lift_dir
	vel=h+U*(vel.y-23.*dt)
	if dash_t>0:vel=dash_dir*25.+U*maxf(0.,vel.y)
	player.velocity=vel
	player.move_and_slide()
	if player.position.y< -5.:
		player.position=Vector3(0,.1,14)
		player.velocity=Vector3.ZERO
		last_pos=player.position
	if ground and dash_t<=0. and lift_time<=0.:
		step_meter+=h.length()*dt
		if step_meter>2.65:
			step_meter-=2.65
			stride_side=-stride_side
			sound.play("foot",-15.+float(stride_side))
	step_t+=h.length()*dt*1.76
	roll=lerpf(roll,-dir.rotated(U,-yaw).x*.026,dt*9.)
func view(dt):
	gun.visible=not net or life>0.
	if net and life<=0.:
		for mate in peers.values():
			if mate.life<=0.:continue
			var focus=mate.obj.position+U*1.6
			var behind=Vector3(0,1.3,3.8).rotated(U,mate.get("heading",0.))
			cam.position=focus.lerp(ray(focus,focus+behind),.88)
			if cam.position.distance_squared_to(focus)>.01:cam.look_at(focus,U)
			cam.fov=opt.fov
			return
	var aiming=(Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) if not testing else test_aim) and reload_t<=0 and swap_t<=0 and dash_t<=0
	ads=move_toward(ads,1. if aiming else 0.,dt*6.8)
	kick*=exp(-dt*13.)
	recoil*=exp(-dt*16.)
	ang*=exp(-dt*11.)
	cam.fov=lerpf(opt.fov,52.,ads)+((dash_t*53+recoil*1.9) if opt.motion else 0.)
	var interp=Engine.get_physics_interpolation_fraction()
	cam.position=last_pos.lerp(player.position,interp)+U*(1.59+.012*sin(step_t*2.)*(1.-ads))
	cam.rotation=Vector3(pitch+kick,yaw,roll if opt.motion else 0.)
	if opt.motion:cam.position.y-=landing*.26
	if not opt.motion:cam.position.y=lerpf(last_pos.y,player.position.y,interp)+1.59
	var reload_f=sin(PI*reload_t/float(wpn[mode]["reload"]))
	var drop=reload_f+sin(PI*swap_t/.29)*.9+(dash_t*2.7+landing if opt.motion else 0.)
	var bob=Vector3(sin(step_t)*.014-ang.x,.012*cos(2*step_t)+sin(time*2.5)*.003+ang.y,0)
	if not opt.motion:bob=Vector3.ZERO
	gun.position=(Vector3(.235,-.259,-.47)+bob).lerp(Vector3(0,-.191,-.451),ads)+Vector3(-reload_f*.055,-drop*.144,recoil*.067)
	gun.rotation=Vector3(recoil*.1+reload_f*.43-drop*.31,.104*(1.-ads)+reload_f*.48,-reload_f*.89-.044*(1.-ads))
func animate_actor(actor,dt):
	if DisplayServer.get_name()=="headless":return
	var obj=actor.obj
	var last=actor.get("shown",obj.position)
	var step=minf(.25,Vector2(obj.position.x-last.x,obj.position.z-last.z).length())
	actor.shown=obj.position
	var strength=clampf(step/maxf(.001,dt)/4.,0.,1.)
	actor.stride=move_toward(actor.get("stride",0.),strength,dt*7.)
	actor.cycle=fmod(actor.get("cycle",0.)+step*4.55,TAU)
	var breathing=sin(time*2.83+float(obj.get_instance_id()%31))
	var lean=float(actor.get("hurt",0.))*.92
	obj.set_instance_shader_parameter("gait",Vector4(actor.cycle,actor.stride,breathing,lean) if not actor.get("dead",false) else Vector4.ZERO)
func _process(dt):
	if client:
		if remote_ready and phase!="play":snap_age+=dt
		network_clock(dt)
	hud.shop_timer=maxf(0.,hud.shop_timer-dt)
	hud.alert_time=maxf(0.,hud.alert_time-dt)
	time+=dt
	frame+=1
	if mascot.visible:
		mascot.position=Vector3(.74,3.12+.114*sin(time*1.68),10.53)
		mascot.rotation=Vector3(.092,-.54+.15*sin(time*.8),-.21+.057*cos(time))
	if phase=="play":
		view(dt)
		update_fx(dt)
		var blend=Engine.get_physics_interpolation_fraction()
		snap_age+=dt
		var remote_blend=clampf(snap_age/SNAP_INTERVAL,0.,1.)
		for e in enemies:
			e.obj.position=render_pos(e,remote_blend if client else blend)
			if e.kind==4:animate_actor(e,dt)
			if client:
				var d=cam.position-e.pos
				if e.kind==4:e.obj.rotation.y=lerp_angle(e.obj.rotation.y,atan2(-d.x,-d.z),minf(1.,dt*14.))
				elif d.length()>.08:e.obj.look_at(cam.position,U,true)
		for b in balls:b.obj.position=b.prev.lerp(b.pos,blend)
		for ally in squad:
			ally.obj.position=ally.prev.lerp(ally.pos,blend)
			animate_actor(ally,dt)
		for id in peers:
			var other=peers[id]
			other.obj.visible=other.life>0.
			other.age+=dt
			other.obj.rotation.y=lerp_angle(other.obj.rotation.y,other.get("heading",0.),minf(1.,dt*16.))
			other.obj.position=other.prev.lerp(other.pos,minf(1.,other.age/SNAP_INTERVAL))
			animate_actor(other,dt)
	hud.queue_redraw()
	if testing:check_run(dt)
func ray(a,b):
	var query=PhysicsRayQueryParameters3D.create(a,b,1)
	var result=get_world_3d().direct_space_state.intersect_ray(query)
	return b if result.is_empty() else result.position
func spawn(kind,at=null):
	var obj=MeshInstance3D.new()
	obj.mesh=bots[kind]
	add_child(obj)
	var points=[Vector3(1,3,-2),Vector3(-10,3,-5),Vector3(11,3,-10),Vector3(-3,4,-18),Vector3(17,4,8),Vector3(-16,3,6),Vector3(8,3,17),Vector3(-9,3,16)]
	var p
	if at!=null:
		var ring=Vector3(randf_range(-1,1),0,randf_range(-1,1)).normalized()
		p=at+ring*randf_range(4.5,8.5)
		p.y=.05 if kind==4 else [3.,3.,3.5,6.,.05][kind]
	else:
		p=points[run_seed%8]
		if kind==3:p=Vector3(0,6,0)
		if kind==4:p.y=.05
		if p.distance_to(player.position)<10:p=-p; p.y=4
	if kind==4:p=arena.at_cell(arena.nearest(p),HUMAN_CENTER)
	else:
		p.x=clampf(p.x,-20.,20.)
		p.z=clampf(p.z,-20.,20.)
		for block in arena.blocks:
			var gap=(p-block[0]).abs()-block[1]*.5
			var margin=1.95 if kind==3 else .95
			if maxf(gap.x,gap.z)<margin:p.y=maxf(p.y,block[1].y+margin)
	run_seed+=1
	obj.position=p-U*HUMAN_CENTER if kind==4 else p
	var scale_f=[1.,.81,1.12,2.38,1.][kind]
	obj.scale=Vector3.ONE*scale_f
	var hp=[65.,44.,135.,1180.,58.][kind]*[.82,1.,1.24][int(opt.level)]*tough
	var eid=eid_next
	eid_next+=1
	var lamp=orb(Color("ff511e"))
	obj.add_child(lamp)
	lamp.position.z=.67
	lamp.visible=false
	enemies.append({"obj":obj,"pos":p,"prev":p,"kind":kind,"hp":hp,"max":hp,"seed":run_seed*2.35,"radius":scale_f*.76,"cd":1.45+randf(),"hurt":0.,"lamp":lamp,"target":Vector3.ZERO,"locked":false,"sight":true,"check":0.,"eid":eid})
func flank(e,p,dt,goal):
	if not e.has("route") or e.repath<=0.:
		e.route=arena.walk.get_id_path(arena.nearest(p),arena.nearest(goal))
		e.node=1 if e.route.size()>1 else 0
		e.repath=.72
	e.repath-=dt
	while e.node<e.route.size():
		var delta=arena.at_cell(e.route[e.node],p.y)-p
		if delta.length()>.12:return delta.normalized()*4.
		e.node+=1
	return Vector3.ZERO
func update_bots(dt):
	for e in enemies:
		var obj=e.obj
		var p=e.pos
		var k=e.kind
		var t=elapsed+e.seed
		e.hurt=maxf(0.,e.hurt-dt)
		var dest=cam.position-p
		var focus_point=cam.position
		var prediction=player.velocity
		if is_host and net:
			var closest=dest.length_squared() if life>0. else INF
			for mate in peers.values():
				if mate.life<=0.:continue
				var candidate=mate.pos+U*1.52
				var dist=p.distance_squared_to(candidate)
				if dist<closest:
					closest=dist
					focus_point=candidate
					prediction=Vector3.ZERO
			dest=focus_point-p
		var dir=Vector3(dest.x,0,dest.z).normalized()
		var gap=[9.,4.,13.,12.,14.][k]
		var v=dir*clampf((dest.length()-gap)*.5,-2.8,[3.55,6.1,2.8,2.4,4.2][k])+dir.cross(U)*sin(t*1.41)*[2.26,3.8,1.65,1.6,2.4][k]
		var alt=[2.5,1.82,4.14,5.6,.05][k]+sin(t*2.1)*.52
		if not e.sight:alt+=2.9
		if k!=4:
			for deck in arena.decks:
				if absf(p.x-deck.x)<3. and absf(p.z-deck.z)<5.4:
					alt=maxf(alt,4.55+e.radius)
					if p.y<4.2:v.x=-signf(p.x)*4.
		for other in enemies:
			if other==e:continue
			var sep=p-other.pos
			if sep.length()<e.radius+other.radius+1.:v+=sep.normalized()*3.
		for block in arena.blocks:
			var d=(p-block[0]).abs()-block[1]*.5
			if maxf(d.x,d.z)<e.radius+.52:alt=maxf(alt,block[1].y+e.radius+.36)
			if maxf(d.x,d.z)<e.radius and p.y<block[1].y+e.radius:
				if d.x>d.z:v.x=signf(p.x-block[0].x)*2.
				else:v.z=signf(p.z-block[0].z)*2.
		e.blind=0. if e.sight else e.get("blind",0.)+dt
		if e.blind>.36 and (k==4 or e.blind>2.):
			v=flank(e,p,dt,focus_point)
		elif e.sight:e.repath=0.
		v.y=0. if k==4 else clampf((alt-p.y)*4.,-4.,5.2)
		if k==4 and not e.sight and player.position.y>3. and absf(player.position.x)>17. and absf(p.x)>15.:
			v.x=-signf(p.x)*3.2
		var next=p+v*dt*(.3 if e.cd<.48 else 1.)
		if k!=4 or not arena.walk.is_point_solid(arena.cell(next)):p=next
		p.x=clampf(p.x,-20.,20.)
		p.z=clampf(p.z,-20.,20.)
		e.prev=e.pos
		e.pos=p
		if k==4:
			obj.rotation.y=lerp_angle(obj.rotation.y,atan2(-dest.x,-dest.z),minf(1.,dt*13.))
		elif dest.length()>.08:
			obj.look_at(cam.position,U,true)
			obj.rotate_object_local(Vector3.BACK,sin(t*1.8)*.16+e.hurt*2.)
		e.check-=dt
		if e.check<=0:
			e.sight=ray(p,focus_point).distance_to(focus_point)<.05
			e.check=.16
		e.cd-=dt
		if e.cd<.53 and not e.locked:
			if not e.sight:e.cd=.6;continue
			e.locked=true
			e.target=focus_point+prediction*.14-U*.3
			sound.play("warn",-.5)
		e.lamp.visible=e.locked
		if e.locked:e.lamp.scale=Vector3.ONE*(.36-e.cd*.45)
		if e.cd<=0:
			var aim=(e.target-p).normalized()
			for i in range(-2,3) if k==3 else (range(-1,2) if k==2 else [0]):
				projectile(p,aim.rotated(U,i*.146),k)
			e.cd=([2.46,1.97,2.83,1.48,1.15][k]+randf()*.51)*[1.22,1.,.83][int(opt.level)]/minf(tough,1.7)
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
	obj.scale=Vector3.ONE*(.35 if k<2 else (.43 if k<4 else .3))
	var v=dir*[11.5,10.,15.,13.,17.][k]*[.82,1.,1.19][int(opt.level)]
	balls.append({"obj":obj,"pos":p,"prev":p,"v":v,"damage":[12.,9.,15.,14.,8.][k],"ttl":5.})
func body_contact(point,feet):
	var delta=point-feet
	delta.y-=clampf(delta.y,.33,1.58)
	return delta.length_squared()<.53*.53
func update_balls(dt):
	for i in range(balls.size()-1,-1,-1):
		var b=balls[i]
		var o=b.obj
		var from=b.pos
		var next=from+b.v*dt
		var p=ray(from,next)
		b.prev=b.pos
		b.pos=p
		b.ttl-=dt
		var guard=null
		for ally in squad:
			if not ally.dead and ally.down<=0. and (p-(ally.pos+U*.95)).length()<.66:
				guard=ally
				break
		if net and is_host:
			for id in peers:
				var g=peers[id]
				if g.life<=0.:continue
				if body_contact(p,g.pos):
					if g.inv>0. or g.dodge>0.:
						b.ttl=0.
						break
					g.life=maxf(0.,g.life-b.damage*[.64,1.,1.32][int(opt.level)]*float(net_mode_data()["hurt"]))
					g.inv=HIT_GRACE
					g.safe=6. if is_extreme() else 4.8
					b.ttl=0.
					break
			if b.ttl<=0.:
				o.queue_free()
				balls.remove_at(i)
				continue
		if guard!=null:
			guard.hp-=b.damage*.8
			if guard.hp<=0.:
				guard.hp=0.
				guard.down=1.2
				guard.dead=true
				sound.play("hurt",-5.)
			o.queue_free()
			balls.remove_at(i)
			continue
		var contact=life>0. and body_contact(p,player.position)
		if contact and dash_t<=0 and hurt_t<.39-HIT_GRACE:
			var hit_scale=float(net_mode_data()["hurt"]) if net else 1.
			life=maxf(0,life-b.damage*[.64,1.,1.32][opt.level]*hit_scale)
			hurt_dir=atan2(-b.v.x,b.v.z)+yaw
			hurt_t=.39
			safe=6. if is_extreme() else 4.8
			chain=0.
			sound.play("hurt")
		if contact or b.ttl<=0 or p.distance_squared_to(next)>.00001:
			o.queue_free()
			balls.remove_at(i)
		elif Engine.get_physics_frames()%4==0:line(p,p-b.v*.036,.046,Color("ff682e"),.094)
func shoot():
	var w=wpn[mode]
	ammo[mode]-=1
	cooldown+=float(w["cd"])
	flash=.064
	kick+=float(w["kick"])*(1.-ads*.53)
	recoil=float(w["recoil"])*(1.-ads*.57)
	sound.play(str(w["shot"]))
	var a=cam.position
	var muzzle=gun.global_transform*Vector3(0,.026,-.695)
	var tint=w["col"]
	spark(muzzle,tint,.128,.062,Vector3.ZERO)
	for j in int(w["pel"]):
		shots+=1
		var dir=-cam.basis.z
		if int(w["pel"])>1 and j>0:
			var offset=Vector2.from_angle(j*2.4)*sqrt(j/9.)*(.142-.06*ads)
			dir=(dir+cam.basis.x*offset.x+cam.basis.y*offset.y).normalized()
		var target=ray(a,a+dir*90.)
		var dist=a.distance_to(target)
		var victim=null
		for e in enemies:
			if e.hp<=0.:continue
			var delta=e.pos-a
			var h=delta.dot(dir)
			var r=e.radius*e.radius-(delta.length_squared()-h*h)
			if r>0 and h>0 and h-sqrt(r)<dist:
				dist=maxf(.1,h-sqrt(r))
				victim=e
		var end=a+dir*dist
		if dist>1.3:line(muzzle,end,float(w["wd"]),tint,.062)
		if victim!=null:
			hits+=1
			hit_t=.115
			victim.hp-=float(w["dmg"])*power
			victim.hurt=.08
			if net and client:rpc_id(1,"hit_enemy",int(victim.eid),float(w["dmg"])*power)
			if victim.hp<=0:
				combo=mini(5,combo+1) if chain>0 else 1
				top_combo=maxi(top_combo,combo)
				chain=3.0
				score+=[100,125,225,1200,140][victim.kind]*combo
				opt.credits=int(opt.credits)+[3,4,7,45,5][victim.kind]
				kill_t=.31
				killed+=1
				for l in (36 if victim.kind==3 else 14):
					var v=Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1))
					spark(victim.obj.position,Color("ff6122") if l%2 else tint,randf_range(.065,.24),randf_range(.24,.56),v*7.)
				sound.play("kill")
				if not (net and client):
					victim.obj.queue_free()
					enemies.erase(victim)
			elif j==0:sound.play("hit")
		if dist<80:
			for k in (4 if int(w["pel"])==1 else 1):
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
	if fx.size()>=[48,80,128,168][opt.quality]:return
	var obj=orb(col)
	add_child(obj)
	obj.position=p
	obj.scale=Vector3.ONE*r
	fx.append({"obj":obj,"v":vel,"ttl":ttl,"time":ttl,"scale":obj.scale})
func line(a,b,r,col,ttl):
	if fx.size()>=[72,108,160,216][opt.quality]:return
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
func net_mode_data():
	return net_modes[clampi(int(net_mode),0,net_modes.size()-1)]
func net_mode_step(step):
	net_mode=posmod(int(net_mode)+int(step),net_modes.size())
	sound.play("tick",-4.)
func net_wave_table(w):
	match int(net_mode):
		1:return waves[mini(w+2,waves.size())-1]
		2:return blitz_wave(w)
		3:
			var boss=[3] if w%3==0 else [4,1]
			if w>=2:boss.append(2)
			return boss
		5:return [2,4,1,2,4,2]
		6:
			var hold=[1,1,2]
			if w>=3:hold.append(4)
			if w%4==0:hold.append(3)
			return hold
		7:return [4,4,2,4,1,2]
		8:return blitz_wave(w+3)
		9:return [0,1,0,1,0]
	return waves[mini(w,waves.size())-1]
func version_newer(a,b):
	var x=str(a).split(".")
	var y=str(b).split(".")
	for i in maxi(x.size(),y.size()):
		var p=str(x[i]).to_int() if i<x.size() else 0
		var q=str(y[i]).to_int() if i<y.size() else 0
		if p>q:return true
		if p<q:return false
	return false
func check_update(manual=false):
	if testing or update_state in ["checking","downloading"]:return
	update_state="checking"
	update_tag=""
	update_url=""
	if update_http==null:
		update_http=HTTPRequest.new()
		update_http.timeout=8.
		add_child(update_http)
		update_http.request_completed.connect(update_done)
	var err=update_http.request("https://api.github.com/repos/"+repo+"/releases/latest",["Accept: application/vnd.github+json"])
	if err!=OK:
		update_state="failed" if manual else "idle"
func update_done(result,code,headers,body):
	if update_state=="downloading":
		update_download_done(result,code)
		return
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200:
		update_state="idle"
		return
	var data=JSON.parse_string(body.get_string_from_utf8())
	if not (data is Dictionary) or not data.has("tag_name"):
		update_state="idle"
		return
	update_tag=str(data["tag_name"]).trim_prefix("v")
	update_url=""
	update_sha256=""
	if not version_newer(update_tag,version):
		update_state="uptodate"
		return
	var base="https://github.com/"+repo+"/releases/download/"+str(data.tag_name)+"/"
	if data.get("assets") is Array:
		for a in data["assets"]:
			if not a is Dictionary or a.get("name")!="NADIR.exe":continue
			if a.get("browser_download_url")!=base+"NADIR.exe":continue
			var digest=str(a.get("digest","")).to_lower()
			if digest.begins_with("sha256:") and digest.length()==71 and digest.substr(7).is_valid_hex_number(false):
				update_sha256=digest.substr(7)
				update_url=base+"NADIR.exe"
				break
	update_state="ready" if update_url!="" else "failed"
func start_update():
	if update_state!="ready" or update_url=="":return
	if OS.has_feature("editor") or testing or update_http==null or OS.get_name()!="Windows":
		update_state="failed"
		return
	update_state="downloading"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://update"))
	update_file="user://update/NADIR.exe"
	update_http.download_file=update_file
	var err=update_http.request(update_url)
	if err!=OK:
		update_http.download_file=""
		update_state="failed"
func update_download_done(result,code):
	update_http.download_file=""
	if result!=HTTPRequest.RESULT_SUCCESS or code!=200 or update_sha256=="" or FileAccess.get_sha256(update_file)!=update_sha256:
		update_state="failed"
		return
	apply_update()
func update_script(exe,fresh):
	var image=exe.get_file()
	var s="@echo off\r\n"
	s+="timeout /t 2 /nobreak >nul\r\n"
	s+=":wait\r\n"
	s+="tasklist /fi \"imagename eq "+image+"\" | find /i \""+image+"\" >nul\r\n"
	s+="if not errorlevel 1 (\r\n"
	s+="  timeout /t 1 /nobreak >nul\r\n"
	s+="  goto wait\r\n"
	s+=")\r\n"
	s+="copy /y \""+fresh+"\" \""+exe+"\" >nul\r\n"
	s+="if errorlevel 1 (\r\n"
	s+="  start \"\" \""+fresh+"\"\r\n"
	s+=") else (\r\n"
	s+="  start \"\" \""+exe+"\"\r\n"
	s+=")\r\n"
	s+="del \"%~f0\"\r\n"
	return s
func apply_update():
	var exe=OS.get_executable_path()
	var fresh=ProjectSettings.globalize_path(update_file)
	var bat=ProjectSettings.globalize_path("user://update/apply.bat")
	var f=FileAccess.open(bat,FileAccess.WRITE)
	if f==null:
		update_state="failed"
		return
	f.store_string(update_script(exe,fresh))
	f.close()
	if OS.create_process("cmd.exe",["/c",bat])==-1:
		update_state="failed"
		return
	shutdown()
func net_close():
	host_paused=false
	net_pulse=0.
	if net:mode=prior_mode
	if client:net_mode=session_mode
	pending=0.
	if net and multiplayer.multiplayer_peer is ENetMultiplayerPeer:
		var peer=multiplayer.multiplayer_peer as ENetMultiplayerPeer
		peer.close()
	multiplayer.multiplayer_peer=null
	for id in peers:peers[id].obj.queue_free()
	peers.clear()
	for o in net_orbs:o.queue_free()
	net_orbs.clear()
	net=false
	is_host=false
	client=false
	snap_t=0.
	remote_mode=-1
	remote_ready=false
func host_game():
	if net:return
	net_close()
	var peer=ENetMultiplayerPeer.new()
	if testing:peer.set_bind_ip("127.0.0.1")
	if peer.create_server(net_port,7)!=OK:
		hud.net_status="failed"
		sound.play("hurt",-10.)
		set_phase("net")
		return
	multiplayer.multiplayer_peer=peer
	if not multiplayer.peer_connected.is_connected(net_peer_join):multiplayer.peer_connected.connect(net_peer_join)
	if not multiplayer.peer_disconnected.is_connected(net_peer_leave):multiplayer.peer_disconnected.connect(net_peer_leave)
	net=true
	is_host=true
	client=false
	hud.net_status="hosting"
	start()
func join_game():
	if net:return
	net_close()
	hud.ip=hud.ip.strip_edges()
	if not can_join(hud.ip):
		hud.net_status="bad_ip"
		set_phase("net")
		return
	var peer=ENetMultiplayerPeer.new()
	if peer.create_client(hud.ip.strip_edges(),net_port)!=OK:
		hud.net_status="failed"
		sound.play("hurt",-10.)
		set_phase("net")
		return
	multiplayer.multiplayer_peer=peer
	if not multiplayer.connected_to_server.is_connected(net_is_online):multiplayer.connected_to_server.connect(net_is_online)
	if not multiplayer.connection_failed.is_connected(net_join_failed):multiplayer.connection_failed.connect(net_join_failed)
	if not multiplayer.server_disconnected.is_connected(net_server_lost):multiplayer.server_disconnected.connect(net_server_lost)
	net=true
	is_host=false
	client=true
	prior_mode=mode
	session_mode=net_mode
	remote_ready=false
	session_level=-1
	pending=CONNECT_TIMEOUT
	hud.net_status="connecting"
	set_phase("joining")
func net_is_online():
	if client and not remote_ready:hud.net_status="sync"
func net_join_failed():
	if client:cancel_join("failed")
func net_server_lost():
	if not client:return
	if phase in ["win","dead"]:
		net_close()
		return
	if remote_ready:
		net_close()
		menu()
		hud.net_status="lost"
		hud.alert_time=5.
	else:cancel_join("lost")
func net_peer_join(id):
	if not is_host:return
	if phase in ["win","dead"]:
		rpc_id(id,"net_end",phase=="win")
		return
	# Allocate an unoccupied walkable cell before the first snapshot.
	var spawn_at=Vector3(0,.02,14)
	var best=-INF
	for x in [-3,3,-6,6,-9,9,0]:
		for z in [14,17,11]:
			var point=arena.at_cell(arena.nearest(Vector3(x,0,z)),.02)
			var gap=point.distance_to(player.position)
			for other in peers.values():gap=minf(gap,point.distance_to(other.pos))
			var rank=minf(gap,3.)*10.-point.distance_to(Vector3(0,0,14))
			if rank>best:
				best=rank
				spawn_at=point
	net_ghost(id,spawn_at)
	sound.play("tick",-6.)
func net_peer_leave(id):
	if peers.has(id):
		peers[id].obj.queue_free()
		peers.erase(id)
func net_ghost(id,p):
	if int(id)==int(multiplayer.get_unique_id()):return
	if not peers.has(id):
		var obj=MeshInstance3D.new()
		obj.mesh=ally_mesh[0]
		add_child(obj)
		obj.position=p
		peers[id]={"obj":obj,"pos":p,"prev":p,"life":100.,"inv":0.,"safe":0.,"age":0.,"dodge":0.}
		return
	var g=peers[id]
	g.prev=g.obj.position
	g.age=0.
	g.pos=p
@rpc("authority","call_remote","reliable")
func award_wave(n):
	if n<=bonus_wave or (client and not remote_ready):return
	bonus_wave=n
	score+=n*250
	save()
func clear_actions():
	fire_request=false
	dash=false
	jump=false
	dash_t=0.
	player.velocity=Vector3.ZERO
func play_local(dt):
	last_pos=player.position
	movement(dt)
	cam.position=player.position+U*1.59
	cam.rotation=Vector3(pitch+kick,yaw,roll)
	if (fire_request or (not testing and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT))) and cooldown<=0 and reload_t<=0 and swap_t<=0:
		if ammo[mode]>0:shoot()
		else:reload_now()
	fire_request=false
	if ammo[mode]==0 and cooldown<=0:reload_now()
func net_client(dt):
	if not remote_ready:return
	if life>0.:play_local(dt)
	else:clear_actions()
	snap_t+=dt
	if snap_t>=SNAP_INTERVAL:
		snap_t-=SNAP_INTERVAL
		if multiplayer.multiplayer_peer!=null and multiplayer.multiplayer_peer.get_connection_status()==MultiplayerPeer.CONNECTION_CONNECTED:
			rpc_id(1,"push_state",[player.position.x,player.position.y,player.position.z,yaw,dash_t])
func send_snap():
	var es=[]
	for e in enemies:es.append([int(e.eid),int(e.kind),e.pos.x,e.pos.y,e.pos.z,float(e.hp),float(e.max)])
	var bs=[]
	for b in balls:bs.append([b.pos.x,b.pos.y,b.pos.z])
	var ps=[[1,player.position.x,player.position.y,player.position.z,yaw,life]]
	for id in peers:ps.append([int(id),peers[id].pos.x,peers[id].pos.y,peers[id].pos.z,peers[id].get("heading",0.),peers[id].life])
	rpc("snap",[es,bs,ps,[wave,total,left,net_mode,elapsed,run_seed,arena.sector,run_level,version,phase!="play"]])
func net_apply_players(players):
	var seen={}
	for row in players:
		var id=int(row[0])
		if id==int(multiplayer.get_unique_id()):
			if not remote_ready:
				player.position=Vector3(row[1],row[2],row[3])
				last_pos=player.position
			if life>float(row[5]):hurt_t=.39;sound.play("hurt")
			life=float(row[5])
			continue
		seen[id]=true
		net_ghost(id,Vector3(row[1],row[2],row[3]))
		peers[id].life=float(row[5])
		peers[id].heading=float(row[4])
	for id in peers.keys():
		if not seen.has(id):net_peer_leave(id)
func net_apply_balls(bs):
	while net_orbs.size()<bs.size():
		var o=orb(Color("ff3d08"))
		add_child(o)
		net_orbs.append(o)
	while net_orbs.size()>bs.size():
		var extra=net_orbs.pop_back()
		extra.queue_free()
	for i in bs.size():
		net_orbs[i].position=Vector3(bs[i][0],bs[i][1],bs[i][2])
func net_apply_enemies(rows):
	var seen={}
	for row in rows:
		var id=int(row[0])
		seen[id]=true
		var found=null
		for e in enemies:
			if int(e.eid)==id:
				found=e
				break
		var p=Vector3(row[2],row[3],row[4])
		if found==null:
			var kind=int(row[1])
			var obj=MeshInstance3D.new()
			obj.mesh=bots[kind]
			add_child(obj)
			obj.position=p
			var scale_f=[1.,.81,1.12,2.38,1.][kind]
			obj.scale=Vector3.ONE*scale_f
			var lamp=orb(Color("ff511e"))
			obj.add_child(lamp)
			lamp.position.z=.67
			lamp.visible=false
			enemies.append({"obj":obj,"pos":p,"prev":p,"kind":kind,"hp":float(row[5]),"max":float(row[6]),"seed":id*2.35,"radius":scale_f*.76,"cd":1.45,"hurt":0.,"lamp":lamp,"target":Vector3.ZERO,"locked":false,"sight":true,"check":0.,"eid":id})
		else:
			found.prev=found.prev.lerp(found.pos,clampf(snap_age/SNAP_INTERVAL,0.,1.))
			found.pos=p
			found.hp=float(row[5])
			found.max=float(row[6])
	for i in range(enemies.size()-1,-1,-1):
		if not seen.has(int(enemies[i].eid)):
			enemies[i].obj.queue_free()
			enemies.remove_at(i)
@rpc("authority","call_remote","unreliable_ordered")
func snap(d):
	if not (net and client):return
	if not remote_ready:
		if phase!="joining":return
		if d[3].size()<9 or d[3][8]!=version:
			cancel_join("version")
			return
		load_sector(clampi(int(d[3][6]),0,chapters-1))
		session_level=clampi(int(d[3][7]),0,2)
		net_mode=clampi(int(d[3][3]),0,net_modes.size()-1)
		snap_age=0.
		opt.last_ip=hud.ip
		hud.net_status="online"
		pending=0.
		start()
		sound.play("connect",-6.)
		save()
	net_apply_enemies(d[0])
	snap_age=0.
	net_apply_balls(d[1])
	net_apply_players(d[2])
	var meta=d[3]
	host_paused=meta.size()>9 and bool(meta[9])
	if host_paused:fire_request=false
	if remote_ready and wave!=int(meta[0]):
		ammo=clip.duplicate()
		reload_t=0.
		dash_cd=0.
		chain=0.
		combo=0
		notice="wave"
		notice_t=1.85
	wave=int(meta[0])
	total=int(meta[1])
	left=int(meta[2])
	elapsed=float(meta[4])
	if not remote_ready or remote_mode!=int(meta[3]):
		net_mode=int(meta[3])
		remote_mode=net_mode
		remote_ready=true
		match_slot()
		if focus_loss and not testing:set_phase("pause")
@rpc("any_peer","call_remote","unreliable_ordered")
func push_state(d):
	if not (net and is_host):return
	var id=multiplayer.get_remote_sender_id()
	if not d is Array or d.size()<3:return
	for value in d.slice(0,3):
		if not (value is float or value is int):return
	var pos=Vector3(d[0],d[1],d[2])
	if pos.is_finite() and absf(pos.x)<23 and absf(pos.z)<23 and pos.y>=-.2 and pos.y<20.:
		if not peers.has(id) or peers[id].life<=0.:return
		net_ghost(id,pos)
		if d.size()>4 and d[4] is float and is_finite(d[4]):
			peers[id].dodge=clampf(d[4],0.,DASH_SECONDS)
		if d.size()>3 and d[3] is float and is_finite(d[3]):peers[id].heading=d[3]
@rpc("any_peer","call_remote","reliable")
func hit_enemy(id,dmg):
	if not (net and is_host and phase=="play") or not id is int:return
	var sender=multiplayer.get_remote_sender_id()
	if not peers.has(sender) or peers[sender].life<=0.:return
	if not (dmg is int or dmg is float) or not is_finite(dmg) or dmg<=0.:return
	var allowed=false
	for w in wpn:
		if dmg==w.dmg:
			allowed=true
			break
	if not allowed or (session_slot()>=0 and dmg!=wpn[session_slot()].dmg):return
	for e in enemies:
		if int(e.eid)==int(id):
			e.hp-=float(dmg)
			e.hurt=.08
			if e.hp<=0:
				for l in 14:
					var v=Vector3(randf_range(-1,1),randf_range(-1,1),randf_range(-1,1))
					spark(e.pos,Color("ff6122") if l%2 else Color("9ff5ff"),randf_range(.065,.24),randf_range(.24,.56),v*7.)
				sound.play("kill",-2.)
				e.obj.queue_free()
				enemies.erase(e)
			break
@rpc("authority","call_remote","reliable")
func net_end(win):
	if not client:return
	if not remote_ready:cancel_join("failed");return
	finish(win)
	net_close()
func grab(title):
	await RenderingServer.frame_post_draw
	var pic=get_viewport().get_texture().get_image()
	pic.save_png("user://"+title+".png")
	print(title," ",pic.get_size()," ",OS.get_user_data_dir())
func check_run(dt):
	if frame==32 and bench:grab("menu")
	if frame==48 and (auto_test or bench):
		start()
		if bench:
			wave=4
			table=waves[3]
			total=waves.size()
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
	if test_timer>900.:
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
			life=100.
			var best=100.
			var focus=null
			for e in enemies:
				var p=e.pos
				var distance=p.distance_to(cam.position)
				if e.sight and distance<best:
					focus=e
					best=distance
			if focus!=null:
				var dir=(focus.pos-cam.position).normalized()
				pitch=asin(dir.y)-kick
				yaw=atan2(-dir.x,-dir.z)
				fire_request=true
		elif phase=="upgrade":
			print("CLEAR ",wave," after ",elapsed," sec, score ",score," life ",life)
			act("p"+str((wave-1)%3))
		elif phase=="win":
			var expected=0
			for t in waves:expected+=t.size()
			report(killed==expected and capacity==190 and power==1.75 and boost<1.65,"victory "+str(expected)+" enemies + all upgrades")
			print("COMPLETE ",elapsed," sec, score ",score," life ",life," shots ",shots)
			act("menu")
			report(phase=="menu" and enemies.is_empty() and balls.is_empty(),"return to menu")
			get_tree().quit()
		elif phase=="dead":
			report(false,"player died wave "+str(wave))
