extends SceneTree
# Run with -- --bench. No network request or access to the player's save.
var path="user://qa-"+str(OS.get_process_id())+"-"+str(Time.get_ticks_usec())+".cfg"
var failed=false
func _initialize():call_deferred("run")
func check(ok,label):
	if not ok:
		push_error("FAIL "+label)
		failed=true
func instance():
	var g=load("res://main.tscn").instantiate()
	g.profile_path=path
	root.add_child(g)
	g.bench=false
	return g
func run():
	if not OS.get_cmdline_user_args().has("--bench"):
		quit(1)
		return
	var cfg=ConfigFile.new()
	var legacy={"credits":150,"wpns":[1,1,1,0],"skins":[1,0,1,0],"skin":2,"best":[11,222,333]}
	for k in legacy:cfg.set_value("profil",k,legacy[k])
	if cfg.save(path)!=OK:quit(1);return
	var g=instance()
	check(g.opt.best[0]==legacy.best and g.opt.best.size()==4,"old scores")
	check(g.opt.wpns.size()==24 and g.opt.skins.size()==24 and g.opt.wpns[2]==1 and g.opt.skin==2,"migration")
	g.act("map_next")
	g.act("bw4")
	g.act("bw5")
	check(g.opt.credits==0 and g.opt.wpns[4]==1 and g.opt.wpns[5]==0,"credit limit")
	g.free()
	g=instance()
	check(g.opt.wpns[4]==1 and g.opt.credits==0 and g.opt.skin==2 and g.arena.sector==1,"purchase and map persisted")
	g.start()
	check(g.mode==4,"equipped slot")
	g.mode=0
	var event=InputEventKey.new()
	event.physical_keycode=KEY_5
	event.pressed=true
	g.handle_input(event)
	check(g.mode==4 and g.wpn[g.mode].name=="LANCE","slot 5")
	for i in g.wpn.size():
		var w=g.wpn[i]
		check(g.clip[i]==w.clip and g.ammo[i]==w.clip and w.kick>0. and g.sound.bank.get(w.shot)!=null,w.name)
	var ally=g.squad[0]
	ally.hp=1.
	g.projectile(ally.pos+Vector3.UP,Vector3.FORWARD,0)
	g.update_balls(.001)
	for i in 150:g.update_squad(.011)
	check(ally.dead and ally.down==0. and ally.hp==0.,"downed ally")
	g.score=456
	g.finish(false)
	g.free()
	g=instance()
	check(g.opt.best[0]==[11,456,333] and g.opt.best[1]==[0,0,0],"score saved by difficulty")
	var digest="a".repeat(64)
	for row in [["1.2.0","NADIR.exe","uptodate"],["1.5.0","NADIR.exe","uptodate"],["1.5.1","NADIR-Setup-1.5.1.exe","failed"],["1.5.1","NADIR.exe","ready"],["1.10.0","NADIR.exe","ready"]]:
		var tag="v"+row[0]
		var asset={"name":row[1],"digest":"sha256:"+digest,"browser_download_url":"https://github.com/"+g.repo+"/releases/download/"+tag+"/"+row[1]}
		var data={"tag_name":tag,"assets":[asset]}
		g.update_done(0,200,[],JSON.stringify(data).to_utf8_buffer())
		check(g.update_state==row[2],"release "+tag+" "+row[1])
		asset.digest=""
		g.update_done(0,200,[],JSON.stringify(data).to_utf8_buffer())
		check(g.update_state!="ready","missing checksum")
	g.free()
	check(FileAccess.file_exists(path+".bak"),"backup")
	for suffix in ["",".bak"]:DirAccess.remove_absolute(ProjectSettings.globalize_path(path+suffix))
	if not failed:print("PASS legacy profile, purchase, key 5, 24 item definitions, ally, scores, release metadata")
	quit(1 if failed else 0)
