extends SceneTree
var g
func _initialize():call_deferred("go")
func go():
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
		for state in ["menu","languages","pause","opts","upgrade","win","dead","play"]:
			g.set_phase(state)
			g.hud.queue_redraw()
			await process_frame
			await RenderingServer.frame_post_draw
			screens+=1
			if (code+"-"+state) in ["fr-languages","ja-menu","uk-upgrade","ko-pause","de-opts","zh-win","fr-menu"]:
				await g.grab(code+"-"+state)
		g.menu()
	print("QA ",screens," screens, ",g.hud.locales.size()," languages")
	g.shutdown()

