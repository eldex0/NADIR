extends Control
const title=preload("res://fonts/tomorrow_Tomorrow-BlackItalic.ttf")
const bold=preload("res://fonts/barlow_Barlow-ExtraBoldItalic.ttf")
const body=preload("res://fonts/barlow_Barlow-SemiBold.ttf")
const mono=preload("res://fonts/ibmplexmono_IBMPlexMono-Medium.ttf")
const ink=Color("09111d")
const panel=Color("0c1726e6")
const paper=Color("f4f7f8")
const fog=Color("b1c2d2")
const linecol=Color("72859d80")
const accent=Color("ff552e")
const cyan=Color("6ff5ff")
const amber=Color("ffc159")
var g
var buttons=[]
var hover=-1
var mouse
var W=1920.
var H=1080.
var cx=960.
var cy=540.
var mid=Vector2(960,540)
var overlay
var locales={}
var lex={}
var cyr=preload("res://fonts/NadirUI.ttf")
var ja=preload("res://fonts/NadirUIJP.ttf")
var zh=preload("res://fonts/NadirUISC.ttf")
var ko=preload("res://fonts/NadirUIKR.ttf")
func loc(key):
	return lex[key]
func cap(key):
	var value=loc(key)
	if g.opt.lang=="tr":value=value.replace("i","İ")
	return value.to_upper()
func select_language(code):
	if not locales.has(code):code="en"
	g.opt.lang=code
	lex=locales[code]
	var fonts:Array[Font]=[cyr,ja,zh,ko]
	if code=="zh":fonts=[cyr,zh,ja,ko]
	for font in [title,bold,body,mono]:font.fallbacks=fonts
func language_screen():
	cut(cx-690,cy-464,1380,928,panel,30)
	stripe(cx-620,cy-380)
	txt(cx-560,cy-347,cap("language"),53,paper,title)
	for i in locales.size():
		var code=locales.keys()[i]
		var x=cx-619+(i%3)*419
		var y=cy-282+floori(i/3.)*84
		var rect=Rect2(x,y,398,70)
		buttons.append([rect,"locale_"+code])
		var sel=rect.has_point(mouse)
		var active=code==g.opt.lang
		cut(x,y,398,70,paper if sel else (accent if active else Color("203349")))
		txt(x+24,y+44,code.to_upper(),21,ink if sel else (paper if active else cyan),mono)
		txt(x+84,y+45,locales[code].name,27,ink if sel else paper,body,0,false,284)
	button(cx-619,cy+339,370,70,"return_language",cap("back"),true)
func _ready():
	var rows=FileAccess.get_file_as_string("res://locales.txt").strip_edges().split("\n")
	var fields=rows[0].strip_edges().split("|")
	for i in range(1,rows.size()):
		var cols=rows[i].strip_edges().split("|")
		var entry={}
		for j in fields.size():entry[fields[j]]=cols[j]
		locales[entry.code]=entry
	select_language(g.opt.lang)
	mouse_filter=MOUSE_FILTER_IGNORE
	overlay=ColorRect.new()
	overlay.mouse_filter=MOUSE_FILTER_IGNORE
	overlay.material=ShaderMaterial.new()
	overlay.material.shader=preload("res://shade.gdshader")
	overlay.show_behind_parent=true
	add_child(overlay)
func at(p):
	for b in buttons:
		if b[0].has_point(p):return b[1]
	return ""
func txt(x,y,s,sz,col=paper,font=body,align=0,shadow=false,max_width=0):
	if max_width>0:
		var natural=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
		if natural>max_width:sz=maxi(12,floori(sz*max_width/natural))
	var width=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x if align!=0 else 0
	var p=Vector2(roundf(x-width*align),roundf(y))
	if shadow:draw_string(font,p+Vector2(1,2),str(s),0,-1,sz,Color("071321cc"))
	draw_string(font,p,str(s),0,-1,sz,col)
func box(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),col)
func cut(x,y,w,h,col,d=13):
	draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h-d),Vector2(x+w-d,y+h),Vector2(x,y+h)]),col)
func slant(x,y,w,h,col,d=9):
	draw_colored_polygon(PackedVector2Array([Vector2(x+d,y),Vector2(x+w+d,y),Vector2(x+w,y+h),Vector2(x,y+h)]),col)
func arrow(x,y,d,col):
	draw_polyline(PackedVector2Array([Vector2(x-d*.48,y-abs(d)*.62),Vector2(x+d*.18,y),Vector2(x-d*.48,y+abs(d)*.62)]),col,3.,true)
func button(x,y,w,h,id,s,main=false):
	var rect=Rect2(x,y,w,h)
	buttons.append([rect,id])
	var selected=rect.has_point(mouse)
	var c=paper if selected else (accent if main else panel)
	var t=ink if selected else paper
	cut(x,y,w,h,c)
	if not main and not selected:box(x,y,3,h,linecol)
	txt(x+26,y+h*.5+(12 if main else 9),s,37 if main else 26,t,bold if main else body,0,false,220 if id=="level" else w-94)
	arrow(x+w-37,y+h*.5,15 if main else 11,t if selected or main else fog)
func stripe(x,y):
	for i in 3:slant(x+i*14,y,9,23,accent,10)
func timer():
	return "%02d:%02d"%[int(g.elapsed/60.),int(g.elapsed)%60]
func _draw():
	if not g:return
	var res=get_viewport_rect().size
	W=res.x
	H=res.y
	cx=W/2.
	cy=H/2.
	mid=res*.5
	overlay.size=res
	mouse=get_local_mouse_position()
	buttons.clear()
	overlay.material.set_shader_parameter("screen",0 if g.phase=="play" else (1 if g.phase=="menu" else 2))
	overlay.material.set_shader_parameter("damage",g.hurt_t*1.7 if g.phase=="play" else 0.)
	match g.phase:
		"menu":home()
		"languages":language_screen()
		"play":combat()
		"pause":pause_screen()
		"opts":options()
		"upgrade":upgrade()
		_:summary()
	var idx=-1
	for i in buttons.size():
		if buttons[i][0].has_point(mouse):idx=i
	if idx!=hover:
		if idx>=0:g.sound.play("tick")
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if idx>=0 else Input.CURSOR_ARROW)
		hover=idx
func home():
	var x=118.
	stripe(x,84)
	button(W-432,58,358,67,"languages","[ L ]   "+loc("name"))
	txt(x+64,103,cap("site"),19,paper,mono)
	
	txt(x-9,cy-168,"NADIR",195,paper,title)
	box(x+4,cy-135,71,5,accent)
	txt(x+98,cy-124,cap("solo"),22,paper,mono)
	txt(x+4,cy-53,loc("goal"),30,paper,body,0,false,793)
	button(x+4,cy+4,465,85,"play",cap("play"),true)
	button(x+4,cy+101,465,65,"level",loc("difficulty"))
	var hovered=buttons[-1][0].has_point(mouse)
	txt(x+403,cy+142,loc(["easy","standard","extreme"][g.opt.level]),24,ink if hovered else cyan,body,1.,false,142)
	button(x+4,cy+178,465,65,"opts",loc("options"))
	button(x+4,cy+255,465,65,"quit",loc("quit"))
	box(x+4,H-113,465,1,linecol)
	txt(x+4,H-63,cap("record"),21,fog,mono)
	txt(x+469,H-60,"%06d"%g.opt.best,28,paper,title,1)
	var by=H-86
	cut(W-369,by-58,293,97,Color("08131edb"))
	box(W-369,by-58,4,97,accent)
	txt(W-343,by-19,cap("unit")+" 01",17,accent,mono)
	txt(W-343,by+16,cap("sentinel"),28,paper,title,0,false,245)
func pause_screen():
	var x=cx-665
	txt(x,cy-259,cap("pause"),100,paper,title,0,false,550)
	button(x,cy-170,485,84,"resume",cap("resume"),true)
	button(x,cy-66,485,66,"opts",loc("options"))
	button(x,cy+20,485,66,"play",loc("restart"))
	button(x,cy+106,485,66,"menu",loc("home"))
	button(x,cy+192,485,66,"quit",loc("quit"))
	cut(cx-43,cy-315,705,630,panel,30)
	stripe(cx+10,cy-250)
	txt(cx+80,cy-229,cap("controls"),26,paper,title,0,false,450)
	var names=[loc("move"),loc("aim"),loc("jump"),loc("dash"),loc("switch"),loc("reload"),loc("fps"),loc("full"),loc("pause")]
	var keys=["ZQSD  /  WASD",loc("click"),loc("space")+" × 2","Shift","E / "+loc("wheel")+" / 1, 2","R","F3","F11","Esc"]
	for i in names.size():
		txt(cx+10,cy-163+i*49,names[i],25,paper,body,0,false,292)
		txt(cx+603,cy-163+i*49,keys[i],22,cyan,mono,1,false,280)
func options():
	var x=cx-476
	cut(x-62,cy-471,1076,942,panel,32)
	stripe(x,cy-385)
	button(x+613,cy-410,337,63,"languages","[ L ]   "+loc("name"))
	txt(x+70,cy-355,cap("options"),49,paper,title,0,false,515)
	var names=[loc("quality"),loc("limit"),loc("full"),loc("show"),loc("fov"),loc("sens"),loc("volume"),loc("music")]
	var keys=["quality","limit","full","fps","fov","sens","volume","music"]
	var o=g.opt
	var values=[loc(["perf","balanced","native","ultra"][o.quality]),str(o.limit) if o.limit else loc("unlimited"),loc("yes") if o.full else loc("no"),loc("yes") if o.fps else loc("no"),str(o.fov)+"°","%.1f"%o.sens,str(o.volume)+" %",str(o.music)+" %"]
	for i in names.size():
		var y=cy-274+i*77.
		box(x,y-38,950,1,linecol)
		txt(x,y+9,names[i],28,paper)
		txt(x+728,y+9,values[i],28,cyan,body,.5,false,290)
		for a in [-1,1]:
			var r=Rect2(x+728+a*190-32,y-29,64,58)
			buttons.append([r,keys[i]+("+" if a>0 else "-")])
			var sel=r.has_point(mouse)
			draw_rect(r,accent if sel else Color("27334a"))
			arrow(r.position.x+32,y,13*a,paper)
	button(x,cy+342,322,67,"back",cap("back"),true)
	txt(x+949,cy+386,"ESC    /    "+cap("save"),19,fog,mono,1)
func upgrade():
	txt(cx,cy-289,cap("wave")+" 0"+str(g.wave)+" / 05   "+cap("done"),25,cyan,mono,.5)
	txt(cx,cy-184,cap("upgrade"),85,paper,title,.5)
	txt(cx,cy-118,loc("choose"),31,fog,body,.5)
	for i in 3:
		var x=cx-739+i*503
		var r=Rect2(x,cy-42,470,342)
		buttons.append([r,"p"+str(i)])
		var sel=r.has_point(mouse)
		cut(x,cy-42,470,342,Color("24364a") if sel else panel,25)
		box(x,cy-42,470,6,accent if sel else fog)
		txt(x+37,cy+23,"0"+str(i+1),26,accent,mono)
		for j in 3:slant(x+338+j*27,cy+13-j*11,18,22+j*11,accent if sel else cyan)
		txt(x+37,cy+115,cap(["power","armor","boost"][i]),37,paper,title,0,false,398)
		txt(x+37,cy+175,loc(["power_d","armor_d","boost_d"][i]),23,fog,body,0,false,398)
		txt(x+37,cy+259,cap("equip"),22,accent if sel else paper,mono)
		arrow(x+412,cy+250,14,accent)
	txt(cx,cy+389,cap("refill"),22,cyan,mono,.5)
func summary():
	var win=g.phase=="win"
	txt(cx,cy-313,"NADIR   /   "+loc(["easy","standard","extreme"][g.opt.level]).to_upper(),24,cyan,mono,.5)
	txt(cx,cy-183,cap("win") if win else cap("loss"),99,paper,title,.5)
	txt(cx,cy-65,"%06d"%g.score,79,accent,title,.5)
	txt(cx,cy-12,cap("new") if g.new_record else cap("score"),24,amber if g.new_record else fog,mono,.5)
	var labels=[cap("wave"),cap("drones"),cap("accuracy"),cap("time")]
	var values=["%02d / 05"%g.wave,g.killed,str(roundi(g.hits*100./maxi(g.shots,1)))+" %",timer()]
	for i in 4:
		var x=cx-466+i*310
		txt(x,cy+100,labels[i],23,fog,mono,.5,false,275)
		txt(x,cy+166,values[i],40,paper,title,.5)
	button(cx-453,cy+260,440,79,"play",cap("replay"),true)
	button(cx+13,cy+260,440,79,"menu",loc("home"))
func combat():
	var x=65.
	var y=H-62.
	var color=cyan if g.mode==0 else amber
	var hp=paper if g.life>35 else accent
	cut(x,y-116,399,116,panel,18)
	box(x,y-116,5,116,hp)
	box(x+29,y-79,30,9,hp)
	box(x+39,y-89,10,29,hp)
	txt(x+76,y-54,ceili(g.life),57,hp,bold)
	txt(x+186,y-56,"/  "+str(int(g.capacity)),22,fog,mono)
	for i in 10:
		var ratio=clampf(10*g.life/g.capacity-i,0.,1.)
		box(x+26+i*35,y-30,31,11,Color("405064"))
		if ratio>0:box(x+26+i*35,y-30,31*ratio,11,cyan if g.life>35 else accent)
	cut(x,y-173,261,50,panel)
	arrow(x+30,y-148,12,cyan)
	arrow(x+42,y-148,12,cyan)
	box(x+63,y-151,93,6,Color("405064"))
	box(x+63,y-151,93*(1-g.dash_cd/g.boost),6,cyan)
	txt(x+204,y-140,"SHIFT" if g.dash_cd<=0. else "%.1f"%g.dash_cd,21,cyan,mono,.5)
	x=W-464
	cut(x,y-116,399,116,panel,18)
	box(x,y-116,5,116,color)
	txt(x+26,y-70,"VECTOR" if g.mode==0 else "NOVA",26,paper,title)
	txt(x+27,y-30,"AUTO" if g.mode==0 else cap("spread"),18,color,mono,0,false,158)
	txt(x+292,y-32,"%02d"%g.ammo[g.mode],78,paper if g.ammo[g.mode]>g.clip[g.mode]*.25 else accent,bold,1.)
	txt(x+370,y-37,"/ %02d"%g.clip[g.mode],23,fog,mono,1.)
	cut(x+139,y-173,260,50,panel)
	txt(x+267,y-140,"E   /   "+cap("change"),19,fog,mono,.5,false,226)
	cut(cx-211,42,422,76,panel)
	txt(cx-184,86,cap("wave")+" 0"+str(g.wave)+" / 05",25,paper,bold,0,false,186)
	txt(cx+180,84,"%02d "%(g.left+g.enemies.size())+cap("targets"),20,fog,mono,1,false,158)
	for i in 5:box(cx-183+i*74,101,70,4,accent if g.wave>i else linecol)
	cut(W-339,42,274,76,panel)
	txt(W-317,86,cap("score"),18,fog,mono,0,false,88)
	txt(W-89,91,"%06d"%g.score,30,paper,title,1)
	if g.chain>0 and g.combo>1:
		txt(W-76,164,cap("combo")+"  ×"+str(g.combo),32,amber,bold,1,true)
		box(W-225,175,149*g.chain/3.,4,amber)
	if g.opt.fps:txt(W-70,30,str(roundi(Engine.get_frames_per_second()))+" FPS",17,paper,mono,1,true)
	var radar=Vector2(146,127)
	draw_circle(radar,82,panel)
	draw_arc(radar,81,0,TAU,64,linecol,2,true)
	draw_arc(radar,42,0,TAU,48,linecol,1,true)
	for a in [-1,1]:draw_line(radar,radar+Vector2(a*61,-53),linecol,1.5,true)
	draw_colored_polygon([radar+Vector2(0,-10),radar+Vector2(7,7),radar+Vector2(0,4),radar+Vector2(-7,7)],cyan)
	for e in g.enemies:
		var delta=(e.obj.position-g.cam.position).rotated(Vector3.UP,-g.yaw)
		var rp=radar+Vector2(delta.x,delta.z).limit_length(30.)*2.46
		draw_circle(rp,7 if e.kind==3 else 5,amber if e.locked else accent)
		if e.kind==3:
			cut(cx-305,133,610,58,panel)
			txt(cx,159,"NEMESIS",19,paper,title,.5)
			box(cx-287,172,574*maxf(0.,e.hp/e.max),7,accent)
		if e.sight and delta.z<-.1 and not g.cam.is_position_behind(e.obj.position):
			var p=g.cam.unproject_position(e.obj.position+Vector3.UP*e.radius*1.44)
			if e.hurt>0. or (e.hp<e.max and e.kind!=3):
				box(p.x-31,p.y-4,62,7,ink)
				box(p.x-29,p.y-2,58*e.hp/e.max,3,accent)
			if e.locked:
				draw_polyline([p+Vector2(-9,-16),p+Vector2(0,-8),p+Vector2(9,-16)],amber,4,true)
	if g.dash_t>0.:
		for i in 26:
			var d=Vector2.from_angle(i*TAU/26.)
			var a=d*Vector2(cx,cy)*(1.-g.dash_t*1.93+sin(i*18.)*.07)
			draw_line(mid+a,mid+a*1.45,Color(cyan,g.dash_t*2.),2.5,true)
	if g.notice_t>0.:
		var a=minf(g.notice_t*3.,1.)
		txt(cx,cy-213,(cap("wave")+" 0"+str(g.wave) if g.notice=="wave" else ("NEMESIS" if g.notice=="boss" else cap("secure"))),48,Color(paper,a),title,.5,true)
	if g.elapsed<9. and g.wave==1:
		cut(cx-414,H-98,828,51,Color("0a1626da"),10)
		txt(cx,H-65,"ZQSD / WASD   "+loc("move")+"     "+cap("space")+" ×2   "+loc("jump")+"     ESC   "+loc("controls"),21,paper,body,.5,false,785)
	if g.reload_t>0:
		txt(cx,cy+96,cap("loading"),19,paper,mono,.5,true)
		box(cx-69,cy+109,138,5,ink)
		box(cx-69,cy+109,138*(1.-g.reload_t/[1.31,1.66][g.mode]),5,color)
	if g.hurt_t>0:
		var a=g.hurt_dir-PI*.5
		draw_arc(mid,133,a-.34,a+.34,20,Color(accent,g.hurt_t*2.6),9.,true)
	if g.ads<.94:
		for i in 4:
			var d=Vector2.RIGHT.rotated(i*PI*.5)
			var p=mid+d*(8+g.mode*21+g.recoil*18)*(1.-g.ads)
			draw_line(p,p+d*10,Color("08142699"),5,true)
			draw_line(p,p+d*10,paper,2.4,true)
	draw_circle(mid,4,Color("001320aa"))
	draw_circle(mid,2.5,paper if g.ads<.72 else accent)
	if g.hit_t>0 or g.kill_t>0:
		for i in 4:
			var d=Vector2.RIGHT.rotated(i*PI*.5+PI*.25)
			draw_line(mid+d*9,mid+d*23,accent if g.kill_t>0 else paper,4,true)


