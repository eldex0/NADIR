extends RefCounted
# Compact static geometry. Each batch shares one material and one draw call.
var v:=PackedVector3Array()
var n:=PackedVector3Array()
var c:=PackedColorArray()
var idx:=PackedInt32Array()
var origin:=Vector3.ZERO
var basis:=Basis.IDENTITY
func frame(p=Vector3.ZERO,b=Basis.IDENTITY):
	origin=p
	basis=b

func face(points:Array,normal:Vector3,color:Color):
	var start=v.size()
	var rev=(points[1]-points[0]).cross(points[2]-points[0]).dot(normal)>0
	for p in points:
		v.append(origin+basis*p)
		n.append(basis*normal)
		c.append(color)
	for i in range(2,points.size()):
		idx.append(start)
		idx.append(start+i if rev else start+i-1)
		idx.append(start+i-1 if rev else start+i)

func box(pos:Vector3,size:Vector3,color:Color,bevel=0.0,rot=Basis.IDENTITY):
	var h=size*.5
	var d=minf(bevel,minf(h.x,minf(h.y,h.z))*.96)
	var s=h-Vector3.ONE*d
	for i in 3:
		var j=(i+1)%3
		var k=(i+2)%3
		var u=rot[j]*s[j]
		var w=rot[k]*s[k]
		for a in [-1,1]:
			var cen=pos+rot[i]*h[i]*a
			face([cen-u-w,cen+u-w,cen+u+w,cen-u+w],rot[i]*a,color)
			if d<=0: continue
			for b in [-1,1]:
				var p=cen+u*b
				var q=pos+rot[i]*s[i]*a+rot[j]*h[j]*b
				face([p-w,p+w,q+w,q-w],(rot[i]*a+rot[j]*b)*.7071,color)
	if d<=0:return
	for x in [-1,1]:
		for y in [-1,1]:
			for z in [-1,1]:
				var p=pos+rot*(s*Vector3(x,y,z))
				face([p+rot.x*x*d,p+rot.y*y*d,p+rot.z*z*d],rot*Vector3(x,y,z).normalized(),color)

func tube(a:Vector3,b:Vector3,r:float,col:Color,sides=12,r2=-1.0):
	var ax=(b-a).normalized()
	var u=ax.cross(Vector3.UP if abs(ax.y)<.95 else Vector3.FORWARD).normalized()
	var w=ax.cross(u)
	var cap1=[]
	var cap2=[]
	if r2<0:r2=r
	for i in sides:
		var t=TAU*i/sides
		var q=u*cos(t)+w*sin(t)
		cap1.append(a+q*r)
		cap2.append(b+q*r2)
	face(cap1,-ax,col)
	face(cap2,ax,col)
	for i in sides:
		var j=(i+1)%sides
		face([cap1[i],cap1[j],cap2[j],cap2[i]],((cap1[i]+cap1[j])*.5-a).normalized(),col)
var tags=PackedVector2Array()
func tag(id):
	while tags.size()<v.size():tags.append(Vector2(float(id),0.))
func mesh(mat):
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	if not tags.is_empty():
		tag(0)
		arrays[Mesh.ARRAY_TEX_UV2]=tags
	arrays[Mesh.ARRAY_VERTEX]=v
	arrays[Mesh.ARRAY_NORMAL]=n
	arrays[Mesh.ARRAY_COLOR]=c
	arrays[Mesh.ARRAY_INDEX]=idx
	var m=ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	m.surface_set_material(0,mat)
	return m
func make(parent,mat):
	var obj=MeshInstance3D.new()
	obj.mesh=mesh(mat)
	parent.add_child(obj)
	return obj
