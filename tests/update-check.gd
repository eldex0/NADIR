extends SceneTree
var g
func _initialize():call_deferred("go")
func go():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.bench=false
	g.auto_test=false
	await process_frame
	print("NEWER 1.2.1>1.2.0 ",g.version_newer("1.2.1","1.2.0"))
	print("NEWER 1.2.0>1.2.0 ",g.version_newer("1.2.0","1.2.0"))
	print("NEWER 1.10.0>1.9.9 ",g.version_newer("1.10.0","1.9.9"))
	print("NEWER 1.1.0>1.2.0 ",g.version_newer("1.1.0","1.2.0"))
	print("BAT\n",g.update_script("C:\\Users\\me\\AppData\\Local\\Programs\\NADIR\\NADIR.exe","C:\\Users\\me\\AppData\\Roaming\\Godot\\app_userdata\\NADIR\\update\\NADIR.exe"))
	g.check_update(true)
	for i in 300:
		await process_frame
	print("UPDATE state ",g.update_state," tag ",g.update_tag," url ",g.update_url)
	g.update_state="ready"
	g.update_tag="9.9.9"
	g.hud.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	await g.grab("update-menu")
	g.shutdown()
