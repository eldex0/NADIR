extends SceneTree
var g
func _initialize():call_deferred("go")
func go():
	if not OS.get_cmdline_user_args().has("--bench"):quit(1);return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.bench=false
	g.auto_test=false
	g.set_process(false)
	g.set_physics_process(false)
	g._process(.03)
	g.menu()
	g.hud.visible=false
	await process_frame
	await g.grab("backdrop")
	g.hud.visible=true
	var screens=0
	for code in g.hud.locales:
		g.act("languages")
		g.act("locale_"+code)
		assert(g.phase=="menu" and g.opt.lang==code)
		for state in ["stats","atlas","joining","comfort","menu","languages","pause","opts","upgrade","win","dead","play","shop","net","brief"]:
			if state=="brief":
				g.opt.gamemode=2
				g.opt.unlock=10
				g.opt.chapter=1+screens/15%10
				g.brief()
			g.hud.settings_page=1 if state=="comfort" else 0
			g.pending=6.
			g.set_phase("opts" if state=="comfort" else state)
			g.hud.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			screens+=1
			if (code+"-"+state) in ["fr-stats","fr-atlas","fr-joining","fr-comfort","fr-brief","fr-languages","ja-menu","uk-upgrade","ko-pause","de-opts","zh-win","fr-menu","fr-shop","fr-net"]:
				await g.grab(code+"-"+state)
			if state=="atlas":
				assert(g.hud.previews.size()==10 and not g.hud.previews.has(null))
			if state=="brief":
				var click=InputEventMouseButton.new()
				click.button_index=MOUSE_BUTTON_LEFT
				click.pressed=true
				click.position=Vector2(g.hud.cx-425,g.hud.cy+340)
				g.handle_input(click)
				if g.phase!="play":push_error("FAIL briefing click "+code);quit(1);return
				g.opt.gamemode=0
		g.menu()
	print("QA ",screens," screens, ",g.hud.locales.size()," languages")
	g.shutdown()
