extends SceneTree
func _initialize():call_deferred("run")
func run():
	if not OS.get_cmdline_user_args().has("--bench"):quit(1);return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.bench=false
	g.opt.gamemode=2
	g.opt.chapter=6
	g.opt.unlock=6
	g.opt.fps=false
	g.opt.tips=false
	g.hud.select_language("fr")
	g.brief()
	await process_frame
	await g.grab("final-brief")
	g.act("play")
	g.next_spawn=150.
	g.player.position=g.arena.lifts[1]-Vector3.BACK*2.
	g.yaw=PI
	g.pitch=.19
	for i in 45:await physics_frame
	g.notice_t=0.
	await g.grab("final-lift")
	g.player.position=g.arena.decks[1]+Vector3.UP*.1
	g.yaw=PI*.5
	g.pitch=-.18
	for i in 50:await physics_frame
	g.overview=true
	await process_frame
	await g.grab("final-plan")
	g.overview=false
	g.menu()
	g.open_atlas()
	await process_frame
	await g.grab("final-gallery")
	g.pick_map(1)
	if g.phase!="menu" or g.arena.sector!=1:push_error("FAIL atlas");quit(1);return
	g.act("play")
	g.act("play")
	g.next_spawn=100.
	var mate=g.squad[0]
	mate.pos=Vector3(0,0,10)
	mate.prev=mate.pos
	mate.obj.position=mate.pos
	mate.obj.rotation.y=PI
	g.yaw=0.
	g.pitch=-.17
	for i in 10:await physics_frame
	g.notice_t=0.
	await g.grab("final-ally")
	print("PASS gallery, chapter change, map overlays")
	g.shutdown()

