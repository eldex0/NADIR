extends SceneTree
# Automated route check. Keep health high so the run measures progression, not difficulty.
var g
var zones=0
var modules=0
var stops=0
var seen={}
var ticks=0
var route=[]
var zone_key=""
var index=0
func _initialize():call_deferred("run")
func fail(label):
	push_error("FAIL "+label+" "+str([g.opt.chapter,g.zone,g.wave,g.phase,g.player.position,g.left,g.enemies.size()]))
	for e in g.enemies:print("remaining ",e.kind," ",e.pos," visible ",e.sight)
	quit(1)
func run():
	if not OS.get_cmdline_user_args().has("--bench"):
		quit(1)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.bench=false
	g.opt.gamemode=2
	g.opt.unlock=1
	g.opt.chapter=1
	g.act("play")
	while true:
		await physics_frame
		ticks+=1
		if ticks>120000:fail("timeout");return
		g.life=100.
		g.test_move=Vector3.ZERO
		if g.phase=="brief":
			g.act("play")
			if g.phase!="play":fail("briefing start");return
			if g.arena.sector!=int(g.opt.chapter)-1:fail("chapter map");return
			for target in g.chapter_data().zones:
				if g.arena.walk.is_point_solid(g.arena.cell(target.at)):fail("blocked beacon "+str(target.at));return
			continue
		if g.phase=="win":
			print("CHAPTER ",g.opt.chapter," complete. Unlocked ",g.opt.unlock," after ",ticks," ticks")
			if g.opt.unlock!=mini(10,g.opt.chapter+1):fail("unlock");return
			if g.opt.chapter==10:
				print("MISSION ",stops," stops ",seen)
				if zones!=29 or stops!=36 or seen.size()!=5:fail("zone count");return
				g.menu()
				g.opt.gamemode=1
				g.start()
			else:g.act("next")
			continue
		if g.phase=="upgrade":
			modules+=1
			if g.wave!=5*modules:fail("Blitz cadence");return
			if modules==2:
				print("PASS 10 chapters, 29 zones, 36 stops, Blitz modules at 5 and 10")
				quit()
				return
			g.act("p0")
			continue
		if g.phase!="play":fail("unexpected phase");return
		if g.beacon_on:
			if g.guidance.is_empty():fail("missing guidance");return
			var key=str([g.opt.chapter,g.zone,g.objective_leg])
			if key!=zone_key:
				zone_key=key
				if g.objective_leg==0:zones+=1
				stops+=1
				seen[g.objective]=true
				route=g.arena.walk.get_id_path(g.arena.nearest(g.player.position),g.arena.nearest(g.beacon_at))
				index=0
				if route.is_empty():fail("unreachable");return
			while index<route.size() and g.player.position.distance_to(g.arena.at_cell(route[index],0))<.32:index+=1
			var target=g.arena.at_cell(route[index],0.) if index<route.size() else g.beacon_at
			var diff=target-g.player.position
			diff.y=0.
			g.test_move=diff.normalized()*.76
			continue
		var focus=null
		var best=100.
		for e in g.enemies:
			if e.kind==4 and (absf(e.pos.y-g.HUMAN_CENTER)>.01 or g.arena.walk.is_point_solid(g.arena.cell(e.pos))):
				fail("ground placement");return
			var length=e.pos.distance_to(g.cam.position)
			if e.sight and length<best:
				focus=e
				best=length
		if focus!=null:
			var dir=(focus.pos-g.cam.position).normalized()
			g.pitch=asin(dir.y)-g.kick
			g.yaw=atan2(-dir.x,-dir.z)
			g.fire_request=true

