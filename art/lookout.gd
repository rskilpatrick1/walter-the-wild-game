extends RefCounted
const Kit=preload("res://art/kit.gd")
const IRON:=Color("275461")
const BRASS:=Color("ffbf44")
const RED:=Color("db4426")
const LINEN:=Color("fff1ca")
const UP:=Vector3.UP
var sails:=[]
var strings:=[]
var view:Node3D

# A coopered barrel is the same size as the trail's solid lane blockers.
static func barrel() -> ArrayMesh:
	var m:=Kit.new()
	var wood:=Color("a64824")
	m.tube(UP*.73,.694,1.45,Color("693423"),Vector3.ZERO,1.,20)
	for j in 20:
		var a:=j*TAU/20.
		var dir:=Vector3(sin(a),0,cos(a))
		var tint:=wood.lightened(.07+.058*sin(j*4.71))
		for s in [-1.,1.]:
			m.box(UP*(.737+s*.362)+dir*.729,Vector3(.229,.74,.092),tint,Vector3(-.132*s,a,0))
			m.box(UP*(.737+s*.728)+dir*.681,Vector3(.208,.025,.098),Color("f8bf66"),Vector3(0,a,0))
		if j%2==0:
			for y in [.221,1.254]:
				m.ball(dir*.806+UP*y,Vector3.ONE*.036,BRASS,Vector3.ZERO,7)
	for y in [.22,.74,1.25]:
		var r:=.86 if y==.74 else .8
		m.tube(UP*y,r,.143,IRON,Vector3.ZERO,1.,24)
		m.tube(UP*(y+.068),r+.004,.023,Color("769a98"),Vector3.ZERO,1.,24)
	for j in 12:
		var dir:=radial(j*2.4)
		var p:=dir*minf(.49,.148*sqrt(j))+UP*(1.678-.018*j)
		m.ball(p,Vector3(.179,.179,.165),Color("ffb50f") if j%5==2 else Color("e33426").lightened(.041*sin(j)),Vector3(.14,j,.15),10)
		m.limb(p+UP*.13,p+dir*.065+UP*.225,.02,.016,Color("522f21"),5)
		m.leaf(p+UP*.17,p+dir*.218+UP*.241,.077,Color("75be31"),.37)
	return m.mesh(5)

static func kite(i:int) -> ArrayMesh:
	var m:=Kit.new()
	var c:Color=[Color("ff392e"),Color("ffb50d"),Color("0cd7b9")][i]
	var p:=[Vector3(0,.56,0),Vector3(.48,.12,0),Vector3(0,-.58,0),Vector3(-.48,.12,0)]
	for j in 4:
		var a:Vector3=p[j]
		var b:Vector3=p[(j+1)%4]
		var base:=m.vertices.size()
		m.vertices.append_array(PackedVector3Array([a,b,Vector3(0,.12,.136)]))
		for k in 3:
			m.indices.append(base+k)
			m.normals.append(Vector3.BACK)
			m.colors.append(c if j%2==0 else LINEN)
		m.limb(a,b,.018,.018,Color("932c1d"),5)
	m.star(Vector3(0,.1,.144),.162,.028,Color("173f52"))
	var last:Vector3=p[2]
	for j in 9:
		var tip:=Vector3(.18*sin(j*.69),-.6-j*.094,-.023*j)
		m.limb(last,tip,.015,.015,LINEN,4)
		if j%3==1:
			for s in [-1,1]: m.limb(tip,tip+Vector3(s*.128,.043*s,0),.01,.075,c,4)
		last=tip
	return m.mesh(2)

var lake:ShaderMaterial

func surface(parent:Node3D,p:Vector3,area:Vector2) -> void:
	if not lake:
		lake=ShaderMaterial.new()
		lake.shader=preload("res://art/lake.gdshader")
		lake.set_shader_parameter("brush",Kit.paper())
	var water:=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=area
	plane.subdivide_width=15
	plane.subdivide_depth=15
	plane.material=lake
	water.position=p
	water.mesh=plane
	water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(water)

func crossing(parent:Node3D,stage:int) -> void:
	var m:=Kit.new()
	var wood:=Color("a9542e")
	var rope:=Color("f6bb64")
	for i in 72:
		var z:=-23.4-i*.8
		m.box(Vector3(.057*sin(i*3.8),-.091,z),Vector3(7.39+.088*cos(i),.18,.774),Color("c77743").lightened(.08+.076*sin(i*4.7)),Vector3(0,.003*cos(i),0))
		for s in [-1,1]:
			m.tube(Vector3(s*2.975,.006,z),.062,.014,IRON,Vector3.ZERO,1.,7)
	for s in [-1.,1.]:
		var x:float=s*3.43
		for j in 10:
			var z:=-23.-6.4*j
			m.tube(Vector3(x,.54,z),.175,2.14,wood)
			m.tube(Vector3(x,1.62,z),.183,.086,BRASS)
			for h in [1.33,.68]:
				for b in 3: m.tube(Vector3(x,h-.063+b*.066,z),.203,.058,rope)
				if j==9: continue
				var last:=Vector3(x,h,z)
				for i in range(1,9):
					var tip:=Vector3(x,h-.354*sin(PI*i/8.),z-i*.8)
					m.limb(last,tip,.062,.062,rope,8)
					if h>1 and i%2==0: m.limb(tip,tip-UP*.63,.026,.026,wood,5)
					last=tip
	m.mount(parent,5)
	var gorge:=Kit.new()
	surface(parent,Vector3(0,-6.4,-52),Vector2(160,80))
	# Cut stone under the abutments, feathering into the forest floor.
	for end in [21.5,82.1]:
		gorge.box(Vector3(0,-4.21,end*-1),Vector3(136,8.37,3.),Color("696557"))
		for i in range(-19,20):
			var p:=Vector3(2.68*i,-3.51,-end+.51*sin(i*4.))
			gorge.ball(p,Vector3(3.,3.46,2.39),Color("66787a").lightened(.057*sin(i*2.26)),Vector3(.06,i,.05),9)
			gorge.ball(p+UP*2.89,Vector3(2.37,.578,1.947),Color("648230"),Vector3(0,i,0),9)
	for side in [-1.,1.]:
		gorge.box(Vector3(side*33.,-7.,-52.),Vector3(40.,4.8,68.),Color("305647"))
		for i in 10:
			var base:=Vector3(side*(19.+3.*cos(i*3.52)),-5.65,-26.-i*5.94)
			gorge.ball(base,Vector3(7.5,2.8,6.1),Color("397455"),Vector3(0,i,.14),10)
	for s in [-1.,1.]:
		for j in 24:
			var p:=Vector3(s*(12.6+3.47*sin(j*2.2+stage)),-6.,-24.-j*2.4)
			gorge.ball(p,Vector3(2.6,2.+.77*sin(j*7.),3.9),Color("598880"),Vector3(.12,j,.1),9)
			for v in 3:
				gorge.foliage_ball(p+UP*(1.48+.57*sin(j*7.))+Vector3(s*sin(v*3.5),.26*v,v*.76),Vector3(2.22,1.12,2.14),[Color("519950"),Color("cc8831"),Color("58977b")][stage].lightened(.063*v),float(j+v))
			for k in 2:
				var d:=Vector3(s*(18.+8.*k+5.*sin(j*3.74+k)),-7.,p.z)
				var h:=8.7+3.18*cos(j+k*2.+stage)+k*4.
				gorge.ball(d+UP*.63,Vector3(3.45,3.67,3.55),Color("3d6956"),Vector3(0,j,.24),9)
				gorge.limb(d,d+UP*h,.38,.069,Color("5d4e42"))
				if stage>0 and (j+k)%3!=1:
					for b in 6:
						var dir:=radial(b*2.4+j)
						var branch:=d+UP*(h-.43*b)+dir*2.4
						gorge.limb(d+UP*(h-.43*b-2.),branch,.159,.06,Color("714632"))
						var shade:Color=[Color("e68d32"),Color("e34c17"),Color("ffb52b")][j%3] if stage==1 else [Color("e48c85"),Color("55a259"),Color("faab87")][j%3]
						gorge.foliage_ball(branch,Vector3(3.24,1.94,2.79),shade.darkened(.046*b),j*.805)
						for sprig in 4:
							var v:=radial(b*3.74+sprig*1.78)
							var bud:=branch+v*2.6+UP*(.32*sin(sprig+j))
							gorge.foliage_ball(bud,Vector3(1.23,.854,1.07),shade.darkened(.074*b),b*1.17)
							for n in 4:
								var at:=bud+v+radial(n*1.71)*.44
								gorge.leaf(at,at+v*.653+UP*(.48*cos(n+j)),.209,shade.lightened(.12),n*.72)
					continue
				for layer in 5:
					var tip:=d+UP*(h-layer*h*.117)
					var size:float=1.18+layer*.429
					var hue:=Color("24635e").lightened(.026*(5-layer)+k*.068+.042*cos(j*1.27))
					for b in 8:
						var dir:=radial(b*PI*.25+layer*2.4)
						var end:=tip+dir*size*(.94+.142*cos(b*j+layer))-UP*(size*.5+.21*sin(b*3.17))
						gorge.leaf(tip+UP*2.3,end,size*.53,hue,.19)
						gorge.leaf(tip+UP*.85,end+dir*.36,size*.35,hue.darkened(.117),-.18)
	gorge.mount(parent,20).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func spruce(m,p:Vector3,h:float,c:Color) -> void:
	m.limb(p-UP*1.4,p+UP*h,.21,.054,IRON)
	for j in 5:
		var a:=p+UP*h*(.87-.138*j)
		var r:=h*(.081+.047*j)
		for k in 7:
			var d:=radial(k*TAU/7.+j*2.4+p.x)
			var q:=a+d*r*(.937+.161*sin(k*3.3+j))-UP*(.33*r+.164*sin(k+j))
			m.leaf(a+UP*h*.27,q,.59*r,c.lightened(.043*(4-j)),.097)
			m.leaf(a+UP*h*.13,q+d*.131,.36*r,c,-.21)

func build(parent:Node3D,length:float) -> void:
	sails.clear()
	strings.clear()
	view=Node3D.new()
	parent.add_child(view)
	view.position.z=-length
	var m:=Kit.new()
	# Riveted standpipe, wrapped balcony and hip roof.
	for j in 4:
		var a:=radial(j*PI*.5+.62)
		var b:=radial((j+1)*PI*.5+.62)
		m.limb(a*4.-UP*5.,a*2.89+UP*7.4,.22,.164,IRON,10)
		m.tube(a*4.-UP*4.,.45,1.7,LINEN)
		for k in 3:
			var lo:=-4.75+4.*k
			var r:=4.-.368*k
			m.limb(a*r+UP*lo,b*r+UP*lo,.103,.103,IRON)
			m.limb(a*r+UP*lo,b*(r-.368)+UP*(lo+4.),.065,.065,IRON)
			m.limb(b*r+UP*lo,a*(r-.368)+UP*(lo+4.),.065,.065,IRON)
	m.tube(UP*.4,.394,10.6,Color("45858a"))
	m.ball(UP*7.66,Vector3(3.61,2.96,3.61),Color("78b5b0"),Vector3.ZERO,36)
	m.tube(UP*9.68,3.62,4.48,LINEN,Vector3.ZERO,1.,48)
	for y in [7.48,11.618]: m.tube(UP*y,3.665,.33,Color("209699"),Vector3.ZERO,1.,48)
	m.tube(UP*7.264,4.012,.196,IRON,Vector3.ZERO,1.,48)
	m.tube(UP*12.882,4.08,2.08,RED,Vector3.ZERO,.01,48)
	m.tube(UP*11.84,4.102,.154,Color("9c372b"),Vector3.ZERO,1.,48)
	m.tube(UP*13.976,.314,.61,IRON)
	m.tube(UP*14.36,.57,.29,RED,Vector3.ZERO,.036,16)
	m.ball(UP*14.62,Vector3.ONE*.175,BRASS)
	for j in 32:
		var d:=radial(TAU*j/32.)
		var next:=radial(TAU*(j+1)/32.)
		m.limb(d*3.95+UP*7.3,d*3.95+UP*8.195,.031,.031,IRON)
		m.limb(d*3.95+UP*8.19,next*3.95+UP*8.19,.043,.043,IRON)
		m.limb(d*4.055+UP*11.91,d*.12+UP*13.95,.043,.021,Color("ff8751"))
		for h in [8.48,11.3]: m.ball(d*3.61+UP*h,Vector3.ONE*.055,Color("bd865e"),Vector3.ZERO,6)
	for s in [-1.,1.]: m.tube(Vector3(-3.43,.98,1.74+.32*s),.061,14.5,IRON)
	for j in 31: m.box(Vector3(-3.43,-4.5+.414*j,1.74),Vector3(.084,.065,.69),IRON)
	m.paw(Vector3(-.69,9.86,3.64),1.625,Color("007875"))
	var tank:=m.mount(view,20)
	tank.position=Vector3(16.6,0,-30.)
	tank.rotation.y=-.25
	var land:=Kit.new()
	surface(view,Vector3(0,-5.6,-54),Vector2(170,110))
	for k in 3:
		for j in range(-9,10):
			var p:=Vector3(j*10.,-6.,-53.-k*29.+sin(j*7.3)*5.)
			var h:=9.+k*5.+sin(j*13.21+k*2.)*4.+sin(j*5.71)*2.
			land.ball(p,Vector3(17.+sin(j)*4.,h,16.),[Color("539d77"),Color("43888a"),Color("59809d")][k],Vector3(.09,j,.1),16)
			if k==0:
				for n in 10:
					land.tube(p+Vector3(n-4,h*.74+sin(n),5.),1.08,4.22+1.71*cos(j+n),Color("337e68"),Vector3.ZERO,.008,7)
	for j in 27:
		var p:=Vector3(-36.+j*2.81,-5.21,-35.+2.45*cos(j*5.2))
		var c:=Color("397857").lightened(.083*sin(j*3.7))
		land.ball(p,Vector3(4.23,1.53,3.29),c,Vector3(0,j,0),11)
		spruce(land,p,5.34+1.95*sin(j*2.14),c)
		land.foliage_ball(p+Vector3(1.3,1.1,1.4),Vector3(2.63,1.19,1.61),c.lightened(.08),j*.634)
	for j in 14:
		var x:=16.+8.9*j
		var p:=Vector3(x,-6.4,-32.+6.*sin(j*.9))
		land.ball(p,Vector3(12.,3.3,11.),Color("629f45"),Vector3.ZERO,18)
		if j>0:
			p.z+=2.9*cos(j*4.2)
			p.y+=.46*sin(j*3.93)
			land.box(p+UP*4.06,Vector3(4.,3.1,4.),[LINEN,Color("f5c85a"),Color("d97353")][j%3])
			for s in [-1.,1.]: land.box(p+UP*6.11+Vector3.RIGHT*1.15*s,Vector3(2.77,.33,4.56),[RED,Color("315962"),RED][j%3],Vector3(0,0,-s*.5))
			for s in [-1.,1.]: land.box(p+Vector3(s,4.3,2.02),Vector3(.69,1.,.08),IRON)
			spruce(land,p+Vector3(3.87,1.75,-.8),6.11+sin(j*2.91),Color("327268"))
			land.box(p+Vector3(0,3.75,2.06),Vector3(.84,1.9,.182),Color("994326"))
			for s in [-1.,1.]:
				land.box(p+Vector3(s,4.3,2.09),Vector3(.072,1.,.08),LINEN)
				land.box(p+Vector3(s,4.3,2.09),Vector3(.69,.07,.08),LINEN)
			land.box(p+Vector3(.54,6.51,-.27),Vector3(.56,2.36,.562),Color("984122"))
	for j in 14:
		var p:=Vector3(12.5+cos(j*2.1)*4.84,-4.69,-26.+sin(j*2.1)*3.383)
		land.ball(p-UP*1.29,Vector3(3.48,1.612,3.018),Color("457761"),Vector3.ZERO,9)
		land.foliage_ball(p,Vector3(3.31,1.45,2.64),Color("499551").lightened(.048*sin(j)),j*1.231)
	land.mount(view,20).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 3:
		var node:=MeshInstance3D.new()
		node.mesh=kite(i)
		node.hide()
		view.add_child(node)
		sails.append(node)
		var thread:=MeshInstance3D.new()
		var line:=ImmediateMesh.new()
		thread.mesh=line
		thread.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var cotton:=StandardMaterial3D.new()
		cotton.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		cotton.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		cotton.albedo_color=Color("fff9d566")
		thread.material_override=cotton
		view.add_child(thread)
		strings.append(line)

static func radial(a:float) -> Vector3:
	return Vector3(cos(a),0,sin(a))

func fly(caught:Array,clock:float,t:float) -> void:
	for i in caught:
		var s:MeshInstance3D=sails[i]
		var u:=smoothstep(0.,1.83,t-.28*i)
		s.visible=u>0.
		s.position=Vector3(-.6+i*2.73+sin(clock*1.38+i)*.45,lerpf(-4.,6.55+.75*sin(i*4.6)+.32*sin(clock*2.+i),u),-13.+i*.85)
		s.rotation=Vector3(-.11,.1,.38*sin(clock*1.74+i*3.1)-.3)
		var line:ImmediateMesh=strings[i]
		line.clear_surfaces()
		if u<.29: continue
		line.surface_begin(Mesh.PRIMITIVE_LINE_STRIP)
		var anchor:=Vector3(-1.96 if i==0 else 2.04,.82,-1.84)
		var tip:Vector3=s.transform*Vector3(0,.1,.12)
		for k in 19:
			var q:=k/18.
			line.surface_add_vertex(anchor.lerp(tip,q)+Vector3(.22*sin(clock+i+q),-.51,0)*sin(PI*q))
		line.surface_end()
