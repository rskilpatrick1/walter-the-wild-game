extends RefCounted
const Kit=preload("res://art/kit.gd")
var water:=ShaderMaterial.new()
var surface:=PlaneMesh.new()
var edges:Array[ArrayMesh]=[]

func build() -> void:
	water.shader=preload("res://art/brook.gdshader")
	water.set_shader_parameter("brush",Kit.paper())
	surface.size=Vector2(21.,3.66)
	surface.subdivide_width=193
	surface.subdivide_depth=36
	surface.material=water
	for i in 4:
		var rng:=RandomNumberGenerator.new()
		rng.seed=411+i*71
		var m:=Kit.new()
		for s in [-1.,1.]:
			for side in [-1.,1.]:
				for j in 14:
					var x:float=s*(2.87+.43*j+rng.randf_range(-.11,.11))
					var p:=Vector3(x,.04,side*rng.randf_range(.83,1.29))
					var r:=rng.randf_range(.18,.41) if j<3 else rng.randf_range(.26,.74)
					boulder(m,p,r,rng)
					if j%3==0:
						for k in 9:
							var dir:=Vector3(cos(k*2.4),0,sin(k*2.4))
							var root:=p+Vector3(.07,0,side*.29)
							m.leaf(root,root+dir*.19+Vector3.UP*rng.randf_range(.34,.76),.032,Color("9db944"))
			for j in 7:
				var p:=Vector3(s*(3.3+j*.76),.023,rng.randf_range(-.52,.52))
				boulder(m,p,rng.randf_range(.147,.43),rng)
				for k in 7:
					var a:=k*.44-.17
					m.ball(p+Vector3(.326*cos(a),.051,.238*sin(a)),Vector3(.099,.018,.059),Color("e2fff6"),Vector3.ZERO,6)
			for j in 16:
				var p:=Vector3(s*rng.randf_range(.24,3.),.017,(-1. if j%2 else 1.)*rng.randf_range(.96,1.29))
				boulder(m,p,rng.randf_range(.032,.118),rng)
		edges.append(m.mesh(4))

func boulder(m,p:Vector3,r:float,rng:RandomNumberGenerator) -> void:
	var tint:=Color("515f68").lightened(rng.randf_range(.0,.25))
	var rot:=Vector3(rng.randf_range(-.21,.21),r*23.,rng.randf_range(-.26,.26))
	m.ball(p,Vector3(1.34,.78,1.)*r,Color(tint,.78),rot,9)
	if r>.22:
		m.foliage_ball(p+Vector3(.069,.49,.03)*r,Vector3(1.03,.32,.78)*r,Color("85ae3a"),rot.y)

func place(parent:Node3D,d:float) -> void:
	var item:=MeshInstance3D.new()
	item.mesh=surface
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.position.z=-d
	parent.add_child(item)
	var rim:=MeshInstance3D.new()
	rim.mesh=edges[int(d*4.)%4]
	item.add_child(rim)
