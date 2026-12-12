extends SceneTree
# Geometry, route and menu checks. Use -- --bench to keep the player's profile isolated.
var g
var failed=false
var layouts=[]
func _initialize():call_deferred("run")
func check(ok,label):
	if not ok:
		failed=true
		push_error("FAIL "+str(g.arena.sector+1)+" "+label)
func run():
	if not OS.get_cmdline_user_args().has("--bench"):quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.bench=false
	g.set_physics_process(false)
	var capture=DisplayServer.get_name()!="headless"
	var gallery=Image.create_empty(1292,1812,false,Image.FORMAT_RGB8) if capture else null
	if capture:gallery.fill(Color("0b1321"))
	for i in 10:
		if i>0:g.act("map_next")
		var a=g.arena
		check(a.sector==i,"map selector")
		check(not layouts.has(a.blocks),"duplicate layout")
		layouts.append(a.blocks.duplicate())
		var start=a.cell(Vector3(0,0,14))
		check(not a.walk.is_point_solid(start),"spawn")
		for zone in g.story[i].zones:
			var dest=a.cell(zone.at)
			check(not a.walk.get_id_path(start,dest).is_empty(),"route "+str(zone.at))
			start=dest
		print("MAP ",i+1," obstacles ",a.blocks.size())
		if capture:
			g.mascot.visible=false
			g.hud.visible=false
			g.cam.position=Vector3(0,2.1,14)
			g.cam.rotation=Vector3(.1,0,0)
			g.cam.fov=75.
			for k in 5:await process_frame
			await g.grab("sector-%02d"%(i+1))
			var plate=ColorRect.new()
			plate.position=Vector2(50,913)
			plate.size=Vector2(610,124)
			plate.color=Color("08131eec")
			g.add_child(plate)
			var tag=Label.new()
			tag.add_theme_font_override("font",g.hud.title)
			tag.add_theme_font_size_override("font_size",49)
			tag.text="%02d   /   "%(i+1)+g.hud.cap("t"+str(i+1))
			tag.position=Vector2(44,29)
			plate.add_child(tag)
			var bar=ColorRect.new()
			bar.size=Vector2(12,124)
			bar.color=g.hud.accent
			plate.add_child(bar)
			await process_frame
			await RenderingServer.frame_post_draw
			var pic=root.get_texture().get_image()
			pic.resize(640,360,Image.INTERPOLATE_LANCZOS)
			pic.convert(Image.FORMAT_RGB8)
			gallery.blit_rect(pic,Rect2i(0,0,640,360),Vector2i(i%2*652,i/2*363))
			plate.free()
			g.hud.visible=true
			g.menu()
			if i in [1,5,6,9]:
				await g.grab("select-%02d"%(i+1))
				g.opt.gamemode=2
				g.opt.unlock=10
				g.opt.chapter=i+1
				g.brief()
				await process_frame
				await g.grab("brief-%02d"%(i+1))
				g.opt.gamemode=0
				g.menu()
	if capture:gallery.save_jpg("user://NADIR-Cartes.jpg",.95)
	g.act("map_next")
	check(g.arena.sector==0,"wrap")
	g.act("map_prev")
	check(g.arena.sector==9,"previous")
	g.opt.gamemode=2
	g.opt.chapter=3
	g.brief()
	check(g.arena.sector==2,"story override")
	g.opt.gamemode=1
	g.menu()
	check(g.arena.sector==9,"preference restore")
	for i in 10:
		g.act("map_next")
		g.act("play")
		check(g.arena.sector==i and g.phase=="play" and g.total==0,"Blitz start")
		g.menu()
	if capture:
		g.opt.fps=false
		g.opt.gamemode=2
		g.opt.chapter=7
		g.brief()
		g.act("play")
		g.elapsed=12.
		g.notice_t=0.
		g.wave=1
		g.spawn(0)
		g.spawn(1)
		g.left=0
		g.cam.position=g.player.position+Vector3.UP*1.6
		g.view(.016)
		for i in 6:await process_frame
		await g.grab("archives-combat")
		g.clear_objects()
		g.story_clear()
		g.notice_t=0.
		await process_frame
		await g.grab("archives-route")
		check(g.beacon_on and not g.guidance.is_empty(),"radar path")
	print("FAIL maps" if failed else "PASS 10 distinct maps, 29 destinations, sector selection")
	quit(1 if failed else 0)

