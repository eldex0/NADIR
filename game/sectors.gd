extends RefCounted
# Per-sector architecture. All static parts are baked into the arena's shared mesh.
const U=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const BLACK=Color("111923")
const STEEL=Color("354053")
const WHITE=Color("ede9d9")
# Deck, cladding, trim, emissive strips, sky horizon, sky zenith, direct light, ambient light.
const PALETTES=[
	[],
	["455766","21515c","d3ab52","68ffe4","80dcd8","073459","ffd9ad","89e5ff"],
	["998078","795853","e9a23c","ff6b22","ffa663","6b5562","ffbe7a","c4cce1"],
	["3e3948","532636","be1939","ff274c","de4960","1c1636","ff8174","b9b1ff"],
	["b39b7d","b8a181","365e76","7beaff","ffe2ab","4476ad","ffdda3","ccdfff"],
	["554844","663927","d96a18","ff9228","c04c28","351d29","ffac62","a5b0d7"],
	["354460","23365c","5d8cee","4dcfff","535cbb","0c1028","a4caff","879cff"],
	["586977","657984","ddbd37","c2faff","86a9bc","19243f","b9d1f6","c1daed"],
	["3b3e50","3b2c57","8c5aab","f56eff","ac58db","241659","ffa7e5","acafff"],
	["c1bba8","e5e3d6","d49b44","fff2a1","ffddc3","517acb","ffddaf","d4e4ff"]
]
# Each row represents a cover footprint: x, z, width, depth, height. Coordinates in metres.
# Mirrored pairs are used only where both routes actually have the same topology.
static func plan(id):
	var rows=[]
	match id:
		1: # Pod clusters, with a central hive and offset lanes.
			rows=[[0,0,4,4,4.6],[-14,-13,4,4,3.8],[14,13,4,4,3.8]]
			for a in [-1,1]:
				for p in [[6,7,3,3,2.4],[9,-4,4,4,3.6],[15,1,3,3,1.3],[15,7,3,3,2.7],[5,-13,4,4,1.4],[12,-15,3,3,3.5]]:
					rows.append([a*p[0],a*p[1],p[2],p[3],p[4]])
		2: # Three breaks in a fractured diagonal causeway.
			rows=[[-15,9,7,3,2],[-7,5,4,3,1.1],[2,4,6,3,2.5],[13,1,9,3,1.3],[-13,-5,4,8,2.9],[-6,-10,5,3,2.1],[5,-9,4,6,1.25],[15,-14,6,3,2.3],[8,12,4,5,1.3],[-9,16,5,2,1.15],[1,-17,4,2,1.2],[-2,-3,2,3,1.15]]
		3: # Open boss pit, interrupted inner and outer rings.
			for i in 4:
				var b=Basis(U,i*PI*.5)
				for p in [[5,7,4,2,1.25],[13,4,3,4,3.4],[13,-13,4,4,2.2],[4,-16,3,2,1.25]]:
					var v=b*Vector3(p[0],0,p[1])
					var s=(b*Vector3(p[2],p[4],p[3])).abs()
					rows.append([roundf(v.x),roundf(v.z),roundf(s.x),roundf(s.z),p[4]])
		4: # Fortified gatehouses, two courtyards, three entrances.
			for a in [-1,1]:
				rows.append_array([[a*5,5,4,5,5.2],[a*12,6,10,2,2.35],[a*11,14,2.5,4,1.24],[a*15,-4,4,5,4],[a*7,-10,7,2,3.4],[a*14,-15,3,3,1.3]])
			rows.append_array([[0,-3,6,3,1.15],[0,-16,4,3,1.1]])
		5: # Smelting vats and winding conveyor belts.
			rows=[[-11,13,4,4,3.8],[-11,3,4,4,3.8],[-11,-7,4,4,3.8],[12,7,5,5,4.5],[12,-9,5,5,4.5],[-4,8,9,2,1.2],[3,0,2.5,9,2.8],[-4,-3,2,5,1.3],[-4,-14,9,2,1.4],[11,15,7,2,1.2],[18,0,2,6,1.1],[-18,-3,2,6,1.3],[5,-16,3,3,2.2]]
		6: # Alternating server aisles with cross passages.
			for i in 4:
				var x=-15+i*10
				var offset=-2 if i%2 else 2
				for z in [-12,0,12]:rows.append([x,z+offset,2.6,6,4.4 if (z==0 or i%2==0) else 2.85])
			rows.append_array([[0,-9,4,2,1.2],[10,7,3,2,1.15],[-10,-4,3,2,1.15],[0,6,3,2,1.2]])
		7: # Exposed wind farm. Short, staggered storm barriers.
			rows=[[-14,-14,5,2,1.1],[9,-14,6,2,1.1],[-6,-6,6,2,1.2],[16,-6,3,4,2.65],[-16,0,3,4,2.65],[6,1,7,2,1.2],[-8,8,7,2,1.1],[14,11,5,2,1.2],[-15,16,3,3,1.1],[1,-18,3,2,1.25]]
		8: # Four quadrants, each with a gap leading to the reactor.
			for a in [-1,1]:
				for b in [-1,1]:
					rows.append_array([[a*6,b*6,3,3,4.6],[a*14,b*11,6,2,2.3],[a*11,b*15,2,4,1.25],[a*17,b*4,2,5,1.35]])
			rows.append_array([[0,-12,5,2,1.15],[0,9,4,2,1.15]])
		9: # Summit. Long approaches framing the last arena.
			for a in [-1,1]:
				rows.append_array([[a*9,13,3,5,2.4],[a*5,8,3,2,1.15],[a*15,5,3,6,3.7],[a*9,-3,3,4,2.85],[a*15,-12,3,4,3.7],[a*5,-13,5,2,1.3],[a*17,15,3,2,1.1]])
	return rows

var f
var id
var deck
var shell
var trim
var light

func build(arena):
	id=arena.sector
	f=arena.f
	var p=PALETTES[id]
	deck=Color(p[0])
	shell=Color(p[1])
	trim=Color(p[2])
	light=Color(p[3])
	light.a=.2
	var env=arena.world.environment
	var sky=env.sky.sky_material
	sky.set_shader_parameter("sector",id)
	sky.set_shader_parameter("horizon",Color(p[4]))
	sky.set_shader_parameter("zenith",Color(p[5]))
	arena.sun.light_color=Color(p[6])
	arena.sun.rotation_degrees=Vector3(-[0,42,22,32,55,28,47,38,61,23][id],120+id*39,0)
	arena.sun.light_energy=1.05 if id in [3,5,6,8] else 2.18
	env.ambient_light_color=Color(p[7])
	env.ambient_light_energy=.79
	env.fog_light_color=Color(p[4])
	env.fog_density=.009 if id==7 else .004
	env.glow_intensity=.53
	arena.floor_tiles(deck,trim,light)
	for i in 4:
		var b=Basis(U,i*PI*.5)
		f.frame(b*Vector3(0,0,-22),b)
		arena.solid(b*Vector3(0,4,-22.3),(b*Vector3(45,10,.6)).abs())
		perimeter(i)
		arena.label("%02d"%(id+1),b*Vector3(0,1.55,-21.81),i*PI*.5,1.16,WHITE)
	f.frame()
	for row in plan(id):
		var pos=Vector3(row[0],0,row[1])
		var size=Vector3(row[2],row[4],row[3])
		arena.blocks.append([pos,size])
		arena.solid(pos+U*size.y*.5,size)
		cover(pos,size)
	landmarks(arena)
	f.frame()
func cover(p,s):
	var h=s.y
	var center=p+U*h*.5
	f.box(center,s,shell,.14)
	f.box(p+U*.16,Vector3(s.x+.06,.32,s.z+.06),BLACK,.05)
	f.box(p+U*(h-.10),Vector3(s.x+.04,.2,s.z+.04),trim,.06)
	if id in [1,5,8] and s.x==s.z and h>2.:
		f.tube(p+U*h,p+U*(h+.04),s.x*.45,BLACK,12)
		f.tube(p+U*(h+.04),p+U*(h+.07),s.x*.36,light,12)
	for i in 4:
		var w=s.x if i%2==0 else s.z
		var d=s.z if i%2==0 else s.x
		var b=Basis(U,i*PI*.5)
		f.frame(p+b*Z*d*.5,b)
		f.box(Vector3(0,h*.5,.014),Vector3(w-.41,h-.57,.05),STEEL if id in [2,7,9] else BLACK)
		f.box(Vector3(0,h-.34,.06),Vector3(w-.54,.072,.076),light)
		if id==6 and h>2.:
			for j in 9:
				var y=.42+j*(h-.95)/9.
				f.box(Vector3(0,y,.045),Vector3(w-.55,.09,.04),STEEL)
				for k in 3:f.box(Vector3(-w*.5+.4+k*.22,y,.078),Vector3(.1,.058,.02),light if (k+j)%4 else trim)
		elif id==1 and h>2.:
			for a in [-1,1]:
				var q=Vector3(a*w*.21,h*.5,.04)
				f.tube(q,q+Z*.09,w*.2,trim,6)
				f.tube(q+Z*.09,q+Z*.1,w*.155,BLACK,6)
				f.tube(q+Z*.1,q+Z*.11,w*.076,light,6)
		elif id in [5,8] and h>2.:
			for k in 6:f.box(Vector3((k-2.5)*(w-.7)/6.,h*.46,.058),Vector3(.103,h*.53,.04),light)
		else:
			var n=maxi(2,roundi(w*.88))
			for j in n:
				var dx=(w-.55)/n
				f.box(Vector3((j-(n-1)*.5)*dx,h*.48,.06),Vector3(dx-.08,h-.91,.06),trim if j==0 else shell,.035)
	f.frame()
func perimeter(i):
	f.box(Vector3(0,.52,-.22),Vector3(44,1.04,.63),shell,.06)
	f.box(Vector3(0,1.07,-.2),Vector3(44,.11,.68),trim)
	f.box(Vector3(0,1.13,-.25),Vector3(4,2.24,.65),BLACK,.08)
	f.box(Vector3(0,2.23,-.25),Vector3(4.05,.08,.72),light)
	for j in range(-20,21,4):
		if j==0:continue
		f.box(Vector3(j,.78,.12),Vector3(3.47,.07,.07),light)
		f.box(Vector3(j,.25,.12),Vector3(3.52,.28,.08),BLACK)
		var h=6.+abs(j*3+i*8)%9
		match id:
			1:
				for k in range(2,7):
					var p=Vector3(j+(k%2)*2,k*3.46,-5)
					f.tube(p-Z*4,p,2.22,shell,6)
					f.tube(p,p+Z*.13,2.1,trim,6)
					f.tube(p+Z*.13,p+Z*.17,1.98,BLACK,6)
					f.tube(p+Z*.17,p+Z*.2,1.4,light if (j+k+i)%5==0 else STEEL,6)
			2:
				var p=Vector3(j,-10,-6)
				var q=Vector3(j+sin(j)*4,h-4,-6-abs(j)*.25)
				f.tube(p,q,4.2,shell,5,2.2)
				f.tube(q,q+U*.4,2.28,trim,5,1.9)
				f.tube(q,q+Vector3(1,7,-1),.13,BLACK,6)
			3:
				for k in 6:
					f.box(Vector3(j,k*1.1+2,-4-k),Vector3(3.96,2.1,2.3),shell)
					f.box(Vector3(j,k*1.1+2.7,-2.83-k),Vector3(3.75,.084,.08),light)
				if j%8==0:
					f.box(Vector3(j,7,-12),Vector3(3.,21,4),BLACK,.28)
					f.box(Vector3(j,13,-9.94),Vector3(.32,8,.12),light)
			4:
				var tower=j%12==0
				h=15. if tower else 8.
				f.box(Vector3(j,h*.5-2,-3),Vector3(4,h+4,4),shell,.12)
				f.box(Vector3(j,h-.72,-3),Vector3(4.35,1.4,4.6),WHITE,.1)
				for k in [-1,1]:f.box(Vector3(j+k,h+.36,-2),Vector3(1.05,.94,2),shell)
				if tower:
					f.box(Vector3(j,h-5,-.87),Vector3(2.4,7,.2),trim)
					f.box(Vector3(j,h-4,-.73),Vector3(.52,4.4,.08),WHITE)
				else:f.box(Vector3(j,4,-.95),Vector3(.36,2.85,.1),BLACK)
			5:
				var p=Vector3(j,0,-6)
				f.tube(p-U*3,p+U*h,1.88,shell,12,1.39)
				for k in 5:
					var v=p+U*(h-1.6*k)
					f.tube(v,v+U*.4,1.72,light if k%2==0 else BLACK,12)
				f.tube(p+U*h,p+U*(h+6),1.25,STEEL,10,.88)
			6:
				f.box(Vector3(j,10,-4),Vector3(3.9,25,4),BLACK,.12)
				for k in 15:
					f.box(Vector3(j,1+k*1.4,-1.92),Vector3(3.36,.9,.13),shell)
					f.box(Vector3(j-.87,1+k*1.4,-1.83),Vector3(1.4,.06,.09),light)
				f.box(Vector3(j+1.93,9,-1.78),Vector3(.08,19,.15),light)
			7:
				if j%8==0:
					f.tube(Vector3(j,-8,-18),Vector3(j,5,-18),4.3,STEEL,6,2.8)
					f.tube(Vector3(j,5,-18),Vector3(j,12,-18),.21,trim)
			8:
				h=9.+cos(j*.3)*3
				f.box(Vector3(j,h*.5-2,-5),Vector3(3.3,h+4,4),shell,.24)
				f.box(Vector3(j,h*.5,-2.96),Vector3(.27,h,.1),light)
				f.box(Vector3(j,h,-5),Vector3(3.46,.36,4.13),trim)
			9:
				h=7.+cos(j*.35)*5
				var p=Vector3(j,0,-6)
				f.tube(p-U*10,p+U*h,2.5,shell,4,1.33)
				f.tube(p+U*h,p+U*(h+5),1.35,trim,4,.02)
				f.tube(p+U*(h-2),p+U*(h-1.5),1.57,light,4)
# Segmented circular structures, used as upright portals and orbital tracks.
func ring(mesh,p,b,r,width,col,n=48):
	var step=TAU/n
	for j in n:
		var rot=b*Basis(Z,j*step)
		mesh.box(p+rot*U*r,Vector3(2*r*tan(step*.5)*.995,width,width),col,0.,rot)
func landmarks(arena):
	match id:
		1:
			for a in [-1,1]:
				for j in 3:
					var p=Vector3(11*a,11+j*.7,-13+13*j)
					f.tube(p,p+U*13,3.8,shell,6,5.)
					f.tube(p-U*.4,p,3.65,light,6)
					f.tube(p-U*.62,p-U*.4,3.2,BLACK,6)
			ring(f,Vector3(0,8,-25),Basis.IDENTITY,6,.45,light,6)
		2:
			for a in [-1,1]:
				var p=Vector3(a*8,0,-26)
				f.box(p+U*6,Vector3(2.5,19,4),STEEL,.1,Basis(Z,-a*.34))
				f.box(p+U*6+Z*2,Vector3(.27,18,.2),light,0,Basis(Z,-a*.34))
				f.box(p+U*14+X*a*5,Vector3(14,2,4),trim,.15,Basis(Z,a*.24))
			for j in range(-21,22):
				var x=j*.55
				f.box(Vector3(x,.026,j),Vector3(3.4,.022,1.04),BLACK)
				f.box(Vector3(x,.042,j),Vector3(2.7,.02,.4),light)
				for a in [-1,1]:f.box(Vector3(x+a*1.5,.052,j),Vector3(.14,.02,.95),trim)
		3:
			for a in [-1,1]:
				var p=Vector3(0,8,a*25)
				ring(f,p,Basis.IDENTITY,8.5,1.7,BLACK)
				ring(f,p-Z*a,Basis.IDENTITY,8.3,.28,light)
				ring(f,p,Basis.IDENTITY,5.4,.38,trim)
				f.tube(p-Z,p+Z,3.2,STEEL,12)
				f.tube(p-Z*1.1,p+Z*1.1,1.87,light,12)
				f.tube(p-Z*1.3,p+Z*1.3,.8,BLACK,10)
		4:
			for a in [-1,1]:
				var p=Vector3(0,0,26*a)
				f.box(p+U*5,Vector3(10,11,5),shell,.16)
				f.box(p+U*9,Vector3(11,2,6),WHITE,.1)
				f.box(p+U*3,Vector3(6,7,5.25),BLACK,.16)
				for j in range(-2,3):f.box(p+U*3+X*j,Vector3(.84,6.8,5.4),trim,.08)
				for j in [-1,1]:f.box(p+U*7.1+X*j*2,Vector3(3.8,.18,5.4),light)
		5:
			for j in [-14,0,14]:
				f.box(Vector3(0,13,j),Vector3(54,1.15,3.8),STEEL,.075)
				for a in [-1,1]:
					f.tube(Vector3(-27,12,j+a),Vector3(27,12,j+a),.63,trim)
					f.box(Vector3(0,11.38,j+a),Vector3(48,.085,.38),light)
				for x in [-12,0,12]:
					var p=Vector3(x,10,j)
					f.tube(p,p+U*3,1.8,BLACK,12,1.3)
					f.tube(p-U*.2,p,1.38,light,12)
		6:
			for j in range(-4,5):
				f.box(Vector3(j*5,16,0),Vector3(4.9,.45,46),BLACK)
				f.box(Vector3(j*5,15.72,0),Vector3(.19,.12,45),light)
			for j in [-17,-6,6,17]:
				f.box(Vector3(0,14,j),Vector3(47,2,.61),shell)
				for a in [-1,1]:f.box(Vector3(a*14,13,j),Vector3(14,.14,.72),light)
		7:
			arena.turbines()
			arena.storm()
		8:
			for i in 3:
				var moving=arena.Forge.new()
				var r=6.+i*2.7
				ring(moving,Vector3.ZERO,Basis.IDENTITY,r,.91,STEEL)
				ring(moving,Vector3.ZERO,Basis.IDENTITY,r-.54,.16,light)
				for j in 8:
					var b=Basis(Z,j*PI*.25)
					moving.box(b*U*r,Vector3(1.5,1.34,1.34),trim,.08,b)
				var orbit=moving.make(arena,arena.mat)
				orbit.position=U*17
				orbit.rotation=Vector3(1.18,i*1.82,0)
				arena.wind.append(orbit)
			f.tube(U*12,U*19,3.2,light,8,2.1)
			for j in 4:
				ring(f,Vector3.ZERO,Basis(X,PI*.5),4+j*4,.09,light,64)
		9:
			for j in [-1,1]:
				var p=Vector3(0,9,j*28)
				ring(f,p,Basis.IDENTITY,11.5,1.24,WHITE)
				ring(f,p,Basis.IDENTITY,10.6,.47,trim)
				ring(f,p,Basis.IDENTITY,9.86,.13,light)
				for a in [-1,1]:
					f.tube(p+X*a*6-U*11,p+X*a*6+U*16,2.5,WHITE,4,.04)
					f.tube(p+X*a*12-U*11,p+X*a*12+U*26,3.5,trim,4,.03)
			for j in 3:ring(f,U*.038,Basis(X,PI*.5),5+j*.29,.064,trim,64)

