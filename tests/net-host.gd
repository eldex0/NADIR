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
	g.net_mode=0
	g.host_game()
	await process_frame
	print("HOST net ",g.net," host ",g.is_host," phase ",g.phase)
	g.capacity=1000.
	for i in 2400:
		g.life=1000.
		await physics_frame
		if i in [300,600,900,1200]:print("HOST t",i," enemies ",g.enemies.size()," peers ",g.peers.size()," wave ",g.wave," api ",g.multiplayer.get_peers())
	print("HOST wave ",g.wave," enemies ",g.enemies.size()," peers ",g.peers.size()," life ",g.life," total ",g.total)
	g.net_close()
	quit()
