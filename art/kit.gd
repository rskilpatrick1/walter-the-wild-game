extends RefCounted
# Batch each group of rigid shapes into one mesh. Dimensions for ellipsoids
# are radii. Boxes and the length of a cylinder use full dimensions.
const Paint = preload("res://art/paint.gdshader")
static var materials := {}
static var primitives := {}
static var grain: ImageTexture
static func paper() -> ImageTexture:
	if not grain:
		var noise:=FastNoiseLite.new()
		noise.seed=7126
		noise.frequency=.034
		noise.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		noise.fractal_octaves=3
		var img:=noise.get_seamless_image(256,256,false,false,.16)
		img.generate_mipmaps()
		grain=ImageTexture.create_from_image(img)
	return grain
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var indices := PackedInt32Array()

static func material(kind: int) -> ShaderMaterial:
	if not materials.has(kind):
		var mat := ShaderMaterial.new()
		if kind==6:
			mat.shader=preload("res://art/clearance.gdshader")
		else:
			mat.shader = Paint
			mat.set_shader_parameter("brush",paper())
			mat.set_shader_parameter("surface", kind)
		materials[kind] = mat
	return materials[kind]

func append(key: String, pos: Vector3, size: Vector3, tint: Color, angles: Vector3) -> void:
	var data: Array = primitives[key]
	var pts: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var ns: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var ids: PackedInt32Array = data[Mesh.ARRAY_INDEX]
	var offset := vertices.size()
	var basis := Basis.from_euler(angles)
	var trans := Transform3D(basis.scaled_local(size),pos)
	var norm_basis := basis.scaled_local(Vector3.ONE / size)
	vertices.append_array(trans * pts)
	for normal in ns:
		normals.append((norm_basis * normal).normalized())
		colors.append(tint)
	for index in ids:
		indices.append(index + offset)

func ball(p: Vector3, radii: Vector3, c: Color, rot := Vector3.ZERO, sides := 10) -> void:
	var key := "sphere%d" % sides
	if not primitives.has(key):
		var sphere := SphereMesh.new()
		sphere.radius = 1
		sphere.height = 2
		sphere.radial_segments = sides
		sphere.rings = sides / 2 - 1
		primitives[key] = sphere.get_mesh_arrays()
	append(key,p,radii,c,rot)

func box(p: Vector3, sz: Vector3, c: Color, rot := Vector3.ZERO) -> void:
	if not primitives.has("block"):
		primitives.block = BoxMesh.new().get_mesh_arrays()
	append("block",p,sz,c,rot)

func tube(p: Vector3, radius: float, height: float, c: Color, rot := Vector3.ZERO, taper := 1., sides := 12) -> void:
	var key := "trunk%d_%f" % [sides,taper]
	if not primitives.has(key):
		var tube_mesh := CylinderMesh.new()
		tube_mesh.height = 1
		tube_mesh.bottom_radius = 1
		tube_mesh.top_radius = taper
		tube_mesh.radial_segments = sides
		tube_mesh.rings = 0
		primitives[key] = tube_mesh.get_mesh_arrays()
	append(key,p,Vector3(radius,height,radius),c,rot)

func star(p: Vector3, r: float, depth: float, tint: Color) -> void:
	# A raised central facet gives the star a cut-glass face.
	for side in [-1,1]:
		for i in 10:
			var a := i*PI/5
			var b := (i+1)*PI/5
			var v := Vector3(sin(a),cos(a),0) * r * (1. if i%2==0 else .51)
			var w := Vector3(sin(b),cos(b),0) * r * (.51 if i%2==0 else 1.)
			var center := Vector3(0,0,depth*side)
			var n := (w-center).cross(v-center).normalized()*float(side)
			for pt in [center,v,w]:
				indices.append(vertices.size())
				vertices.append(p+pt)
				colors.append(tint)
				normals.append(n)

func paw(p: Vector3, s: float, tint: Color) -> void:
	ball(p+Vector3(0,-.17,0)*s,Vector3(.47,.34,.14)*s,tint)
	for i in 4:
		var a := (i-1.5)*.62
		ball(p+Vector3(.62*sin(a),.62*cos(a)-.1,0)*s,Vector3(.144,.18,.13)*s,tint,Vector3(0,0,-a*.48))

func mesh(kind := 0) -> ArrayMesh:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=vertices
	data[Mesh.ARRAY_NORMAL]=normals
	data[Mesh.ARRAY_COLOR]=colors
	data[Mesh.ARRAY_INDEX]=indices
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	result.surface_set_material(0,material(kind))
	return result

func mount(parent: Node3D, kind := 0) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh(kind)
	parent.add_child(item)
	return item
# A sweep between joints. By using caps only on exposed ends we save
# geometry in dense crowns and root networks.
func limb(a:Vector3,b:Vector3,r:float,tip:float,c:Color,sides:=7) -> void:
	var d:=b-a
	if d.length_squared()<.000001: return
	var basis:=Basis(Quaternion(Vector3.UP,d.normalized()))
	var k:=vertices.size()
	for j in sides:
		var u:=j*TAU/sides
		var v:=basis*Vector3(cos(u),0,sin(u))
		var n:=(v+d.normalized()*(r-tip)/d.length()).normalized()
		var value:=c.darkened(.058+.055*sin(j*7.32))
		vertices.append(a+r*v)
		vertices.append(b+tip*v)
		colors.append(value.darkened(.06))
		colors.append(value)
		normals.append(n)
		normals.append(n)
		var l:=k+j*2
		var h:=k+((j+1)%sides)*2
		indices.append_array(PackedInt32Array([l,h,l+1,h,h+1,l+1]))

# Folded leaf with a bright midrib. The tinted surfaces are two sided.
func leaf(a:Vector3,b:Vector3,width:float,c:Color,roll:=0.) -> void:
	var d:=b-a
	if d.length_squared()<.000001: return
	var axis:=d.normalized()
	var side:=axis.cross(Vector3.UP if absf(axis.y)<.98 else Vector3.FORWARD).normalized().rotated(axis,roll)
	var up:=side.cross(axis)
	var mid:=a+d*.46
	var k:=vertices.size()
	var color:=Color(c,.42)
	vertices.append_array(PackedVector3Array([a,mid-side*width,b,mid+side*width,mid+width*.26*up]))
	normals.append_array(PackedVector3Array([up,(up-side*.49).normalized(),(up+axis*.22).normalized(),(up+side*.49).normalized(),up]))
	colors.append_array(PackedColorArray([color.darkened(.32),color.darkened(.13),color.lightened(.08),color,color.lightened(.05)]))
	indices.append_array(PackedInt32Array([k,k+1,k+4,k+1,k+2,k+4,k+2,k+3,k+4,k+3,k,k+4]))

func foliage_ball(p:Vector3,radii:Vector3,c:Color,angle:float) -> void:
	var begin:=vertices.size()
	ball(p,radii,Color(c,.76),Vector3(.18,angle,.11),8)
	for j in range(begin,vertices.size()):
		var v:=vertices[j]-p
		vertices[j]=p+v*(1.+.105*sin(v.x*7.31+v.y*4.36+v.z*11.7))
		var h:=clampf(.51+v.y/radii.y*.52,0.,1.)
		colors[j]=Color(c.darkened(.39*(1.-h)).lightened(.041*h),.76)

# Swept elliptical profile. Project the outward direction onto the plane
# perpendicular to the tangent, so each lock follows the curve of the skull.
func lock(a:Vector3,b:Vector3,d:Vector3,out:Vector3,width:float,thick:float,c:Color) -> void:
	var base:=vertices.size()
	const N=10
	for i in 11:
		var t:=float(i)*.1
		var p:=a.lerp(b,t).lerp(b.lerp(d,t),t)
		var v:=(b-a).lerp(d-b,t).normalized()
		var side:=v.cross(out).normalized()
		var up:=side.cross(v)
		var r:=maxf(.012,pow(sin(PI*t),.71)*(1.28-.63*t))
		for j in N:
			var u:=TAU*j/N
			var normal:=(side*cos(u)/width+up*sin(u)/thick).normalized()
			vertices.append(p+r*(side*width*cos(u)+up*thick*sin(u)))
			normals.append((normal+v*(t-.5)*1.38).normalized())
			colors.append(c.lightened(.094*maxf(sin(u),0.)).darkened(.115*t))
			if i>0:
				var k:=base+i*N+j
				var h:=base+i*N+(j+1)%N
				indices.append_array(PackedInt32Array([k-N,h,k,h,k-N,h-N]))

func smile(at:Vector3, width:float, lift:float, tint:Color) -> void:
	var prev:=at+Vector3(-width,lift,0)
	for i in 16:
		var t:=(i+1)*.125-1.
		var next:=at+Vector3(width*t,lift*t*t,.004*(1.-t*t))
		limb(prev,next,.012,.012,tint,10)
		if i in [0,15]: ball(prev if i==0 else next,Vector3.ONE*.014,tint)
		prev=next
static var shade:PlaneMesh
static func contact(parent:Node3D,at:Vector3,wide:float,deep:float) -> MeshInstance3D:
	if not shade:
		var gradient:=GradientTexture2D.new()
		gradient.width=64
		gradient.height=64
		gradient.fill=GradientTexture2D.FILL_RADIAL
		gradient.fill_from=Vector2(.5,.5)
		gradient.fill_to=Vector2(1.,.5)
		gradient.gradient=Gradient.new()
		gradient.gradient.offsets=PackedFloat32Array([0.,.36,.77,1.])
		gradient.gradient.colors=PackedColorArray([Color("341625a9"),Color("4422278c"),Color("3b1e241b"),Color("39222200")])
		var mat:=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_texture=gradient
		shade=PlaneMesh.new()
		shade.size=Vector2.ONE
		shade.material=mat
	var shadow:=MeshInstance3D.new()
	shadow.mesh=shade
	shadow.position=at+Vector3.UP*.014
	shadow.scale=Vector3(wide,1.,deep)
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(shadow)
	return shadow

# Contours along the spine (+Z) or down a limb (-Y). Each station
# gives the distance, both radii and an optional shift in the cross-section.
func loft(stations:Array, tint:Color, along_z:=false, sides:=16, underside:=Color.TRANSPARENT) -> void:
	var base:=vertices.size()
	for row in stations:
		var x:=float(row[3]) if row.size()>3 else 0.
		var h:=float(row[4]) if row.size()>4 else 0.
		var dye:Color=row[5] if row.size()>5 else tint
		for j in sides:
			var u:=TAU*j/sides
			var a:=x+cos(u)*float(row[1])
			var b:=h+sin(u)*float(row[2])
			vertices.append(Vector3(a,b,row[0]) if along_z else Vector3(a,-row[0],b))
			colors.append(dye.lerp(underside,smoothstep(.05,.61,-sin(u))) if underside.a>0. else dye)
	for i in stations.size():
		for j in sides:
			var k:=base+i*sides+j
			var right:=base+i*sides+(j+1)%sides
			var left:=base+i*sides+(j+sides-1)%sides
			var before:=k-sides if i>0 else k
			var after:=k+sides if i+1<stations.size() else k
			normals.append((vertices[right]-vertices[left]).cross(vertices[after]-vertices[before]).normalized())
			if i+1<stations.size():
				indices.append_array(PackedInt32Array([k,k+sides,right,right,k+sides,right+sides]))
