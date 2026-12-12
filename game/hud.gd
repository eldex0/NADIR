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
var widths={}
var hover=-1
var mouse
var W=1920.
var H=1080.
var cx=960.
var cy=540.
var mid=Vector2(960,540)
var overlay
var shop_tab="bw"
var shop_page=0
var ip="127.0.0.1"
var net_status=""
var replace_ip=true
var alert_time=0.
var settings_page=0
var shop_note=""
var shop_timer=0.
var previews=[]
const sights=[Color("ffffff"),Color("7dff8d"),Color("69eaff"),Color("ffd64e")]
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
func measure(s,sz,font):
	var key=str(font.get_instance_id())+"|"+str(sz)+"|"+str(s)
	if not widths.has(key):
		if widths.size()>4000:widths.clear()
		widths[key]=font.get_string_size(str(s),HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	return widths[key]
func txt(x,y,s,sz,col=paper,font=body,align=0,shadow=false,max_width=0):
	if max_width>0:
		var natural=measure(s,sz,font)
		if natural>max_width:sz=maxi(12,floori(sz*max_width/natural))
	var width=measure(s,sz,font) if align!=0 else 0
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
func pager(x,y,w,id,s,h=58.):
	var r=Rect2(x,y,w,h)
	buttons.append([r,id])
	var sel=r.has_point(mouse)
	cut(x,y,w,h,paper if sel else panel)
	if not sel:box(x,y,3,h,linecol)
	txt(x+w*.5,y+h*.7,s,34,ink if sel else paper,title,.5,false,w-20)
func small(x,y,w,id,label,value):
	var rect=Rect2(x,y,w,65)
	buttons.append([rect,id])
	var selected=rect.has_point(mouse)
	cut(x,y,w,65,paper if selected else panel)
	if not selected:box(x,y,3,65,linecol)
	txt(x+18,y+25,label,18,ink if selected else fog,body,0,false,w-34)
	txt(x+18,y+51,value,22,ink if selected else cyan,mono,0,false,w-34)
func stripe(x,y):
	for i in 3:slant(x+i*14,y,9,23,accent,10)
func timer():
	return "%02d:%02d"%[int(g.elapsed/60.),int(g.elapsed)%60]
func wave_text():
	if int(g.opt.gamemode)==1:return cap("wave")+" %02d"%g.wave
	if int(g.opt.gamemode)==3:
		if g.total<=0:return cap("wave")+" %02d"%g.wave
		return cap("wave")+" %02d / %02d"%[g.wave,g.total]
	if int(g.opt.gamemode)==2:return cap("zone")+" %02d / %02d"%[g.wave,g.total]
	return cap("wave")+" %02d / %02d"%[g.wave,g.total]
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
	overlay.material.set_shader_parameter("screen",0 if g.phase=="play" else (1 if g.phase in ["menu","brief"] else 2))
	overlay.material.set_shader_parameter("damage",g.hurt_t*1.7 if g.phase=="play" else 0.)
	match g.phase:
		"menu":home()
		"brief":brief_screen()
		"shop":shop()
		"net":net_screen()
		"joining":join_screen()
		"atlas":atlas_screen()
		"stats":stats_screen()
		"languages":language_screen()
		"play":combat()
		"pause":pause_screen()
		"opts":options()
		"upgrade":upgrade()
		_:summary()
	if g.save_error:txt(cx,H-16,cap("save")+"  /  "+cap("failed"),20,accent,mono,.5,true)
	if alert_time>0. and g.phase=="menu" and net_status=="lost":
		cut(cx-240,H-136,480,66,panel)
		txt(cx,H-94,cap("lost"),26,amber,mono,.5,false,440)
	var idx=-1
	for i in buttons.size():
		if buttons[i][0].has_point(mouse):idx=i
	if idx!=hover:
		if idx>=0:g.sound.play("tick")
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if idx>=0 else Input.CURSOR_ARROW)
		hover=idx
func stats_screen():
	cut(cx-733,cy-455,1466,910,panel,30)
	stripe(cx-646,cy-374)
	txt(cx-580,cy-334,cap("record"),60,paper,title,0,false,914)
	txt(cx+646,cy-337,"NADIR   /   "+g.version,22,cyan,mono,1)
	var items=[["win",g.opt.wins],["loss",g.opt.losses],["targets",g.opt.lifetime],["combo","×"+str(g.opt.streak)],["rescue",g.opt.revivals],["blitz",g.opt.longest],["credits",g.opt.credits],["collect","%02d / 10"%g.shard_count()]]
	for i in 8:
		var x=cx-648+i%4*330
		var y=cy-268+floori(i/4.)*170.
		cut(x,y,304,145,Color("193046"))
		box(x,y,304,3,accent if i==0 else linecol)
		txt(x+20,y+44,cap(items[i][0]),20,fog,mono,0,false,262)
		txt(x+20,y+109,items[i][1],43,paper,title,0,false,264)
	txt(cx-648,cy+134,cap("story"),24,cyan,mono)
	for i in 10:
		var x=cx-648+i*131
		var done=bool(int(g.opt.cleared)&(1<<i))
		cut(x,cy+159,114,80,Color("22616b") if done else Color("182e43"))
		txt(x+18,cy+209,"%02d"%(i+1),26,paper if i<int(g.opt.unlock) else fog,mono)
		if g.has_shard(i):diamond(Vector2(x+83,cy+199),13,amber)
	button(cx-648,cy+310,386,73,"menu",loc("back"))
func home():
	var x=118.
	stripe(x,84)
	button(W-432,58,358,67,"languages","[ L ]   "+loc("name"))
	txt(x+64,103,cap("site") if g.arena.sector==0 else cap("map")+"  %02d   /   "%(g.arena.sector+1)+cap("t"+str(g.arena.sector+1)),19,paper,mono)
	
	txt(x-9,cy-168,"NADIR",195,paper,title)
	box(x+4,cy-135,71,5,accent)
	txt(x+98,cy-124,cap(["survival","blitz","story","multi"][int(g.opt.gamemode)]),22,paper,mono)
	var description=loc("goal")
	if int(g.opt.gamemode)==2:description=loc("s"+str(g.opt.chapter))
	elif int(g.opt.gamemode)!=0:description=cap("map")+"   /   "+cap("t"+str(g.arena.sector+1))
	txt(x+4,cy-53,description,30,paper,body,0,true,810)
	button(x+4,cy+4,465,85,"play",cap("play"),true)
	small(x+4,cy+101,225,"mode",loc("mode"),loc(["survival","blitz","story","multi"][int(g.opt.gamemode)]))
	small(x+248,cy+101,221,"level",loc("difficulty"),loc(["easy","standard","extreme"][int(g.opt.level)]))
	var y=cy+178
	if int(g.opt.gamemode)==2:
		button(x+4,y,465,65,"atlas",loc("chapter")+" %02d"%int(g.opt.chapter)+"   /   "+cap("t"+str(int(g.opt.chapter))))
	else:
		map_picker(x+4,y,465)
	y+=77
	button(x+4,y,465,65,"opts",loc("options"))
	button(x+4,y+77,465,65,"quit",loc("quit"))
	box(x+4,H-113,465,1,linecol)
	txt(x+4,H-63,cap("record"),21,fog,mono)
	txt(x+469,H-60,"%06d"%int(g.opt.best[int(g.opt.gamemode)][int(g.opt.level)]),28,paper,title,1)
	var by=H-86
	button(W-369,by-339,293,74,"stats","[ P ]   "+cap("record"))
	if g.update_state=="ready":button(W-369,by-426,293,74,"update",cap("update")+"  "+g.update_tag)
	button(W-369,by-252,293,74,"shop",cap("shop"))
	cut(W-369,by-174,293,93,panel)
	txt(W-346,by-137,cap("credits")+"  "+str(int(g.opt.credits)),21,amber,mono,0,false,247)
	var st=""
	if g.update_state=="downloading":st=cap("downloading")
	elif g.update_state=="failed":st=cap("failed")
	elif g.update_state=="uptodate":st=cap("uptodate")
	if st!="":txt(W-346,by-103,st,18,fog,mono,0,false,247)
	cut(W-369,by-58,293,97,Color("08131edb"))
	box(W-369,by-58,4,97,accent)
	txt(W-343,by-19,"NADIR    /    "+g.version,17,accent,mono)
	diamond(Vector2(W-333,by+6),12,amber)
	txt(W-308,by+16,cap("collect")+"  %02d/10"%g.shard_count(),21,paper,mono,0,false,210)
func map_picker(x,y,w):
	pager(x,y,62,"map_prev","<",65)
	pager(x+w-62,y,62,"map_next",">",65)
	var n=g.arena.sector+1
	small(x+69,y,w-138,"atlas",loc("map")+"   /   %02d    [ TAB ]"%n,cap("t"+str(n)))
func diamond(p,r,col):
	draw_colored_polygon([p+Vector2.UP*r,p+Vector2.RIGHT*r*.74,p+Vector2.DOWN*r,p+Vector2.LEFT*r*.74],col)
func atlas_screen():
	if previews.is_empty():
		for n in 10:previews.append(load("res://maps/%02d.jpg"%(n+1)))
	var story_mode=int(g.opt.gamemode)==2
	var x=cx-828.
	cut(x-46,cy-463,1748,926,panel,30)
	stripe(x,cy-374)
	txt(x+70,cy-340,cap("chapter" if story_mode else "map"),60,paper,title,0,false,878)
	diamond(Vector2(x+1206,cy-361),15,amber)
	txt(x+1636,cy-351,cap("collect")+"   %02d / 10"%g.shard_count(),24,amber,mono,1,false,390)
	for i in 10:
		var px=x+(i%5)*334.
		var py=cy-286+floori(i/5.)*301.
		var r=Rect2(px,py,310,270)
		var locked=story_mode and i>=int(g.opt.unlock)
		var sel=not locked and r.has_point(mouse)
		if not locked:buttons.append([r,"pick_"+str(i)])
		cut(px,py,310,270,Color("19374a") if sel else Color("142535"))
		draw_texture_rect(previews[i],Rect2(px,py,310,174),false,Color("495267") if locked else Color.WHITE)
		box(px,py,67,39,panel)
		txt(px+16,py+27,"%02d"%(i+1),22,cyan,mono)
		if g.has_shard(i):
			draw_circle(Vector2(px+279,py+26),19,ink)
			diamond(Vector2(px+279,py+26),13,amber)
		if locked:
			draw_arc(Vector2(px+155,py+84),13,PI,TAU,24,paper,5.,true)
			box(px+136,py+83,38,27,paper)
		if sel or g.atlas_pos==i:draw_rect(r,accent if sel else cyan,false,4.)
		txt(px+17,py+213,cap("t"+str(i+1)),27,fog if locked else paper,title,0,false,270)
		var key="%d-%d-%d-%d"%[int(g.opt.gamemode),i,int(g.opt.level),g.net_mode if int(g.opt.gamemode)==3 else 0]
		var line=cap("record")+"  %06d"%int(g.opt.records.get(key,0))
		if g.opt.times.has(key) and not story_mode:
			var seconds=int(g.opt.times[key])
			line="%06d    /    %02d:%02d"%[int(g.opt.records.get(key,0)),int(seconds/60.),seconds%60]
		if locked:line=cap("chapter")+" %02d  >  %02d"%[i,i+1]
		if story_mode and (int(g.opt.cleared)&(1<<i)):line=cap("done")+"   /   %06d"%int(g.opt.records.get(key,0))
		txt(px+18,py+248,line,18,fog if locked else cyan,mono,0,false,271)
	button(x,cy+344,330,66,"atlas_back",loc("back"))
	txt(x+1636,cy+388,"01 – 10     /     ENTER     /     ESC",20,fog,mono,1)
var chart_key=""
var tracks=[]
func chart(center,zones):
	var a=g.arena
	var key=str([g.opt.chapter,a.get_instance_id()])
	if chart_key!=key:
		chart_key=key
		tracks.clear()
		var prev=Vector3(0,0,14)
		for z in zones:
			var poly=PackedVector2Array()
			for cell in a.walk.get_id_path(a.nearest(prev),a.nearest(z.at)):
				poly.append(Vector2(cell)*6.)
			tracks.append(poly)
			prev=z.at
	draw_set_transform(center)
	box(-264,-264,528,528,Color("071423"))
	for i in range(-5,6):
		draw_line(Vector2(i*48,-264),Vector2(i*48,264),Color("223749"))
		draw_line(Vector2(-264,i*48),Vector2(264,i*48),Color("223749"))
	draw_rect(Rect2(-264,-264,528,528),linecol,false,2.)
	for block in a.blocks:
		var p=Vector2(block[0].x,block[0].z)*12.
		var size=Vector2(block[1].x,block[1].z)*12.
		draw_rect(Rect2(p-size*.5,size),Color("526d83") if block[1].y>2. else Color("304457"))
		draw_line(p-size*.5,p+Vector2(size.x,-size.y)*.5,fog,2.)
	for i in 2:
		var lift=a.lifts[i]
		var deck=a.decks[i]
		var lp=Vector2(lift.x,lift.z)*12.
		var dp=Vector2(deck.x,deck.z)*12.
		draw_rect(Rect2(dp-Vector2(18,45),Vector2(36,90)),Color("466676"),false,2.)
		draw_arc(lp,11,0,TAU,20,cyan,3,true)
		if i==a.sector%2 and not g.has_shard(a.sector):diamond(dp,14,amber)
	for poly in tracks:
		if poly.size()>1:draw_polyline(poly,cyan,2.4,true)
	draw_colored_polygon([Vector2(0,154),Vector2(10,177),Vector2(0,173),Vector2(-10,177)],paper)
	for i in zones.size():
		var point=Vector2(zones[i].at.x,zones[i].at.z)*12.
		draw_circle(point,18,ink)
		draw_circle(point,15,accent if i==zones.size()-1 else cyan)
		txt(point.x,point.y+7,i+1,19,ink,bold,.5)
	draw_set_transform(Vector2.ZERO)
func brief_screen():
	var n=int(g.opt.chapter)
	cut(cx-700,cy-470,1400,940,panel,32)
	stripe(cx-620,cy-406)
	txt(cx-620,cy-350,cap("story")+"   /   %02d  /  %02d"%[n,g.chapters],24,cyan,mono,0,false,600)
	txt(cx-620,cy-262,cap("t"+str(n)),82,paper,title,0,false,610)
	box(cx-620,cy-226,96,5,accent)
	var desc=loc("s"+str(n))
	var size=clampi(floori(31.*1110./maxf(1.,measure(desc,31,body))),21,31)
	draw_multiline_string(body,Vector2(cx-620,cy-164),desc,HORIZONTAL_ALIGNMENT_LEFT,600,size,3,fog,TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE)
	var roster=""
	for nm in g.squad_names():roster+=nm+"   "
	txt(cx-620,cy-42,cap("unit")+"  /  "+roster,22,cyan,mono,0,false,602)
	var zones=g.chapter_data().zones
	for i in zones.size():
		var y=cy+23+76*i
		box(cx-620,y,598,65,Color("1a3043"))
		box(cx-620,y,5,65,accent if i==zones.size()-1 else cyan)
		var kind=g.objective_for(i)
		var label=cap("zone" if kind=="c" else g.OBJECTIVE_KEYS[kind])
		txt(cx-592,y+41,"%02d   "%(i+1)+label,22,paper if kind=="c" else cyan,mono,0,false,310)
		txt(cx-47,y+41,"%02d   "%zones[i].units.size()+cap("targets"),21,fog,mono,1,false,212)
	txt(cx+88,cy-350,cap("map")+"   /   %02d"%n,22,fog,mono)
	chart(Vector2(cx+352,cy-34),zones)
	diamond(Vector2(cx+105,cy+258),11,amber)
	txt(cx+129,cy+265,cap("collect")+"   /   "+(cap("done") if g.has_shard(n-1) else cap("space")+"  +  ↑"),18,amber,mono,0,false,488)
	button(cx-620,cy+300,392,79,"play",cap("play"),true)
	button(cx-190,cy+300,392,79,"atlas",loc("chapter")+" %02d"%n)
	button(cx+240,cy+300,392,79,"menu",cap("back"))
func pause_screen():
	var x=cx-665
	txt(x,cy-259,cap("pause"),100,paper,title,0,false,550)
	button(x,cy-170,485,84,"resume",cap("resume"),true)
	button(x,cy-66,485,66,"opts",loc("options"))
	if not g.net:button(x,cy+20,485,66,"again",loc("restart"))
	else:txt(x+20,cy+60,cap("online")+"   /   "+str(g.peers.size()+1),21,cyan,mono)
	button(x,cy+106,485,66,"menu",loc("home"))
	button(x,cy+192,485,66,"quit",loc("quit"))
	cut(cx-43,cy-315,705,630,panel,30)
	stripe(cx+10,cy-250)
	txt(cx+80,cy-229,cap("controls"),26,paper,title,0,false,450)
	var names=[loc("move"),loc("aim"),loc("jump"),loc("dash"),loc("switch"),loc("reload"),loc("fps"),loc("full"),loc("pause")]
	var keys=["ZQSD  /  WASD",loc("click"),loc("space")+" × 2","Shift","E / "+loc("wheel")+" / 1-9","R","F3","F11","Esc"]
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
	if settings_page==1:
		keys=["motion","tips","contrast","invert","reticle"]
		names=[loc("motion"),loc("tips"),loc("contrast"),loc("invert"),loc("reticle_name")]
		values=[]
		for key in keys:values.append(str(o.reticle+1) if key=="reticle" else loc("yes" if o[key] else "no"))
		cut(cx-188,cy+138,376,118,ink)
		draw_circle(Vector2(cx,cy+197),5,sights[o.reticle])
		for i in 4:
			var v=Vector2.RIGHT.rotated(PI*.5*i)
			draw_line(Vector2(cx,cy+197)+v*12,Vector2(cx,cy+197)+v*28,sights[o.reticle],3.,true)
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
	button(x+340,cy+342,322,67,"update_check",cap("check"))
	button(x+676,cy+342,274,67,"settings_page","TAB   %d / 2"%(settings_page+1))
func upgrade():
	txt(cx,cy-289,cap("wave")+" %02d"%g.wave+((" / %02d"%g.total) if g.total>0 else "")+"   "+cap("done"),25,cyan,mono,.5)
	txt(cx,cy-184,cap("upgrade"),85,paper,title,.5)
	txt(cx,cy-118,loc("choose"),31,fog,body,.5)
	for i in 3:
		var x=cx-739+i*503
		var r=Rect2(x,cy-42,470,342)
		var capped=i==2 and g.boost<=.32
		if not capped:buttons.append([r,"p"+str(i)])
		var sel=not capped and r.has_point(mouse)
		cut(x,cy-42,470,342,Color("24364a") if sel else panel,25)
		box(x,cy-42,470,6,accent if sel else fog)
		txt(x+37,cy+23,"0"+str(i+1)+"  /  ×"+str(g.skill[i]),24,accent,mono)
		for j in 3:slant(x+338+j*27,cy+13-j*11,18,22+j*11,accent if sel else cyan)
		txt(x+37,cy+115,cap(["power","armor","boost"][i]),37,paper,title,0,false,398)
		txt(x+37,cy+175,"MAX" if capped else loc(["power_d","armor_d","boost_d"][i]),23,fog,body,0,false,398)
		if capped:continue
		txt(x+37,cy+259,cap("equip"),22,accent if sel else paper,mono)
		arrow(x+412,cy+250,14,accent)
	txt(cx,cy+389,cap("refill").replace("35","20") if g.is_extreme() else cap("refill"),22,cyan,mono,.5,false,1440)
func summary():
	var win=g.phase=="win"
	txt(cx,cy-313,"NADIR   /   "+cap(["survival","blitz","story","multi"][int(g.opt.gamemode)])+"   /   "+loc(["easy","standard","extreme"][g.run_level]).to_upper(),24,cyan,mono,.5,false,1240)
	var final_chapter=win and int(g.opt.gamemode)==2 and g.opt.chapter==10
	txt(cx,cy-183,cap("complete") if final_chapter else (cap("win") if win else cap("loss")),99,paper,title,.5,false,1350)
	txt(cx,cy-65,"%06d"%g.score,79,accent,title,.5)
	var badge=cap("new") if g.new_record else ((cap("map")+"   /   "+cap("new")) if g.map_record else cap("score"))
	if g.best_time:badge+="     +     "+cap("time")+"   /   "+cap("new")
	txt(cx,cy-12,badge,24,amber if g.new_record or g.map_record or g.best_time else fog,mono,.5,false,1260)
	var labels=[cap("zone" if int(g.opt.gamemode)==2 else "wave"),cap("targets"),cap("accuracy"),cap("time")]
	txt(cx,cy+221,cap("credits")+"  +"+str(int(g.opt.credits)-g.run_credits)+"     /     "+cap("combo")+"  ×"+str(g.top_combo)+"     /     "+cap("map")+"  %02d    "%(g.arena.sector+1)+cap("record")+"  %06d"%g.best_map(),20,cyan,mono,.5,false,1150)
	var values=[("%02d"%g.wave) if g.total<=0 else ("%02d / %02d"%[g.wave,g.total]),g.killed,str(roundi(g.hits*100./maxi(g.shots,1)))+" %",timer()]
	for i in 4:
		var x=cx-466+i*310
		txt(x,cy+100,labels[i],23,fog,mono,.5,false,275)
		txt(x,cy+166,values[i],40,paper,title,.5)
	if int(g.opt.gamemode)==3:
		button(cx-453,cy+260,906,79,"menu",loc("home"),true)
	elif win and int(g.opt.gamemode)==2 and int(g.opt.chapter)<int(g.opt.unlock):
		button(cx-470,cy+260,300,79,"again",cap("replay"),true)
		button(cx-155,cy+260,300,79,"next",cap("next"),true)
		button(cx+160,cy+260,300,79,"menu",loc("home"))
	else:
		button(cx-453,cy+260,440,79,"again",cap("replay"),true)
		button(cx+13,cy+260,440,79,"menu",loc("home"))
func net_mode_name():
	var modes=g.net_modes
	return loc(str(modes[clampi(int(g.net_mode),0,modes.size()-1)]["n"]))
func join_screen():
	cut(cx-460,cy-240,920,480,panel,30)
	stripe(cx-396,cy-182)
	txt(cx-396,cy-82,cap("sync" if net_status=="sync" else "connecting"),58,paper,title,0,false,792)
	txt(cx-396,cy-14,ip+"    /    UDP "+str(g.net_port),26,cyan,mono)
	txt(cx+396,cy-14,"%02d s"%ceili(g.pending),25,amber,mono,1)
	box(cx-396,cy+29,792,6,linecol)
	box(cx-396,cy+29,792*(1.-g.pending/g.CONNECT_TIMEOUT),6,accent)
	button(cx-396,cy+98,364,71,"net_cancel","ESC   /   "+loc("back"))
func net_screen():
	cut(cx-580,cy-415,1160,830,panel,32)
	stripe(cx-500,cy-379)
	txt(cx-500,cy-297,cap("multi"),64,paper,title,0,false,975)
	var status=""
	var col=cyan
	if net_status in ["hosting","connecting"]:status=loc("waiting")
	elif net_status=="online":status=cap("online")
	elif net_status!="":
		status=cap(net_status if lex.has(net_status) else "failed")
		col=accent
	if status!="":txt(cx+500,cy+194,status,24,col,mono,1,false,520)
	txt(cx-500,cy-204,cap("mode"),22,cyan,mono,0,false,184)
	txt(cx-300,cy-204,net_mode_name(),32,paper,body,0,false,562)
	pager(cx+275,cy-242,100,"net_mode_prev","<")
	pager(cx+400,cy-242,100,"net_mode_next",">")
	map_picker(cx-500,cy-163,1000)
	txt(cx-500,cy-66,cap("address"),22,cyan,mono)
	buttons.append([Rect2(cx-500,cy-48,620,64),"net_ip"])
	cut(cx-500,cy-48,620,64,Color("24435b") if replace_ip else Color("0f1c2b"),12)
	txt(cx+154,cy-6,"Ctrl + V   /   Del",22,fog,mono)
	if ip=="127.0.0.1":txt(cx+500,cy-66,"127.0.0.1  /  localhost",19,amber,mono,1)
	txt(cx-476,cy-4,ip+("_" if not replace_ip and (Time.get_ticks_msec()/500)%2==0 else " "),32,paper,mono)
	button(cx-500,cy+70,470,80,"net_host",cap("host"),true)
	button(cx+30,cy+70,470,80,"net_join",cap("join"),true)
	txt(cx-500,cy+196,"UDP  /  "+str(g.net_port),20,fog,mono)
	button(cx-500,cy+246,300,60,"net_back",cap("back"))
func shop():
	cut(cx-700,cy-470,1400,940,panel,32)
	stripe(cx-620,cy-415)
	txt(cx-620,cy-335,cap("shop"),64,paper,title)
	txt(cx+620,cy-330,str(int(g.opt.credits)),40,amber,title,1)
	txt(cx+620,cy-296,cap("credits"),20,fog,mono,1)
	var weapons=shop_tab=="bw"
	button(cx-620,cy-268,300,58,"tab_bw",cap("weapon"),weapons)
	button(cx-304,cy-268,300,58,"tab_bs",cap("skin"),not weapons)
	var first=int(shop_page)*8
	for j in 8:
		var i=first+j
		if i>=(g.wpn.size() if weapons else g.skins.size()):break
		var px=cx-620+(j%4)*303
		var py=cy-186+floori(j/4.)*178
		var r=Rect2(px,py,278,148)
		buttons.append([r,("bw" if weapons else "bs")+str(i)])
		var sel=r.has_point(mouse)
		cut(px,py,278,148,Color("24364a") if sel else Color("0f1c2b"),20)
		if weapons:
			var wi=g.wpn[i]
			var own=int(g.opt.wpns[i])==1
			box(px,py,278,5,wi["col"] if own else linecol)
			txt(px+20,py+54,str(wi["name"]),29,paper,title,0,false,240)
			txt(px+20,py+98,str(roundi(float(wi["dmg"])*int(wi["pel"]))),24,wi["col"],mono)
			txt(px+118,py+98,"/ "+str(int(wi["clip"])),20,fog,mono)
			if own:txt(px+20,py+130,"[ X ]" if int(g.opt.gear)==i else cap("equip"),21,cyan if int(g.opt.gear)==i else fog,mono,0,false,238)
			else:txt(px+20,py+130,str(int(wi["price"])),26,amber,mono)
		else:
			var own2=int(g.opt.skins[i])==1
			box(px+20,py+22,52,52,g.skins[i])
			txt(px+88,py+42,cap("skin"),18,cyan,mono)
			txt(px+88,py+82,"%02d"%(i+1),26,paper,mono)
			if own2:txt(px+20,py+130,"[ X ]" if int(g.opt.skin)==i else cap("equip"),21,cyan if int(g.opt.skin)==i else fog,mono,0,false,238)
			else:txt(px+20,py+130,str(int(g.skin_price[i])),26,amber,mono)
	var count=g.opt.wpns.count(1) if weapons else g.opt.skins.count(1)
	txt(cx+620,cy-227,"%02d / 24"%count,23,cyan,mono,1)
	if shop_timer>0.:txt(cx,cy+339,shop_note,25,amber,mono,.5,false,1050)
	button(cx-620,cy+206,300,67,"back",cap("back"),true)
	txt(cx-290,cy+249,"%d / 3"%(int(shop_page)+1),22,cyan,mono,0,false,240)
	pager(cx+300,cy+206,150,"shop_prev","<",67.)
	pager(cx+470,cy+206,150,"shop_next",">",67.)
func tactical():
	var center=Vector2(W-357,cy)
	cut(center.x-286,center.y-286,572,572,Color("061221ee"))
	draw_set_transform(center)
	for block in g.arena.blocks:
		var p=Vector2(block[0].x,block[0].z)*12.
		var size=Vector2(block[1].x,block[1].z)*12.
		draw_rect(Rect2(p-size*.5,size),Color("536579"))
	for i in 2:
		var deck=g.arena.decks[i]
		var pad=g.arena.lifts[i]
		draw_rect(Rect2(Vector2(deck.x,deck.z)*12.-Vector2(20,48),Vector2(40,96)),cyan,false,1.5)
		draw_arc(Vector2(pad.x,pad.z)*12.,12,0,TAU,24,cyan,3.)
	if g.shard!=null:diamond(Vector2(g.shard_at.x,g.shard_at.z)*12.,13,amber)
	if g.beacon_on or g.objective=="h":
		var path=PackedVector2Array()
		for cell in g.guidance:path.append(Vector2(cell)*6.)
		if path.size()>1:draw_polyline(path,cyan,2.4,true)
		draw_arc(Vector2(g.beacon_at.x,g.beacon_at.z)*12.,11,0,TAU,24,cyan,4.)
	for ally in g.squad:draw_circle(Vector2(ally.pos.x,ally.pos.z)*12.,7.,amber if ally.dead else cyan)
	for member in g.peers.values():draw_circle(Vector2(member.pos.x,member.pos.z)*12.,7.,cyan)
	for e in g.enemies:draw_circle(Vector2(e.pos.x,e.pos.z)*12.,12. if e.kind==3 else 6.,accent)
	var here=Vector2(g.player.position.x,g.player.position.z)*12.
	var look=Vector2.UP.rotated(-g.yaw)
	draw_colored_polygon([here+look*15.,here-look*10.+look.orthogonal()*9.,here-look*10.-look.orthogonal()*9.],paper)
	draw_set_transform(Vector2.ZERO)
func combat():
	var x=65.
	var y=H-62.
	var color=g.wpn[g.mode]["col"]
	var hp=paper if g.life>35 else accent
	cut(x,y-116,399,116,panel,18)
	box(x,y-116,5,116,hp)
	box(x+29,y-79,30,9,hp)
	box(x+39,y-89,10,29,hp)
	txt(x+76,y-54,ceili(g.life),57,hp,bold)
	txt(x+186,y-56,"/  "+str(int(g.capacity)),22,fog,mono)
	for i in 10:
		var ratio=clampf(10*g.life/g.capacity-i,0.,1.)
		var delayed=clampf(10*g.hp_lag/g.capacity-i,0.,1.)
		box(x+26+i*35,y-30,31,11,Color("405064"))
		if delayed>ratio:box(x+26+i*35,y-30,31*delayed,11,amber)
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
	txt(x+26,y-70,str(g.wpn[g.mode]["name"]),26,paper,title,0,false,238)
	txt(x+27,y-30,"AUTO" if int(g.wpn[g.mode]["pel"])==1 else cap("spread"),18,color,mono,0,false,158)
	txt(x+292,y-32,"%02d"%g.ammo[g.mode],78,paper if g.ammo[g.mode]>g.clip[g.mode]*.25 else accent,bold,1.)
	txt(x+370,y-37,"/ %02d"%g.clip[g.mode],23,fog,mono,1.)
	cut(x+139,y-173,260,50,panel)
	txt(x+267,y-140,"E   /   "+cap("change"),19,fog,mono,.5,false,226)
	cut(cx-211,42,422,76,panel)
	txt(cx-184,86,wave_text(),25,paper,bold,0,false,186)
	txt(cx+180,84,"%02d "%(g.left+g.enemies.size())+cap("targets"),20,fog,mono,1,false,158)
	var pips=clampi(g.total if g.total>0 else 5,1,10)
	var step=370./pips
	for i in pips:box(cx-183+i*step,101,step-4,4,accent if g.wave>i else linecol)
	cut(W-339,42,274,76,panel)
	txt(W-317,86,cap("score"),18,fog,mono,0,false,88)
	txt(W-89,91,"%06d"%g.score,30,paper,title,1)
	if g.chain>0 and g.combo>1:
		txt(W-76,164,cap("combo")+"  ×"+str(g.combo),32,amber,bold,1,true)
		box(W-225,175,149*g.chain/3.,4,amber)
	if g.opt.fps:txt(W-70,30,str(roundi(Engine.get_frames_per_second()))+" FPS",17,paper,mono,1,true)
	var radar=Vector2(146,127)
	cut(65,217,220,36,panel,9)
	txt(79,242,"%02d / "%(g.arena.sector+1)+cap("t"+str(g.arena.sector+1)),18,paper,mono,0,false,189)
	draw_circle(radar,82,panel)
	draw_arc(radar,81,0,TAU,64,linecol,2,true)
	draw_arc(radar,42,0,TAU,48,linecol,1,true)
	for a in [-1,1]:draw_line(radar,radar+Vector2(a*61,-53),linecol,1.5,true)
	draw_colored_polygon([radar+Vector2(0,-10),radar+Vector2(7,7),radar+Vector2(0,4),radar+Vector2(-7,7)],cyan)
	for spot in g.arena.lifts:
		var local=(spot-g.cam.position).rotated(Vector3.UP,-g.yaw)
		draw_arc(radar+Vector2(local.x,local.z).limit_length(30.)*2.46,4,0,TAU,12,cyan,1.5,true)
	if g.shard!=null:
		var sd=(g.shard_at-g.cam.position).rotated(Vector3.UP,-g.yaw)
		diamond(radar+Vector2(sd.x,sd.z).limit_length(30.)*2.46,8,amber)
		if not g.cam.is_position_behind(g.shard_at):
			var sp=g.cam.unproject_position(g.shard_at+Vector3.UP*.7)
			if sp.y>190 and sp.y<H-130:
				diamond(sp,13,ink)
				diamond(sp,9,amber)
	for ally in g.squad:
		var ad=(ally.pos-g.cam.position).rotated(Vector3.UP,-g.yaw)
		var ap=radar+Vector2(ad.x,ad.z).limit_length(30.)*2.46
		if ally.dead and not g.rescue_used:
			box(ap.x-6,ap.y-1.6,12,3.2,amber)
			box(ap.x-1.6,ap.y-6,3.2,12,amber)
		else:draw_circle(ap,4,cyan if not ally.dead else fog)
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
	if not g.squad.is_empty():
		for i in g.squad.size():
			var mate=g.squad[i]
			var sx=242.+i*164.
			cut(sx-8,43,160,63,panel)
			var up=not mate.dead
			txt(sx,74,mate.name,17,cyan if up else fog,mono)
			box(sx,84,140,6,ink)
			box(sx,84,140*clampf(mate.hp/mate.max,0.,1.),6,cyan if up else accent)
			if mate.dead:txt(sx+104,74,"OUT",17,accent,mono)
			elif not up:txt(sx+98,74,"%02d"%ceili(mate.down),17,accent,mono)
	if g.dash_t>0. and g.opt.motion:
		for i in 26:
			var d=Vector2.from_angle(i*TAU/26.)
			var a=d*Vector2(cx,cy)*(1.-g.dash_t*1.93+sin(i*18.)*.07)
			draw_line(mid+a,mid+a*1.45,Color(cyan,g.dash_t*2.),2.5,true)
	if g.notice_t>0.:
		var a=minf(g.notice_t*3.,1.)
		txt(cx,cy-213,(wave_text() if g.notice=="wave" else ("NEMESIS" if g.notice=="boss" else cap("secure"))),48,Color(paper,a),title,.5,true)
	if g.nearby_lift()>=0:
		cut(cx-151,cy+232,302,52,panel)
		txt(cx,cy+267,cap("space")+"   /   ↑",22,cyan,mono,.5,false,268)
	if g.reviving>=0:
		cut(cx-202,cy+73,404,59,panel)
		txt(cx,cy+111,"[ F ]   "+cap("rescue")+"   "+g.squad[g.reviving].name,21,paper,mono,.5,false,367)
		box(cx-200,cy+131,400*minf(1.,g.recover_t/1.15),5,cyan)
	if g.reward_timer>0.:
		cut(cx-276,cy-186,552,57,panel)
		txt(cx,cy-149,cap("collect")+"  %02d / 10    +"%g.shard_count()+("250" if g.shard_count()==10 else "75"),25,amber,mono,.5,false,514)
	if g.opt.tips and g.elapsed<6. and g.wave==1 and not g.beacon_on:
		cut(cx-414,H-98,828,51,Color("0a1626da"),10)
		txt(cx,H-65,"ZQSD / WASD   "+loc("move")+"     "+cap("space")+" ×2   "+loc("jump")+"     TAB  "+cap("map")+"    ESC   "+loc("controls"),21,paper,body,.5,false,785)
	if g.bonus_timer>0.:
		cut(cx-216,137,432,47,panel)
		txt(cx,169,"+300   /   +40 "+cap("credits"),21,amber,mono,.5,false,397)
	if g.heat_time>=3.5 and not g.enemies.is_empty():
		cut(cx-285,cy+151,570,68,panel)
		txt(cx,cy+193,cap("overheat")+"   %.1f s"%(6.-g.heat_time),24,amber,mono,.5,false,539)
		box(cx-258,cy+207,516*(6.-g.heat_time)/2.5,5,accent)
	if g.beacon_on or g.objective=="h":
		var offset=(g.beacon_at-g.player.position).rotated(Vector3.UP,-g.yaw)
		var target=radar+Vector2(offset.x,offset.z).limit_length(29.)*2.46
		var line=PackedVector2Array([radar])
		for cell in g.guidance:
			var rel=(g.arena.at_cell(cell,0.)-g.player.position).rotated(Vector3.UP,-g.yaw)
			line.append(radar+Vector2(rel.x,rel.z).limit_length(29.)*2.46)
		if line.size()>1:draw_polyline(line,cyan,2.,true)
		draw_arc(target,8,0,TAU,16,cyan,3,true)
		var towards=offset
		if g.guidance.size()>4:
			towards=(g.arena.at_cell(g.guidance[4],0.)-g.player.position).rotated(Vector3.UP,-g.yaw)
		var direction=Vector2(towards.x,towards.z).normalized()
		var arrow_pos=mid+direction*115.
		if offset.length()>2.6 and direction.length_squared()>.01:
			draw_colored_polygon([arrow_pos+direction*16.,arrow_pos+direction.orthogonal()*11.,arrow_pos+direction*4.,arrow_pos-direction.orthogonal()*11.],cyan)
		var label=cap(g.OBJECTIVE_KEYS[g.objective])
		var ratio=-1.
		match g.objective:
			"h":
				ratio=g.objective_time/g.HOLD_TIME
				label+="  %d%%"%floori(100.*ratio)
				if ratio>=1. and not g.beacon_on:label=cap("targets")+"   %02d"%(g.enemies.size()+g.left)
			"s":
				if g.objective_time>0.:
					ratio=g.objective_time/g.RUSH_TIME
					label+="  %.1f s"%g.objective_time
				else:label=cap("secure")
			"r","e":label+="   %d / 2"%(g.objective_leg+1)
		cut(cx-280,cy+150,560,70,panel)
		txt(cx,cy+193,label+"    "+str(roundi(offset.length()))+" m",23,cyan,mono,.5,false,512)
		if ratio>=0.:
			box(cx-252,cy+205,504,5,linecol)
			box(cx-252,cy+205,504*ratio,5,amber if g.objective=="s" else cyan)
	if g.reload_t>0:
		txt(cx,cy+96,cap("loading"),19,paper,mono,.5,true)
		box(cx-69,cy+109,138,5,ink)
		box(cx-69,cy+109,138*(1.-g.reload_t/float(g.wpn[g.mode]["reload"])),5,color)
	if g.hurt_t>0:
		var a=g.hurt_dir-PI*.5
		draw_arc(mid,133,a-.34,a+.34,20,Color(accent,g.hurt_t*2.6),9.,true)
	if g.net:
		cut(W-339,137,274,56,panel)
		txt(W-317,173,cap("players")+"  %02d / 08"%(g.peers.size()+1),20,cyan,mono,0,false,246)
		if g.host_paused:txt(cx,cy-140,cap("host")+"   /   "+cap("pause"),38,paper,title,.5,true,736)
		elif g.client and g.snap_age>.9:txt(cx,cy-155,cap("waiting"),26,amber,mono,.5,true)
		for id in g.peers:
			var peer=g.peers[id]
			if peer.life<=0.:continue
			var off=(peer.obj.position-g.cam.position).rotated(Vector3.UP,-g.yaw)
			draw_circle(radar+Vector2(off.x,off.z).limit_length(30.)*2.46,5,cyan)
			var pos=peer.obj.position+Vector3.UP*2.
			if not g.cam.is_position_behind(pos):
				var at=g.cam.unproject_position(pos)
				if at.y>190 and at.y<H-150:
					box(at.x-29,at.y,58,6,ink)
					box(at.x-28,at.y+1,clampf(peer.life*.56,0.,56.),4,cyan)
	if g.net and g.life<=0.:
		cut(cx-395,cy+185,790,72,panel)
		txt(cx,cy+230,cap("spectate") if g.total==0 or g.wave<g.total else cap("waiting"),26,cyan,mono,.5,false,735)
		return
	var center_color=sights[int(g.opt.reticle)]
	if g.ads<.94:
		for i in 4:
			var d=Vector2.RIGHT.rotated(i*PI*.5)
			var p=mid+d*(9+minf(16.,float(g.wpn[g.mode].pel-1)*2.)+minf(25.,g.recoil*18))*(1.-g.ads)
			draw_line(p,p+d*10,Color("08142699"),5,true)
			draw_line(p,p+d*10,center_color,3.8 if g.opt.contrast else 2.4,true)
	draw_circle(mid,4,Color("001320aa"))
	draw_circle(mid,3.4 if g.opt.contrast else 2.5,center_color if g.ads<.72 else accent)
	if g.hit_t>0 or g.kill_t>0:
		for i in 4:
			var d=Vector2.RIGHT.rotated(i*PI*.5+PI*.25)
			draw_line(mid+d*9,mid+d*23,accent if g.kill_t>0 else paper,4,true)
	if g.overview:tactical()
