extends RefCounted
const Forge=preload("res://forge.gd")
const ice=Color("78faff38")
const hot=Color("ff250834")
const gold=Color("ff9c1938")
const white=Color("ece9df")
const steel=Color("6d8294")
const grey=Color("323e4c")
const black=Color("111923")
const soot=Color("202733")
const red=Color("fa3f10")
const X=Vector3.RIGHT
const Y=Vector3.UP
const Z=Vector3.BACK
static func drone(kind,mat):
	var f=Forge.new()
	var shell=[white,red,Color("202631"),Color("eae4d7")][kind]
	var core=[hot,gold,Color("fd40cf34"),hot][kind]
	f.box(Vector3(0,0,-.08),Vector3(.88,.81,.9),black,.23)
	f.tube(Z*.12,Z*.44,.44,grey,8,.35)
	f.tube(Z*.44,Z*.47,.318,core,12)
	f.tube(Z*.47,Z*.51,.275,black,12)
	f.tube(Z*.51,Z*.61,.21,red,12,.158)
	f.tube(Z*.61,Z*.63,.152,core,12)
	f.tube(Z*.63,Z*.641,.092,Color("fff0b535"),10)
	f.box(Vector3(0,.35,.08),Vector3(.67,.22,.85),shell,.081)
	f.box(Vector3(0,.47,.12),Vector3(.22,.038,.6),red,.012)
	f.box(Vector3(0,-.32,.08),Vector3(.66,.27,.68),shell,.092)
	f.tube(-Y*.43,-Y*.56,.22,black)
	f.tube(-Y*.56,-Y*.59,.19,core)
	for a in [-1,1]:
		f.frame(X*.5*a,Basis(Z,-a*.22))
		f.box(Vector3(.12*a,0,-.06),Vector3(.32,.54,.67),grey,.084)
		f.box(Vector3(.15*a,.19,0),Vector3(.36,.44,.84),shell,.10)
		f.box(Vector3(.16*a,.16,.414),Vector3(.22,.21,.046),black,.02)
		f.box(Vector3(.16*a,.16,.445),Vector3(.12,.068,.025),core)
		f.box(Vector3(.12*a,-.23,-.025),Vector3(.28,.29,.71),black,.045)
		f.tube(Vector3(.12*a,-.23,.27),Vector3(.12*a,-.23,.48),.113,steel,8)
		f.tube(Vector3(.12*a,-.23,.48),Vector3(.12*a,-.23,.5),.084,black,8)
		f.tube(Vector3(.12*a,-.23,.5),Vector3(.12*a,-.23,.51),.052,core,8)
		f.frame(Vector3(.42*a,0,-.31),Basis(Z,-a*.64))
		var h=[.88,.59,1.22,1.25][kind]
		f.box(Y*(h*.5),Vector3(.19,h,.44),shell,.07)
		f.box(Y*(h*.82),Vector3(.198,.13,.45),red,.022)
		f.box(Vector3(0,h*.53,.223),Vector3(.052,h*.59,.024),core)
		if kind>=2:
			f.frame(Vector3(.46*a,-.12,-.31),Basis(Z,a*.88))
			f.box(-Y*.44,Vector3(.17,.91,.35),shell,.042)
			f.box(Vector3(0,-.44,.18),Vector3(.046,.76,.024),core)
		if kind==3:
			f.frame(X*a*.84)
			f.box(X*.1*a,Vector3(.38,1.15,.85),red,.14)
			for k in 5:f.box(Vector3(.1*a,.35-k*.17,.42),Vector3(.18,.064,.03),core)
	return f.mesh(mat)
static func blaster(mode,mat):
	var f=Forge.new()
	var shell=white if mode==0 else red
	var stripe=red if mode==0 else white
	var led=ice if mode==0 else gold
	# Angular chassis, recessed side panels, luminous charge readout
	f.box(Vector3(0,0,-.14),Vector3(.151,.165,.67),soot,.026)
	f.box(Vector3(0,-.068,.068),Vector3(.145,.195,.32),grey,.036)
	f.box(Vector3(0,-.024,.188),Vector3(.146,.152,.117),black,.024)
	f.box(Vector3(0,.046,.017),Vector3(.159,.113,.39),shell,.021)
	f.box(Vector3(0,.022,.21),Vector3(.134,.098,.039),grey,.014)
	f.box(Vector3(0,.027,.233),Vector3(.109,.058,.013),black,.006)
	for k in 7:
		f.box(Vector3(-.039+.013*k,.026,.242),Vector3(.007,.028,.004),led,0,Basis(Z,-.2))
	f.box(Vector3(0,.028,-.287),Vector3(.169,.144,.228),grey,.017)
	f.box(Vector3(0,.046,-.42),Vector3(.126,.096,.17),black,.014)
	f.tube(Vector3(0,.027,-.47),Vector3(0,.027,-.61),.051,steel,12)
	f.tube(Vector3(0,.027,-.55),Vector3(0,.027,-.69),.065,black,12)
	for k in 3:
		f.tube(Vector3(0,.027,-.575-k*.032),Vector3(0,.027,-.582-k*.032),.066,led if k==0 else grey,12)
	f.box(Vector3(0,.11,-.071),Vector3(.083,.017,.508),black,.006)
	for k in 22:f.box(Vector3(0,.12,.17-k*.022),Vector3(.081,.01,.014),grey,.003)
	for a in [-1,1]:
		f.frame(Vector3(.078*a,.0,0))
		f.box(Vector3(0,-.029,.025),Vector3(.013,.062,.293),black,.006)
		f.box(Vector3(.006*a,-.027,.073),Vector3(.012,.036,.13),steel,.005)
		f.box(Vector3(.01*a,-.025,.07),Vector3(.008,.024,.094),soot,.003)
		f.box(Vector3(.001*a,.049,.138),Vector3(.009,.089,.033),stripe,.002,Basis(X,-.23))
		f.box(Vector3(.001*a,.049,.104),Vector3(.009,.089,.01),stripe,.002,Basis(X,-.23))
		for k in 5:f.box(Vector3(.001*a,.054,-.032-k*.025),Vector3(.016,.052,.013),black,.004,Basis(X,-.3))
		f.box(Vector3(.01*a,.012,-.29),Vector3(.023,.132,.224),shell,.009)
		f.box(Vector3(.022*a,.035,-.297),Vector3(.005,.04,.166),black)
		f.box(Vector3(.025*a,.035,-.291),Vector3(.005,.012,.145),led)
		for k in 3:
			f.tube(Vector3(0,.011,.158-k*.135),Vector3(.011*a,.011,.158-k*.135),.007,grey,6)
		if mode:
			f.tube(Vector3(-a*.012,-.018,-.36),Vector3(-a*.012,-.018,-.66),.047,soot,10)
			f.tube(Vector3(-a*.012,-.018,-.56),Vector3(-a*.012,-.018,-.581),.049,led,10)
	f.frame()
	f.box(Vector3(0,.13,.026),Vector3(.122,.032,.141),black,.009)
	f.box(Vector3(0,.144,.025),Vector3(.105,.023,.082),steel,.008)
	for a in [-1,1]:
		f.box(Vector3(.048*a,.188,.021),Vector3(.016,.101,.063),soot,.005,Basis(Z,a*.112))
		f.box(Vector3(.048*a,.18,.054),Vector3(.009,.018,.004),led)
	f.box(Vector3(0,.233,.021),Vector3(.099,.018,.064),grey,.007)
	f.box(Vector3(0,.224,.056),Vector3(.032,.006,.003),stripe)
	# Support hand, articulated glove and forearm
	f.tube(Vector3(-.38,-.37,.19),Vector3(-.124,-.112,-.23),.102,grey,10,.072)
	f.tube(Vector3(-.285,-.27,.031),Vector3(-.164,-.15,-.172),.104,shell,9,.083)
	f.tube(Vector3(-.192,-.174,-.121),Vector3(-.18,-.162,-.14),.091,stripe,9)
	f.tube(Vector3(-.166,-.146,-.17),Vector3(-.121,-.111,-.23),.085,black,9)
	f.box(Vector3(-.069,-.091,-.26),Vector3(.132,.126,.176),soot,.038)
	for k in 4:
		f.box(Vector3(-.103,-.057,-.199-k*.039),Vector3(.071,.087,.038),black,.012,Basis(Z,.35))
		f.box(Vector3(-.131,-.047,-.199-k*.039),Vector3(.022,.05,.031),grey,.009,Basis(Z,.38))
	f.box(Vector3(-.122,-.009,-.224),Vector3(.045,.047,.124),grey,.015,Basis(X,.33))
	f.box(Vector3(.043,-.102,.135),Vector3(.119,.176,.162),black,.032)
	f.tube(Vector3(.09,-.167,.135),Vector3(.285,-.29,.34),.091,soot,10,.117)
	return f.mesh(mat)

