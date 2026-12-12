extends SceneTree
# Real-time loopback: no server. Never load the user's profile.
var g
func _initialize():call_deferred("run")
func run():
	if not OS.get_cmdline_user_args().has("--bench"):
		quit(1)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.bench=false
	g.opt.gamemode=3
	g.act("play")
	g.net_port=36000+OS.get_process_id()%1000
	g.hud.ip="127.0.0.1"
	g.join_game()
	var t=Time.get_ticks_msec()
	while g.phase=="joining" and Time.get_ticks_msec()-t<11000:
		await process_frame
	var duration=Time.get_ticks_msec()-t
	if g.phase!="net" or g.net or not g.enemies.is_empty() or g.hud.net_status not in ["failed","lost","timeout"]:
		push_error("FAIL offline join "+str([g.phase,g.net,g.hud.net_status]))
		quit(1)
		return
	print("PASS offline ",g.hud.net_status," after ",duration," ms")
	g.shutdown()

