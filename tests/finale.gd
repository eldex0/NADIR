extends SceneTree
var g
var failed=false
func _initialize():call_deferred("run")
func check(ok,label):
	if not ok:
		failed=true
		push_error("FAIL "+label+" "+str([g.arena.sector,g.player.position,g.phase]))
func run():
	if not OS.get_cmdline_user_args().has("--bench"):
		quit(1)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.bench=false
	g.opt.gamemode=3
	g.hud.ip="999.22.1.1"
	g.join_game()
	check(not g.net and g.phase=="net" and g.hud.net_status=="bad_ip","IP")
	g.hud.ip="127.0.0.1"
	g.net_port=34000+OS.get_process_id()%1000
	g.join_game()
	check(g.phase=="joining" and g.enemies.is_empty(),"no phantom match")
	g.act("net_cancel")
	check(not g.net and g.phase=="net","cancel")
	g.join_game()
	g.network_clock(8.1)
	check(not g.net and g.phase=="net" and g.hud.net_status=="timeout","timeout")
	g.opt.gamemode=2
	g.opt.unlock=10
	g.opt.level=2
	for i in 10:
		g.opt.chapter=i+1
		g.brief()
		g.act("play")
		g.next_spawn=100.
		check(g.healing()==3. and g.reload_t==0.,"difficulty and reset")
		var before=g.opt.credits
		for j in 2:
			g.player.position=g.arena.lifts[j]+Vector3.UP*.04
			g.player.velocity=Vector3.ZERO
			g.pad_cooldown=0.
			for k in 6:await physics_frame
			check(g.nearby_lift()==j,"pad "+str(j))
			g.jump=true
			for k in 118:await physics_frame
			check(g.player.is_on_floor() and absf(g.player.position.y-3.35)<.08,"deck "+str(j))
		check(g.has_shard(i) and g.opt.credits==before+(250 if i==9 else 75),"reward")
		g.start()
		check(g.shard==null,"no duplicate")
		var a=g.squad[0]
		a.dead=true
		a.hp=0.
		a.pos=g.player.position+Vector3.RIGHT
		g.squad_support(.9,true)
		check(a.dead,"partial rescue")
		g.squad_support(.35,true)
		check(not a.dead and a.hp>0 and g.rescue_used,"rescue")
		g.score=i+100
		g.finish(true)
		check(g.best_map()==g.score and g.map_record,"score")
		g.menu()
		print("Checked ",i+1," / 10")
	check(g.shard_count()==10 and g.opt.cleared==1023,"completion")
	print("FAIL finale" if failed else "PASS 20 jumps, 10 fragments, rescue, records, network waiting, cancellation and timeout")
	quit(1 if failed else 0)

