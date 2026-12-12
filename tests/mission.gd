extends SceneTree
var failed=false
func _initialize():call_deferred("run")
func check(ok,label):
	if not ok:
		failed=true
		push_error("FAIL "+label)
func run():
	if not OS.get_cmdline_user_args().has("--bench"):
		quit(1)
		return
	var g=load("res://main.tscn").instantiate()
	root.add_child(g)
	g.bench=false
	g.set_physics_process(false)
	g.start()
	await physics_frame
	g.spawn(0)
	var unit=g.squad[0]
	g.squad[1].cd=100.
	var foe=g.enemies[0]
	var origin=unit.pos+Vector3.UP*1.32
	foe.pos=origin+Vector3(0,2,-4)
	foe.obj.position=foe.pos
	unit.cd=0.
	g.update_squad(0.)
	check(foe.hp==60.,"visible ally contribution")
	# Place an opaque collider halfway along exactly the same line.
	var wall=StaticBody3D.new()
	var shape=CollisionShape3D.new()
	shape.shape=BoxShape3D.new()
	wall.add_child(shape)
	g.add_child(wall)
	wall.position=origin.lerp(foe.pos,.5)
	for i in 3:await physics_frame
	unit.cd=0.
	g.update_squad(0.)
	check(foe.hp==60.,"opaque cover")
	wall.queue_free()
	for i in 3:await physics_frame
	foe.hp=1.
	unit.cd=0.
	g.update_squad(0.)
	check(g.enemies.is_empty() and g.score==0 and g.opt.credits==0 and g.killed==1,"ally accounting")
	g.update_heat(6.)
	check(g.life==76. and g.heat_stage==1,"heat")
	g.player.position.x+=3.
	g.update_heat(.01)
	check(g.heat_stage==0 and g.heat_time<.02,"movement")
	g.opt.gamemode=2
	g.opt.unlock=10
	g.opt.chapter=5
	g.start()
	g.player.position=g.beacon_at
	g.update_mission(2.)
	check(g.objective=="h" and g.objective_time==2. and not g.beacon_on,"capture in combat")
	g.player.position.x+=3.
	g.update_mission(2.)
	check(g.objective_time==2.,"progress preserved")
	g.player.position=g.beacon_at
	g.update_mission(2.)
	check(g.zone==0,"cannot bypass combat")
	g.left=0
	g.update_mission(.01)
	g.update_mission(.01)
	check(g.zone==1,"capture complete")
	for fast in [true,false]:
		g.opt.chapter=6
		g.start()
		var before=g.opt.credits
		g.left=0
		g.update_mission(.01)
		g.player.position=g.beacon_at
		g.update_mission(1. if fast else 10.)
		check(g.zone==1 and g.opt.credits-before==(40 if fast else 0),"optional sprint")
	g.opt.gamemode=0
	g.start()
	var credits=g.opt.credits
	g.finish(true)
	g.finish(true)
	check(g.opt.credits-credits==300,"single completion reward")
	if not failed:print("PASS ally visibility, cover, rewards, heat, capture, sprint, completion")
	quit(1 if failed else 0)
