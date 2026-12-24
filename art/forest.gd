extends RefCounted
const Kit = preload("res://art/kit.gd")
const BARK := Color("804535")
const WOOD := Color("c7773f")
var rng := RandomNumberGenerator.new()
var library := {}
var forest: Node3D
var sections := {}
var groups := {}
var details := {}

func pick(list: Array):
	return list[rng.randi_range(0,list.size()-1)]

# Reuse the same models in 24 m stretches. Only nearby stretches are drawn.
func add(model: String, p: Vector3, size := 1., yaw := 0.) -> void:
	var n := floori(-p.z/24.)
	if not sections.has(n):
		var node := Node3D.new()
		node.name = "Grove%d" % n
		forest.add_child(node)
		sections[n] = node
		groups[n] = {}
	if not groups[n].has(model):
		groups[n][model] = []
	groups[n][model].append(Transform3D(Basis(Vector3.UP,yaw).scaled(Vector3.ONE*size),p))

func bake() -> void:
	for n in sections:
		details[n] = []
		for model in groups[n]:
			var instances: Array = groups[n][model]
			var item := MultiMeshInstance3D.new()
			var multi := MultiMesh.new()
			multi.transform_format = MultiMesh.TRANSFORM_3D
			multi.mesh = library[model]
			multi.instance_count = instances.size()
			for i in instances.size():
				multi.set_instance_transform(i,instances[i])
			item.multimesh = multi
			if model in ["gate","hill"]: item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			sections[n].add_child(item)
			if model=="gate": groves.back().gate=item
			if model in ["litter","drift","fern","tuft","bloom0","bloom1","bloom2","shroom","rock"]:
				details[n].append(item)
				item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	groups.clear()

var groves := []
var lookout:=preload("res://art/lookout.gd").new()
func fly(caught:Array,clock:float,t:float) -> void:
	lookout.fly(caught,clock,t)

func prepare() -> void:
	rng.seed=69069
	for i in 6:
		library["oak%d"%i] = oak(i)
		library["bush%d"%i] = bush(i)
	for i in 3:
		library["pine%d"%i] = pine(i)
		library["ridge%d"%i] = distant_pine(i)
		library["bloom%d"%i] = flowers(i)
	library.hill=hillock()
	library.rock = stones()
	library.fern = fern()
	library.litter = litter()
	library.drift = litter(true)
	library.fence = fence()
	library.end_fence = fence(true)
	library.shroom = mushrooms()
	library.tuft = grass()
	library.sign = signpost()
	library.gate = bunting()
	library.home = cottage()

func follow(index: int, s: float) -> void:
	ground(index,s)
	var dist:float=groves[index].start+s
	for i in groves.size():
		var grove:Dictionary=groves[i]
		grove.root.visible=abs(i-index)<=1 and (i>=index or s<18) and (i<=index or grove.start-dist<65.)
		if not grove.root.visible: continue
		if grove.has("gate"): grove.gate.visible=dist-grove.start<grove.gate_at+7.
		for n in grove.sections:
			var d:float=grove.start+n*24.-dist
			grove.sections[n].visible=d<64. and d> -39.
			if grove.sections[n].visible:
				for item in grove.detail[n]: item.visible=d<42.

var earth:MeshInstance3D
var active_leg:=-1
var itinerary=[]
func plant_ground(parent:Node3D, legs:Array) -> void:
	itinerary=legs
	active_leg=-1
	earth=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(224,224)
	plane.subdivide_width=55
	plane.subdivide_depth=55
	plane.material=Kit.material(1)
	earth.mesh=plane
	earth.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(earth)

func ground(index:int,s:float) -> void:
	var leg:Dictionary=itinerary[index]
	var here:Vector3=leg.frame*Vector3(0,0,-s)
	earth.position=Vector3(round(here.x/8.)*8.,0.,round(here.z/8.)*8.)
	var material:=Kit.material(1)
	var d:float=leg.start+s
	var ochre:=smoothstep(itinerary[5].start-33.,itinerary[5].start+27.,d)*(1.-smoothstep(itinerary[10].start-38.,itinerary[10].start+31.,d))
	material.set_shader_parameter("season",Vector3(1.+.32*ochre,1.-.109*ochre,1.-.12*ochre))
	if index==active_leg: return
	active_leg=index
	var axis:Vector3=-leg.frame.basis.z
	var start:Vector3=leg.frame.origin
	var edge:=axis.dot(start)
	var void_range:=Vector2(9999.,10000.)
	if leg.bridge: void_range=Vector2(edge+23.,edge+80.6)
	if leg.tower and not leg.turn: void_range=Vector2(edge+leg.size+2.3,9999.)
	material.set_shader_parameter("gap",Vector4(axis.x,axis.z,void_range.x,void_range.y))
	var roads:=PackedVector4Array()
	for i in range(index-1,index+2):
		if i<0 or i>=itinerary.size(): continue
		var segment:Dictionary=itinerary[i]
		var a:Vector3=segment.frame*Vector3(0,0,14 if i==0 else 0)
		var b:Vector3=segment.frame*Vector3(0,0,-segment.size-(6 if not segment.turn else 0))
		roads.append(Vector4(a.x,a.z,b.x,b.z))
		if segment.fork and i<=index:
			var wrong:Vector3=b-segment.frame.basis.x*segment.turn*10.
			roads.append(Vector4(b.x,b.z,wrong.x,wrong.z))
	while roads.size()<5: roads.append(Vector4(10000,10000,10001,10000))
	material.set_shader_parameter("road",roads)

func grow(parent: Node3D, leg: Dictionary) -> void:
	forest = parent
	sections={}
	details={}
	var length:float=leg.size
	var i_leg:int=leg.index
	var verge:=.703 if i_leg in [7,8,10,11] else 0.
	groves.append({"start":leg.start,"root":parent,"sections":sections,"detail":details,"gate_at":11. if i_leg!=13 else length-10.})
	for s in [-1.,1.]:
		for i in range(-3 if i_leg==0 else 2,ceili((length-6.)/4.)):
			var z := -i*4.+rng.randf_range(-1.,1.)
			if leg.bridge and -z>18. and -z<85.: continue
			if leg.tower and not leg.turn and -z>length-19.: continue
			var zone := 0 if i_leg<5 else (1 if i_leg<10 else 2)
			if leg.tower: zone=1 if i_leg<3 else 0 if i_leg<8 else 2
			for row in 3:
				var x := 5.34+row*5.6+rng.randf_range(.21,4.34)
				if i_leg==4 and s>0 and absf(z+47)<4 and x<9: continue
				var tree := "oak%d"%(zone*2+i%2) if i>=0 else "oak1"
				if leg.tower and row==0 and i%3!=0: tree="pine%d"%zone
				elif row==2: tree="ridge%d"%zone
				elif rng.randf()<.19: tree="pine%d"%zone
				elif row==1 and i%3!=0: tree="ridge%d"%zone
				var sz:=rng.randf_range(.81,1.268)+.224*row
				var z_tree:=z+row*.85
				# Keep the neighbouring road clear at both ends of a bend.
				var clearance:=4.12+sz*(2.86 if tree.begins_with("ridge") else 3.44)
				if i_leg>0: z_tree=minf(z_tree,-clearance)
				if leg.turn: z_tree=maxf(z_tree,-length+clearance)
				x=maxf(x,3.664+sz*3.38)
				add(tree,Vector3(s*x,0,z_tree),sz,rng.randf()*TAU)
			if i%10 in [2,3,4] and not (i_leg==4 and s>0):
				add("end_fence" if i%10==4 or i==ceili((length-6.)/4.)-1 else "fence",Vector3(s*4.55,0,-i*4.))
			if i%4!=3 and not (i_leg==4 and s>0 and absf(z+47)<3):
				add("bush%d"%(zone*2+rng.randi_range(0,1)),Vector3(s*rng.randf_range(5.6,8.25),0,z),rng.randf_range(.72,1.52),rng.randf()*TAU)
			if i%2==0: add("rock",Vector3(s*rng.randf_range(4.7,5.7),0,z-1.),rng.randf_range(.51,1.25),rng.randf()*TAU)
			if (i+int(s*1.5))%7==0: add("shroom",Vector3(s*(3.98+verge),0,z),rng.randf_range(.8,1.42))
			if i%3!=1: add("fern",Vector3(s*(rng.randf_range(3.93,5.4)+verge),0,z+.8),rng.randf_range(.69,1.26),rng.randf()*TAU)
			for j in 2:
				var x:float=s*rng.randf_range(2.66,3.54)
				add("drift" if zone==1 else "litter",Vector3(x,.013,z+j*1.78),rng.randf_range(.79,1.14),rng.randf()*TAU)
			for j in 6:
				var loc := Vector3(s*(rng.randf_range(3.46,4.98)+verge*.51),0,z-j*.8)
				add("tuft",loc,rng.randf_range(.61,1.31),rng.randf()*TAU)
				if rng.randf()<.215:
					add("bloom%d"%rng.randi_range(0,2),loc,rng.randf_range(.62,1.18),rng.randf()*TAU)
		for i in range(7, int((length-7.)/1.06)):
			if leg.bridge and i*1.22>21. and i*1.22<83.: continue
			if leg.tower and not leg.turn and i*1.22>length: continue
			add("tuft",Vector3(s*rng.randf_range(3.27,3.81),0,-i*1.22),rng.randf_range(.4,.79),rng.randf()*TAU)
		if leg.bridge: continue
		for i in range(3,int((length-14.)/6.)):
			add("bush0",Vector3(s*rng.randf_range(19.,27.),-.2,-i*6.),rng.randf_range(2.5,5.5))

	# A staggered understory behind the trunks hides the flat horizon.
		for j in range(2,int((length-15.)/11.)+1):
			add("hill",Vector3(s*(27.+3.*cos(j*7.18)),0,-j*11.),1.32+.291*sin(j),PI*.5+.247*cos(j))
	if leg.bridge: lookout.crossing(parent,[1,5,9].find(i_leg))
	if i_leg==0 or (not leg.tower and i_leg in [5,10,13]): add("gate",Vector3(0,0,-11 if i_leg!=13 else -length+10))
	add("sign",Vector3(-3.96,0,-18))
	if leg.turn:
		for j in range(-2,3):
			add("hill",Vector3(j*11.,0,-length-18.+2.863*sin(j)),1.242+.293*cos(j*4.1),.475*sin(j))
			add("hill",Vector3(j*16.,.693,-length-33.-1.166*sin(j)),2.143+.392*cos(j*3.72),.218*cos(j))
			add("hill",Vector3(-leg.turn*24.,.286,-length+j*12.),1.719+.178*sin(j),PI*.5+.283*sin(j))
		for j in range(-4,5):
			add("bush%d"%(j%2+1),Vector3(j*2.,0,-length-6.422-sin(j)),.83+.14*cos(5.*j) if abs(j)<2 else 1.43+.27*sin(j),j)
			add("ridge0",Vector3(j*3.,0,-length-11.76-1.81*cos(j*2.5)),rng.randf_range(.86,1.65),j)
			add("ridge1",Vector3(j*5.,0,-length-19.+3.55*sin(j*4.)),rng.randf_range(1.42,2.4),j*.89)
		for side in [-1,1]:
			if side==leg.turn: continue
			var x:=10. if leg.fork else 5.45
			for j in range(-2,3):
				add("bush1",Vector3(side*x,0,-length+j*2.),1.63,j)
				add("oak1" if j%2==0 else "ridge0",Vector3(side*(x+4.),0,-length+j*3.6),1.3+.283*sin(3.*j),j)
	elif leg.tower:
		lookout.build(parent,length)
		for j in range(-5,6):
			add("end_fence",Vector3(j*4.,0,-length-1.84),1.,PI*.5)
		for side in [-1.,1.]:
			for j in 32:
				var p:=Vector3(side*(2.26+absf(sin(j*2.91))*4.02),0,-length-.87+j*.48)
				add("bloom%d"%(j%3),p,1.42+.38*sin(j),j)
				add("tuft",p,1.3,j)
				if j%4==0: add("bush1",p+Vector3(side*3.,0,0),1.35,j)
	else:
		add("home",Vector3(0,0,-length-7.))
		for j in range(-10,11):
			add("ridge2",Vector3(j*3,0,-length-13.+sin(j)*2.),1.38+.387*cos(11.*j),j)
			add("bush5",Vector3(j*2.5,0,-length-8.),1.83,j)
		# The clearing and two flower beds flanking the front walk.
		for side in [-1.,1.]:
			for j in 9:
				var pos:=Vector3(side*(4.9+1.37*cos(j*2.153)),0,-length+1.63*j-3.98)
				add("bush%d"%(4+j%2),pos,1.064+.26*sin(j),j*1.63)
				add("bloom%d"%(j%3),pos-Vector3.RIGHT*side*1.26,1.26,j)
				add("ridge2",Vector3(side*(11.13+2.312*sin(j)),0,-length-4.+3.31*j),1.05+.336*cos(j),j)
				if j%2==0:
					add("oak%d"%(4+int(side>0)),Vector3(side*7.567,0,-length-3.02+2.941*j),.91+.11*sin(j),1.75*j)
	bake()

func unit(a:float) -> Vector3:
	return Vector3(cos(a),0,sin(a))

func trunk(m, height:float, width:float, bark:Color) -> void:
	var base:=Vector3.DOWN*.13
	var elbow:=Vector3(width*.31,height*.36,-.12)
	m.limb(base,elbow,width*1.12,width*.71,bark,11)
	m.limb(elbow-Vector3.UP*.09,Vector3(-.04,height,0),width*.76,width*.17,bark,9)
	for j in 7:
		var a:=j*2.4
		var v:=unit(a)
		var x:=width*rng.randf_range(1.84,3.59)
		var root:=v*width*1.14+Vector3.UP*.19
		m.limb(v*width*.63+Vector3.UP*rng.randf_range(.73,1.93),root,width*.32,width*.48,bark,6)
		m.limb(root,v*x-Vector3.UP*.086,width*.5,.064,bark,6)
		if j%3==0:
			m.limb(root,v*width*1.7+unit(a+.74)*.43,width*.22,.03,bark.darkened(.14),5)
	for j in 2:
		var a:=j*2.399
		var start:=base.lerp(elbow,rng.randf_range(.36,.94))
		var end:=start+unit(a)*width*1.09+Vector3.UP*.19
		m.limb(start,end,width*.18,width*.118,bark,6)
		m.ball(end,Vector3.ONE*width*.135,bark.lightened(.14),Vector3.ZERO,6)

func bough(m,p:Vector3,r:float,c:Color) -> void:
	m.foliage_ball(p,Vector3(1.09,.66,1.)*r,c,rng.randf()*TAU)
	for j in 5:
		var a:=j*2.4
		var pos:=p+r*(unit(a)*.722+Vector3.UP*rng.randf_range(-.16,.19))
		var leaf:=c.darkened(rng.randf_range(.0,.14))
		m.foliage_ball(pos,Vector3(.57,.368,.52)*r,leaf,a)
		for k in 4:
			var u:=a+rng.randf_range(-1.04,1.04)
			var base:=pos+(unit(u)*.399+Vector3.UP*rng.randf_range(-.17,.21))*r
			var tip:=base+(unit(u)*rng.randf_range(.15,.312)+Vector3.UP*rng.randf_range(-.31,.23))*r
			m.leaf(base,tip,r*rng.randf_range(.091,.132),leaf.lightened(.101),rng.randf_range(-1.,1.))

func oak(i:int) -> ArrayMesh:
	var m:=Kit.new()
	var c:Color=[Color("96bd35"),Color("3f9858"),Color("eb9829"),Color("d95123"),Color("eb8292"),Color("fbaf76")][i]
	var bark:Color=[Color("85503e"),Color("67403a"),Color("774436")][i%3]
	trunk(m,6.55,.55+float(i%2)*.16,bark)
	for j in 4:
		var a:=j*2.4+i*.43
		var origin:=Vector3(.065,2.29+j*.68,0)
		var knee:=origin+unit(a)*1.31+Vector3.UP*(.95+.4*sin(j*5.))
		var end:=knee+unit(a+.36)*1.059+Vector3.UP*1.09
		m.limb(origin,knee,.27,.184,bark)
		m.limb(knee,end,.19,.086,bark)
		m.limb(knee,knee+unit(a-.64)*1.064+Vector3.UP*.67,.133,.027,bark)
		if j%2==1:
			var fork:=knee+unit(a-.99)*1.63+Vector3.UP*.34
			m.limb(knee,fork,.111,.036,bark)
			m.foliage_ball(fork,Vector3(1.13,.42,1.22),c.darkened(.217),a)
		bough(m,end,1.56+.2*j,c.darkened(.17-j*.045))
	bough(m,Vector3(0,7.23,0),2.43,c.lightened(.05))
	return m.mesh(4)

# Less geometry behind the near trees. Vary both the outline and the
# heights of the tiers so that sunlight filters through gaps in the crowns.
func hillock() -> ArrayMesh:
	var m:=Kit.new()
	for i in 7:
		var p:=Vector3((i-3)*1.917,.132-.325*cos(i*13.6),sin(i*2.6))
		var c:=Color("286756").lightened(.038*sin(3.45*i))
		m.foliage_ball(p,Vector3(3.97,2.86+.841*sin(i*8.66),3.451),c,i*.715)
	return m.mesh(4)

func distant_pine(i:int) -> ArrayMesh:
	var m:=Kit.new()
	var green:Color=[Color("246758"),Color("42674d"),Color("29565a")][i]
	m.limb(Vector3.DOWN*.3,Vector3(.12,8.,.21),.437,.186,Color("5c3a36"))
	for j in 5:
		var r:=2.25-.352*j
		var crown:=Vector3(.116*sin(4.*j),4.23+j*1.627,.132*cos(j))
		for k in 9:
			var a:=k*TAU/9.+j*2.401
			var p:=crown+unit(a)*r*(1.+.136*sin(7.72*k+j))-Vector3.UP*(.61+.286*sin(4.67*k+2.03*j))
			var tone:=green.lightened(.037*j+.014*cos(5.*k))
			m.leaf(crown+Vector3.UP*(1.773-.104*j),p,.534*r,tone,.083)
			m.leaf(crown+Vector3.UP*.783,p+unit(a+.62)*r*.249,.316*r,tone.darkened(.083),.06)
	m.tube(Vector3(0,11.527,0),.432,2.23,Color(green.lightened(.138),.76),Vector3(.073,0,-.03),.02,7)
	return m.mesh(4)

func pine(i:int) -> ArrayMesh:
	var m:=Kit.new()
	var c:Color=[Color("206b56"),Color("508555"),Color("1e7567")][i]
	trunk(m,9.3,.419,Color("754237"))
	# Drooping boughs in staggered whorls. Leave air between tiers.
	for j in 9:
		var p:=Vector3(0,4.528+j*.776,0)
		var size:=2.16-j*.2
		var tint:=c.lightened(j*.017)
		for k in 8:
			var a:=k*TAU/8.+j*2.4
			var tip:=p+unit(a)*size*rng.randf_range(.77,1.16)-Vector3.UP*(.55+.26*size)
			var base:=p+Vector3.UP*.62
			m.leaf(base,tip,.427*size,tint.darkened(.09*(k%2)),.19)
			for s in [-1.,1.]:
				m.leaf(p.lerp(tip,.27),tip+unit(a+1.58*s)*.22*size+Vector3.UP*.12,.196*size,tint,-s*.16)
	m.tube(Vector3(0,10.13,0),.53,1.93,c.lightened(.081),Vector3(.087,.24,.08),.01,8)
	return m.mesh(4)

func bush(i:int) -> ArrayMesh:
	var m:=Kit.new()
	var c:Color=[Color("378855"),Color("74ab2f"),Color("c7942c"),Color("aab033"),Color("358c69"),Color("83b03a")][i]
	for j in 6:
		var a:=j*2.4
		var p:=unit(a)*(.761+.165*cos(11.81*j+i))+Vector3.UP*(.142+.108*j+.156*sin(i*4.+j*2.))
		m.foliage_ball(p,Vector3(.862,.57+.106*cos(i*1.76+j*1.91),.782),c.darkened(.24-j*.036),a)
		for b in 7:
			var dir:=unit(a+b*.754)
			var start:=p+dir*.64+Vector3.UP*rng.randf_range(.082,.48)
			var tip:=start+dir*.347+Vector3.UP*rng.randf_range(.1,.32)
			m.leaf(start,tip,.151,c.lightened(.026+b*.01),a*.092)
	return m.mesh(4)

func fern() -> ArrayMesh:
	var m:=Kit.new()
	for j in 9:
		var d:=unit(j*2.4)
		var tangent:=d.cross(Vector3.UP)
		var len:=rng.randf_range(.54,.993)
		var prev:=Vector3.ZERO
		for k in 6:
			var u:float=(k+1)/6.
			var p:Vector3=(d*u+Vector3.UP*(1.81*u-1.53*u*u))*len
			m.limb(prev,p,.017,.012,Color("82a238"),3)
			for s in [-1,1]:
				var tip:Vector3=p+(.184*d+tangent*(.21-.128*u)*s+Vector3.UP*.077)*len
				m.leaf(prev.lerp(p,.5),tip,.073*len,Color("62aa3c").lightened(u*.18))
			prev=p
	return m.mesh(4)

func grass() -> ArrayMesh:
	var m:=Kit.new()
	for i in 12:
		var v:=unit(i*2.4)
		var p:=v*.24-Vector3.UP*.034
		m.leaf(p,p+v*rng.randf_range(.08,.255)+Vector3.UP*rng.randf_range(.151,.52),rng.randf_range(.026,.068),Color("78ae2d").lightened(.024*i),i*.74)
	return m.mesh(4)

func litter(autumn:=false) -> ArrayMesh:
	var m:=Kit.new()
	var palette:=["ffc054","c46325","d0431d","ff9432"] if autumn else ["a9b54a","99aa39","e1b04b","ffda78"]
	for j in (26 if autumn else 9):
		var p:=Vector3(rng.randf_range(-.79,.79),rng.randf_range(.002,.019),rng.randf_range(-1.12,1.12))
		var c:=Color(palette[j%4])
		var dir:=unit(j*2.4)
		m.leaf(p,p+dir*rng.randf_range(.133,.287),.063,c,.03)
		if j%3==0:
			m.ball(p+dir*.084,Vector3(.068,.033,.053),Color("b69570",.76),Vector3(.23,j,.11),6)
	return m.mesh(4)

func flowers(i: int) -> ArrayMesh:
	var m := Kit.new()
	var petals: Color = [Color("fffef0"),Color("ffbd26"),Color("ff6383")][i]
	for j in 3:
		var p := Vector3(cos(2.1*j)*.246,.28+.119*j,sin(2.1*j)*.246)
		m.tube(Vector3(p.x,p.y*.5,p.z),.021,p.y,Color("469138"),Vector3.ZERO,1.,5)
		for k in 5:
			var a := k*TAU/5.
			m.ball(p+Vector3(.087*sin(a),.055*cos(a),-.073*cos(a)),Vector3(.079,.056,.084),petals,Vector3(.6,0,0),6)
		m.ball(p+Vector3(0,.038,.038),Vector3.ONE*.063,Color("fc8821"),Vector3.ZERO,8)
	return m.mesh()

func stones() -> ArrayMesh:
	var m := Kit.new()
	for j in 3:
		m.ball(Vector3(j*.43,.1,sin(j*4.)*.45),Vector3(.75-j*.12,.65-j*.14,.73-j*.13),Color("779294").lightened(.087*j),Vector3(.2,j,.23),7)
	return m.mesh()

func mushrooms() -> ArrayMesh:
	var m := Kit.new()
	for j in 2:
		var scale := 1.-j*.34
		var p := Vector3(.51*j,.43*scale,.34*j)
		m.ball(p*.999-Vector3.UP*.23*scale,Vector3(.145,.29,.145)*scale,Color("fff2cc"))
		m.ball(p,Vector3(.34,.245,.34)*scale,Color("f53e26"))
		for k in 6:
			var a := k*TAU/6.
			m.ball(p+Vector3(.233*sin(a),.151,.233*cos(a))*scale,Vector3.ONE*.068*scale,Color("fff2d8"),Vector3.ZERO,8)
	return m.mesh()

func fence(end:bool=false) -> ArrayMesh:
	var m := Kit.new()
	for y in [.38,.81]:
		m.box(Vector3(0,y,0),Vector3(.13,.174,4.0),WOOD,Vector3.ZERO)
	for z in ([-2,0,2] if end else [0,2]):
		m.box(Vector3(0,.556,z),Vector3(.236,1.15,.26),BARK)
		m.box(Vector3(0,1.137,z),Vector3(.25,.056,.28),Color("febd68"))
		for s in [-1,1]:
			for y in [.38,.81]:
				m.ball(Vector3(.117*s,y,z),Vector3(.018,.037,.037),Color("613329"),Vector3.ZERO,6)
	return m.mesh(5)

func signpost() -> ArrayMesh:
	var m := Kit.new()
	m.tube(Vector3(0,.76,0),.107,1.57,BARK)
	m.box(Vector3(0,1.35,0),Vector3(1.09,.87,.17),Color("8b4527"),Vector3(0,0,.09))
	m.box(Vector3(0,1.35,.09),Vector3(.95,.72,.04),WOOD,Vector3(0,0,.09))
	m.paw(Vector3(0,1.34,.122),.48,Color("ffeb94"))
	for s in [-1,1]:
		m.ball(Vector3(.389*s,1.367+.029*s,.123),Vector3.ONE*.033,Color("713635"))
	return m.mesh(5)

func bunting() -> ArrayMesh:
	var m := Kit.new()
	for s in [-1,1]:
		m.tube(Vector3(s*3.88,2.,0),.106,4.,WOOD)
		m.ball(Vector3(s*3.88,4.04,0),Vector3.ONE*.16,Color("ffbb37"))
	for i in 17:
		var x := (i-8)*.464
		var y := 3.34+x*x*.042
		m.box(Vector3(x,y,0),Vector3(.485,.033,.045),BARK,Vector3(0,0,.084*x))
		m.tube(Vector3(x,y-.226,0),.014,.43,[Color("ff5642"),Color("ffcc34"),Color("1fbbbb"),Color("fff0bc")][i%4],Vector3(0,.74,.084*x),19.,4)
	return m.mesh(6)

func cottage() -> ArrayMesh:
	var m := Kit.new()
	var cream := Color("fff0bd")
	var red := Color("cb4432")
	m.box(Vector3(0,1.94,0),Vector3(9,3.9,5),Color("bd6733"))
	for j in 16:
		m.box(Vector3(0,.121+j*.245,2.515),Vector3(8.95,.24,.111),Color("f9ab55").lightened(.049*(j%3)),Vector3(-.14,0,0))
	for j in 24:
		m.box(Vector3(0,3.91+j*.114,0),Vector3(9.-j*.37,.13,4.96),cream)
	for s in [-1,1]:
		m.box(Vector3(s*2.5,5.18,0),Vector3(6.2,.32,6.5),red,Vector3(0,0,-s*.547))
		m.box(Vector3(s*2.5,5.12,3.24),Vector3(6.2,.27,.19),cream,Vector3(0,0,-s*.547))
		for j in 14:
			var x:=j*.364+.2
			m.box(Vector3(s*x,6.92-x*.61,0),Vector3(.462,.086,6.67),red.lightened(.09*(j%2)),Vector3(0,0,-s*.403))
		m.box(Vector3(s*2.84,1.99,2.59),Vector3(1.97,2.07,.23),cream)
		m.box(Vector3(s*2.84,1.99,2.73),Vector3(1.68,1.77,.16),Color("ffeb70"))
		for offset in [-1,1]:
			m.box(Vector3(s*2.84+offset*1.21,1.99,2.69),Vector3(.47,1.96,.17),Color("198b8d"))
		m.box(Vector3(s*2.84,1.99,2.85),Vector3(.099,1.88,.12),cream)
		m.box(Vector3(s*2.84,1.99,2.85),Vector3(1.92,.093,.13),cream)
		m.box(Vector3(s*2.84,.94,2.78),Vector3(2.2,.17,.51),BARK)
		for j in 9:
			var x:float=s*2.84+.23*(j-4)
			m.ball(Vector3(x,1.061,2.846),Vector3(.221,.194,.193),Color("65a035"),Vector3.ZERO,8)
			m.ball(Vector3(x,1.187+.076*sin(j),2.986),Vector3.ONE*.127,Color("ff6d6e") if j%2 else cream)
			m.ball(Vector3(x,1.189+.076*sin(j),3.092),Vector3.ONE*.066,Color("ffac25"))
		m.box(Vector3(s*2.84,.854,2.99),Vector3(2.27,.261,.254),Color("ab5534"))
		for sign_x in [-1,1]:
			for j in 8:
				m.box(Vector3(s*2.84+sign_x*1.21,1.161+j*.23,2.796),Vector3(.357,.112,.067),Color("075a61"),Vector3(-.38,0,0))
		m.box(Vector3(s*4.4,1.93,2.55),Vector3(.22,3.86,.22),cream)
	m.box(Vector3(0,3.44,2.928),Vector3(2.81,.193,1.066),BARK)
	m.box(Vector3(0,3.593,2.928),Vector3(2.991,.182,1.263),red,Vector3(.134,0,0))
	m.box(Vector3(0,1.54,2.6),Vector3(2.19,3.12,.18),cream)
	m.box(Vector3(0,1.45,2.71),Vector3(1.83,2.95,.18),Color("198586"))
	m.ball(Vector3(.61,1.3,2.88),Vector3.ONE*.123,Color("ffd043"))
	m.paw(Vector3(0,2.07,2.86),.64,Color("ffdf68"))
	m.box(Vector3(0,.11,3.05),Vector3(2.62,.26,.94),WOOD)
	m.box(Vector3(3.25,5.35,-1.),Vector3(.92,3.28,.92),BARK)
	m.box(Vector3(3.25,7.,-1.),Vector3(1.17,.33,1.17),red)
	m.tube(Vector3(0,4.69,2.56),.746,.16,BARK,Vector3(PI/2,0,0),1.,24)
	m.tube(Vector3(0,4.69,2.68),.632,.16,Color("ffea77"),Vector3(PI/2,0,0),1.,24)
	m.star(Vector3(0,4.69,2.8),.49,.067,red)
	return m.mesh(5)
