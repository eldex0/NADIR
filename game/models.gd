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
static func human(kind,mat):
	var f=Forge.new()
	var suit=[Color("d8d2c4"),Color("46556a"),Color("20262f")][kind]
	var plate=[steel,Color("2f3a48"),black][kind]
	var glow=[Color("69ecff"),Color("ffaf46"),Color("ff552e")][kind]
	# Legs, boots and kneepads
	for a in [-1,1]:
		f.box(Vector3(.13*a,.07,-.03),Vector3(.23,.15,.36),black,.035)
		f.box(Vector3(.13*a,.27,0),Vector3(.18,.32,.2),plate,.04)
		f.box(Vector3(.13*a,.105,-.095),Vector3(.225,.068,.27),steel,.018)
		f.box(Vector3(.13*a,.38,-.1),Vector3(.17,.18,.1),suit,.034)
		f.tag(1 if a<0 else 2)
		f.tube(Vector3(.13*a,.39,0),Vector3(.13*a,.86,0),.108,plate,8,.132)
		f.box(Vector3(.13*a,.64,-.064),Vector3(.21,.31,.16),suit,.045)
		f.box(Vector3(.13*a,.78,0),Vector3(.23,.2,.25),suit,.05)
		f.box(Vector3(.13*a,.42,-.13),Vector3(.17,.26,.06),plate,.02)
		f.box(Vector3(.13*a,.64,-.149),Vector3(.115,.031,.023),glow)
		f.tag(3 if a<0 else 4)
	# Hips, chest and backpack
	f.box(Vector3(0,.94,0),Vector3(.44,.2,.27),plate,.05)
	f.box(Vector3(0,1.19,0),Vector3(.5,.44,.3),suit,.07)
	f.box(Vector3(0,1.2,-.16),Vector3(.42,.34,.06),plate,.03)
	f.box(Vector3(0,1.26,-.2),Vector3(.2,.11,.02),glow)
	f.box(Vector3(.16,1.09,-.17),Vector3(.1,.06,.03),black)
	f.box(Vector3(0,1.2,.2),Vector3(.42,.44,.2),plate,.05)
	f.box(Vector3(0,1.31,.31),Vector3(.3,.1,.04),black)
	for a in [-1,1]:f.box(Vector3(.14*a,1.2,.32),Vector3(.06,.28,.03),glow)
	for a in [-1,1]:
		f.box(Vector3(.206*a,.997,-.095),Vector3(.121,.15,.19),grey,.025)
		f.box(Vector3(.206*a,1.035,-.196),Vector3(.082,.036,.023),steel)
	f.box(Vector3(0,1.395,0),Vector3(.38,.095,.33),plate,.04)
	f.box(Vector3(0,1.218,-.2),Vector3(.32,.021,.022),black)
	f.tag(5)
	# Shoulders, arms and gloves
	for a in [-1,1]:
		f.box(Vector3(.32*a,1.33,0),Vector3(.19,.19,.28),plate,.06)
		var elbow=Vector3(.335*a,1.064,.008 if a>0 else -.132)
		var hand=Vector3(.19,.97,-.272) if a>0 else Vector3(.119,1.,-.51)
		f.tube(Vector3(.32*a,1.31,0),elbow,.092,suit,8)
		f.tube(elbow,hand,.079,plate,8,.06)
		f.box(elbow,Vector3(.147,.14,.164),grey,.032)
		f.box(hand,Vector3(.135,.137,.16),black,.03)
		f.box(Vector3(.409*a,1.34,.005),Vector3(.025,.056,.16),glow,.01)
	f.tag(6)
	# Neck, head, helmet and visor
	f.tube(Vector3(0,1.42,0),Vector3(0,1.5,0),.07,plate,8)
	f.box(Vector3(0,1.58,0),Vector3(.24,.24,.24),Color("c99a72"),.06)
	f.box(Vector3(0,1.63,.01),Vector3(.31,.28,.31),suit,.08)
	f.box(Vector3(0,1.58,-.15),Vector3(.25,.14,.06),plate,.03)
	f.box(Vector3(0,1.58,-.185),Vector3(.19,.09,.02),glow)
	f.box(Vector3(0,1.73,-.06),Vector3(.2,.06,.18),plate,.02)
	f.box(Vector3(.1,1.705,-.1),Vector3(.03,.03,.03),glow)
	for a in [-1,1]:
		f.box(Vector3(.15*a,1.603,.018),Vector3(.059,.161,.136),plate,.019)
		f.box(Vector3(.154*a,1.637,-.055),Vector3(.047,.036,.015),glow)
	f.box(Vector3(0,1.658,-.15),Vector3(.297,.048,.128),plate,.019)
	f.tag(7)
	# Equipment
	f.frame(Vector3(.19,1.02,-.3),Basis(Vector3.UP,-.12))
	f.box(Vector3(0,0,.1),Vector3(.09,.15,.46),soot,.02)
	f.box(Vector3(0,.05,-.12),Vector3(.07,.08,.2),black,.015)
	f.tube(Vector3(0,.01,-.22),Vector3(0,.01,-.52),.026,steel,8)
	f.tube(Vector3(0,.01,-.5),Vector3(0,.01,-.54),.03,glow,8)
	f.box(Vector3(0,-.1,.02),Vector3(.06,.14,.1),black,.02)
	f.box(Vector3(0,.085,.02),Vector3(.07,.04,.16),glow)
	f.frame()
	f.tag(6)
	return f.mesh(mat)
static func blaster(mode,mat,s0=null,s1=null,s2=null):
	var f=Forge.new()
	var shell=white if mode==0 else red
	var stripe=red if mode==0 else white
	var led=ice if mode==0 else gold
	if s0!=null:
		shell=s0
		stripe=s1
		led=s2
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
