extends SceneTree
# Keep three separate scene trees and ENet peers inside one headless process.
var games=[]
var failed=false
func _initialize():call_deferred("run")
func check(value,label):
	if not value:
		failed=true
		push_error("FAIL "+label)
func wait_for(predicate):
	for i in 270:
		if predicate.call():return true
		await physics_frame
	return false
func run():
	if not OS.get_cmdline_user_args().has("--bench"):
		push_error("Pass -- --bench to isolate the profile.")
		quit(1)
		return
	for i in 3:
		var view=SubViewport.new()
		view.name="Seat"+str(i)
		view.own_world_3d=true
		root.add_child(view)
		set_multiplayer(SceneMultiplayer.new(),view.get_path())
		var g=load("res://main.tscn").instantiate()
		view.add_child(g)
		g.bench=false
		g.opt.gamemode=3
		g.hud.ip="127.0.0.1"
		g.net_port=27870+OS.get_process_id()%1000
		games.append(g)
	var host=games[0]
	var a=games[1]
	var b=games[2]
	for m in 10:
		host.opt.sector=m
		a.opt.sector=(m+1)%10
		host.opt.level=2
		host.net_mode=m
		a.net_mode=posmod(m+1,10)
		b.net_mode=0
		host.host_game()
		if not host.is_host:
			check(false,"host")
			break
		a.join_game()
		check(a.phase=="joining" and not a.remote_ready,"waiting")
		var online=await wait_for(func():return a.remote_ready and host.peers.size()==1 and a.enemies.size()>0)
		if not online:
			check(false,"join "+str([m,a.phase,a.hud.net_status,host.peers.size(),a.enemies.size()]))
			break
		host.next_spawn=100.
		check(a.player.position.distance_to(host.player.position)>2.,"distinct spawn")
		if m==0:
			host.set_phase("pause")
			check(await wait_for(func():return a.host_paused),"host pause")
			host.set_phase("play")
			check(await wait_for(func():return not a.host_paused),"host resume")
			var guest=host.peers.values()[0]
			a.dash=true
			host.dash=true
			for i in 7:await physics_frame
			check(guest.dodge>0. and host.dash_t>0.,"synchronized dash")
			for point in [guest.pos,host.player.position]:
				host.projectile(point+Vector3.UP*.95,Vector3.UP,0)
				host.update_balls(.001)
			check(host.life==100. and guest.life==100. and host.balls.is_empty(),"dash protection")
			host.clear_objects()
			host.left=1
			host.life=0.
			for i in 20:await physics_frame
			check(host.phase=="play" and host.life==0. and a.net and a.life>0.,"host waits")
			a.ammo[0]=1
			host.left=0
			host.end_t=-1.
			check(await wait_for(func():return a.wave==2 and a.enemies.size()>0),"wave sync")
			check(a.ammo[0]==a.clip[0],"wave refill")
			check(host.life>=60. and host.score==250 and a.score==250,"host return and equal bonus")
			guest.life=0.
			check(await wait_for(func():return a.life<=0.),"guest waits")
			check(a.net and a.phase=="play" and host.life>0.,"still connected")
			host.clear_objects()
			host.left=0
			host.end_t=-1.
			check(await wait_for(func():return a.wave==3 and a.life>=60.),"guest return")
			check(host.score==750 and a.score==750,"second bonus")
			host.next_spawn=100.
		b.join_game()
		check(await wait_for(func():return host.peers.size()==2 and a.peers.size()==2 and b.peers.size()==2 and b.enemies.size()==host.enemies.size()),"late join")
		check(b.score==0,"no retroactive bonus")
		for g in games:
			check(g.arena.sector==m and g.run_level==2,"map and level sync")
			check(g.arena.blocks==host.arena.blocks,"collision sync")
			check(g.net_mode==m and g.wave==host.wave and g.left==host.left and g.total==host.total,"session state "+str([m,g.net_mode,g.wave,g.left,host.left]))
			check(g.squad.is_empty() and g.phase=="play","no squad")
			if m==5:
				g.swap()
				check(g.mode==2 and g.opt.wpns[2]==0,"temporary loadout")
			if m==3:check(g.net_wave_table(3).has(3) and not g.net_wave_table(2).has(3),"boss schedule")
		var before=a.power
		a.act("p0")
		check(a.power==before and a.wave==host.wave,"no modules")
		if m==9:
			host.projectile(host.player.position+Vector3.UP,Vector3.UP,0)
			host.update_balls(.001)
			check(host.life==100.,"training")
		b.menu()
		check(await wait_for(func():return host.peers.size()==1 and a.peers.size()==1),"remove player")
		if m==0:
			host.life=0.
			host.peers.values()[0].life=0.
			check(await wait_for(func():return a.phase=="dead" and not a.net),"team defeat")
			check(host.phase=="dead" and host.opt.losses==1 and a.opt.losses==1,"one loss each")
		elif m==8:
			host.menu()
			check(await wait_for(func():return a.phase=="menu" and not a.net),"host exit")
		else:
			host.finish(true)
			check(await wait_for(func():return a.phase=="win" and not a.net),"summary")
		for g in games:
			g.menu()
			check(g.mode==0 and g.opt.wpns[2]==0,"restore profile")
		check(a.net_mode==posmod(m+1,10) and a.opt.level==1,"client preferences")
		await physics_frame
		print("MODE ",m," ",host.net_mode_data().n," ", "FAIL" if failed else "OK")
		if failed:break
	for g in games:
		g.net_close()
		g.sound.silence()
	print("FAIL sessions" if failed else "PASS 10 modes, 3 ENet peers, spawn, dash, bonus, wave returns, team defeat, join, departure and summary")
	quit(1 if failed else 0)
