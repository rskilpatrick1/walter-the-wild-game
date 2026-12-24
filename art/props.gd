extends RefCounted
const Kit = preload("res://art/kit.gd")
const LogScene = preload("res://log.tscn")
var lib:={}
var brook:=preload("res://art/brook.gd").new()
const DARK:=Color("713637")
const BARK:=Color("9e4a24")
const GOLD:=Color("ffcd39")
const LIGHT:=Color("fff6ad")
const LEAF:=Color("387954")

func prepare() -> void:
	lib.barrel=preload("res://art/lookout.gd").barrel()
	for i in 3: lib["kite%d"%i]=preload("res://art/lookout.gd").kite(i)
	var m:=Kit.new()
	# A split granite boulder with a moss shelf and a scree apron.
	var granite:=Color("626478")
	m.loft([[-1.535,.362,.333,-.092,.052],[-1.428,.619,.52,-.124,.031],
		[-1.001,.839,.721,-.084,.052],[-.769,.854,.778,-.075,.049],
		[-.258,.953,.814,.015,.011],[.055,.873,.768]],granite,false,9)
	for j in m.vertices.size():
		var v:=m.vertices[j]
		m.vertices[j]+=Vector3(.061*sin(j*23.),.087*cos(j*7.33),.081*sin(12.*j))
		var c:=granite.lightened(.188+.13*sin(j*2.39)).darkened(.4*(1.-smoothstep(.042,.61,v.y)))
		m.colors[j]=c.lerp(Color("889d3c"),smoothstep(1.12,1.411,v.y+.117*cos(3.*v.x)))
	m.ball(Vector3(-.094,1.479,.01),Vector3(.53,.135,.445),Color("92a338"),Vector3(.028,.29,.13),9)
	m.ball(Vector3(.604,.452,.388),Vector3(.397,.586,.473),Color("626679"),Vector3(.13,.3,.42),7)
	for j in 7:
		var u:=j*1.179
		var pt:=Vector3(.791*cos(u),.051,.89*sin(u))
		m.ball(pt,Vector3(.187,.187+.122*sin(u*8.),.156),Color("777681"),Vector3(-.27,u,.11),6)
		if j%2:
			m.leaf(pt,pt+Vector3(.144*cos(u),.414,.183),.113,LEAF,.52*u)
	for j in 7:
		var a:=Vector3(.27*cos(2.*j),1.536,.253*sin(2.*j))
		m.leaf(a,a+Vector3(.306*cos(j),.13+.077*sin(j),.265*sin(j)),.068,Color("b5ce52"),.61*j)
	lib.rock=m.mesh(4)
	m=Kit.new()
	m.loft([[-1.572,.666,.606,.047,0],[-1.412,.73,.684,.029,0],
		[-.494,.742,.702],[-.137,.875,.803],[.031,.911,.89]],BARK,false,18)
	for j in m.vertices.size():
		m.colors[j]=BARK.lerp(DARK,.352+.33*cos(8.*TAU*(j%18)/18.))
	for i in 12:
		var a:=i*PI/6.
		var v:=Vector3(sin(a),0,cos(a))
		var q:=Vector3(.042,1.55+.048*cos(i*2.4),0)
		m.limb(v*.695+Vector3.UP*.18,q+v*.623,.113,.068,Color("81402b") if i%2 else Color("ad5a2f"),7)
		m.limb(v*.637+Vector3.UP*(.49+.21*sin(a*2.)),v*.987+Vector3.UP*.052,.187,.048,DARK,8)
	m.tube(Vector3(.047,1.566,0),.63,.047,Color("f2a352"),Vector3.ZERO,1.,18)
	for j in 4:
		var prev:=Vector3.ZERO
		for k in 25:
			var u:=TAU*k/24.
			var r:=.109+j*.134+.012*cos(u*4.+j)
			var point:=Vector3(.076+sin(u)*r,1.592,.021+cos(u)*r*.939)
			if k: m.limb(prev,point,.017,.017,Color("b36133"),6)
			prev=point
	for k in 3:
		m.ball(Vector3(-.375+.106*k,.901+.127*k,.601),Vector3(.201,.056,.184),Color("ed9631"),Vector3(.1,0,-.04),10)
	m.limb(Vector3(.42,.82,0),Vector3(.895,1.253,0),.247,.143,BARK,9)
	m.limb(Vector3(.895,1.253,0),Vector3(.912,1.269,0),.12,.119,Color("f8ac55"),9)
	lib.stump=m.mesh(5)
	m=Kit.new()
	for i in 8:
		var a:=i*PI*.25
		var p:=Vector3(.44*sin(a),.51+.17*sin(i*3.),.44*cos(a))
		m.ball(p,Vector3(.47,.51,.49),Color("653556") if i%2 else Color("902d51"),Vector3.ZERO,8)
		m.tube(p+Vector3(.32*sin(a),.46,.32*cos(a)),.128,.56,Color("ffab75"),Vector3(.57,a,0),.018,6)
	m.ball(Vector3(0,.92,0),Vector3(.42,.27,.42),Color("903752"))
	lib.thorns=m.mesh()
	m=Kit.new()
	brook.build()
	m=Kit.new()
	for s in [-1.,1.]:
		var base:=Vector3(3.68*s,-.08,-.016)
		var bend:=Vector3(s*3.47,1.51,0)
		m.limb(base,bend,.416,.251,DARK,12)
		m.limb(bend,Vector3(s*3.993,3.017,0),.283,.112,BARK,10)
		for j in 4:
			m.limb(base+Vector3.UP*.83,base+Vector3(cos(j*1.57),.028,sin(j*1.57))*.875,.184,.086,DARK)
		for j in 4:
			var p:=Vector3(s*(3.854-j*.501),2.486+.23*sin(j*4.13),-.13)
			m.limb(bend,p,.116,.055,DARK)
			m.foliage_ball(p,Vector3(.861,.494,.763),LEAF.lightened(.075*j),2.47*j)
			for k in 6:
				var v:=Vector3(cos(k),.194*sin(j+k),sin(k))
				m.leaf(p+v*.45,p+v*1.023,.118,Color("75a937"),.3*cos(k))
	m.tube(Vector3(0,1.53,0),.236,7.35,BARK,Vector3(0,0,PI/2),1.,14)
	for j in 22:
		var x:=.297*j-3.12
		m.ball(Vector3(x,1.74+.029*sin(j),-.061),Vector3(.231,.074+.039*sin(j),.166),Color("77a022"),Vector3.ZERO,8)
	for x in [-2,0,2]:
		for s in [-1,1]:
			m.box(Vector3(x+.17*s,1.56,.247),Vector3(.465,.132,.061),LIGHT,Vector3(0,0,.61*s))
	for s in [-1.,1.]:
		for j in 3:
			m.tube(Vector3(s*(2.92+.082*j),1.529,0),.257,.067,Color("eea444"),Vector3(0,0,PI/2),1.,14)
	lib.branch=m.mesh(6)
	m=Kit.new()
	m.star(Vector3.ZERO,.48,.167,Color("ff9a08"))
	m.star(Vector3(0,.027,.065),.422,.141,Color("fff05a"))
	m.star(Vector3(-.087,.119,.161),.105,.052,Color.WHITE)
	lib.star=m.mesh(2)
	m=Kit.new()
	m.ball(Vector3.ZERO,Vector3(.47,.47,.045),Color("125867"))
	m.ball(Vector3(0,0,.029),Vector3(.425,.425,.05),Color("0dd9be"))
	m.paw(Vector3(0,-.014,.086),.519,Color("fffece"))
	lib.track=m.mesh(2)
	for d in [-1,1]:
		m=Kit.new()
		m.tube(Vector3(0,1,0),.13,2.,BARK)
		m.box(Vector3(0,1.96,0),Vector3(3.32,1.73,.26),DARK)
		m.box(Vector3(0,1.96,.13),Vector3(3.14,1.54,.079),Color("086966"))
		m.box(Vector3(-.12*d,1.96,.21),Vector3(1.94,.25,.08),LIGHT)
		for s in [-1,1]:
			m.box(Vector3(.77*d,1.96+.275*s,.21),Vector3(.96,.25,.08),LIGHT,Vector3(0,0,-d*s*.67))
		for s in [-1.,1.]:
			for j in [-1.,1.]:
				m.ball(Vector3(1.411*s,1.96+.571*j,.194),Vector3.ONE*.058,GOLD)
		m.ball(Vector3(0,2.959,0),Vector3(.27,.274,.173),DARK)
		m.paw(Vector3(0,2.973,.177),.21,GOLD)
		lib[str(d)]=m.mesh(5)
	m=Kit.new()
	# Glowing eyes peering through wild blackberry vines.
	m.ball(Vector3(0,-.163,0),Vector3(1.24,.787,.591),Color("17132c"),Vector3.ZERO,18)
	for j in 19:
		var a:=j*TAU/19.
		var base:=Vector3(sin(a)*1.127,cos(a)*.708-.11,.264)
		var tint:=Color("362037") if j%2 else Color("4c2d47")
		m.ball(base,Vector3(.477,.345,.234),tint,Vector3(.15,0,a),9)
		m.leaf(base,base+Vector3(.446*sin(a+.38),.536*cos(a+.38),.212),.187,tint.lightened(.067),1.382)
		m.leaf(base,base+Vector3(.533*sin(a-.349),.41*cos(a-.349),.24),.153,Color("40283f"),.83)
	for s in [-1,1]:
		m.ball(Vector3(.32*s,.07,.59),Vector3(.249,.13,.11),Color("ffb21e"),Vector3(0,0,s*.31))
		m.ball(Vector3(.32*s,.07,.694),Vector3(.035,.092,.027),Color("4e152c"))
		m.ball(Vector3(.32*s-.036,.115,.724),Vector3.ONE*.025,LIGHT)
	lib.eyes=m.mesh(2)

func place(root:Node3D, key:String, p:Vector3) -> MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.mesh=lib[key]
	item.position=p
	root.add_child(item)
	return item

func layout(root: Node3D, leg: Dictionary) -> void:
	for ob in leg.hazards:
		if ob.kind=="log":
			var log_piece:=LogScene.instantiate()
			log_piece.setup(6.68)
			log_piece.position.z=-ob.at
			root.add_child(log_piece)
			Kit.contact(root,log_piece.position,8.53,.92)
		elif ob.kind=="stream":
			brook.place(root,ob.at)
		elif ob.lanes.is_empty():
			ob.node=place(root,ob.kind,Vector3(0,0,-ob.at))
			ob.node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		else:
			for lane in ob.lanes:
				var item:=place(root,"barrel" if leg.bridge else ob.kind,Vector3(lane*2.,0,-ob.at))
				item.rotation.y=.494*sin(ob.at*3.1+lane*2.4)
				Kit.contact(root,Vector3(lane*2.,0,-ob.at),2.66,1.86)
	for it in leg.loot:
		var is_star:bool=it.height>0
		var p:=Vector3(it.lane*2.,it.height if is_star else .18,-it.at)
		var item:=place(root,"kite%d"%it.kite if it.has("kite") else "star" if is_star else "track",p)
		if not is_star:
			item.rotation.x=-1.04
			item.rotation.y=.15*sin(it.at*1.2)
		item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		it.node=item
		item.visible=not it.gift
	if leg.turn:
		var d:int=leg.turn
		place(root,str(d),Vector3(0,.024,-leg.size-3.88))
		if leg.fork:
			for j in 3:
				place(root,"thorns",Vector3(-d*7.,0,-leg.size+1.55*j-1.55))
			place(root,"eyes",Vector3(-d*7.15,1.54,-leg.size)).rotation.y=.8*d
