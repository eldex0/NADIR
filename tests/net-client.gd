extends SceneTree
var g
func _initialize():call_deferred("go")
func go():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.bench=false
	g.auto_test=false
	g.testing=true
	await process_frame
	g.opt.gamemode=3
	g.hud.ip="127.0.0.1"
	g.join_game()
	await process_frame
	print("CLIENT net ",g.net," client ",g.client," phase ",g.phase)
	for i in 900:
		g.life=100.
		if i>200 and i<520:
			var focus=null
			var best=100000.
			for e in g.enemies:
				var d=e.pos.distance_to(g.cam.position)
				if d<best:
					best=d
					focus=e
			if focus!=null:
				var dir=(focus.pos-g.cam.position).normalized()
				g.pitch=asin(dir.y)-g.kick
				g.yaw=atan2(-dir.x,-dir.z)
				g.fire_request=true
		await physics_frame
		if i in [120,300,600,840]:
			print("CLIENT t",i," status ",g.hud.net_status," phase ",g.phase," enemies ",g.enemies.size()," wave ",g.wave," total ",g.total," peers ",g.peers.size()," life ",g.life," client ",g.client," net ",g.net," api ",g.multiplayer.get_peers()," conn ",g.multiplayer.multiplayer_peer.get_connection_status() if g.multiplayer.multiplayer_peer else -1)
	print("CLIENT end status ",g.hud.net_status," enemies ",g.enemies.size()," wave ",g.wave)
	g.net_close()
	quit()
