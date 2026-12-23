extends Node3D
const Kit=preload("res://art/kit.gd")
const INK:=Color("201934")
const CREAM:=Color("fff1c9")
const HONEY:=Color("ffb02d")
const BROWN:=Color("79412b")
const TAN:=Color("e89a52")
var cast:={}
var limbs:={}
var parents:=[]
var family_arms:={}
const Hand=preload("res://art/hand.gd")
var who:=""
var t:=0.
var warned:=false
var passed:=false
var ducked:=false
var chase:=false
var gift:=false
var called:=false
var flank:=1.
var ground:={}
var stride:=0.
var last_z:=0.
var last_x:=0.
var steering:=0.

func actor(key:String) -> Node3D:
	var a:=Node3D.new()
	a.name=key
	add_child(a)
	a.hide()
	cast[key]=a
	limbs[key]=[]
	return a

func eyes(m, center:Vector3, gap:float, radius:float, color:=INK) -> void:
	for s in [-1,1]:
		var p:=center+Vector3(gap*s,0,0)
		m.ball(p,Vector3(.87,1.,.55)*radius,color,Vector3.ZERO,16)
		if color!=INK: m.ball(p+Vector3(0,0,.39*radius),Vector3(.47,.8,.26)*radius,INK)
		m.ball(p+Vector3(-.23,.36,.53)*radius,Vector3.ONE*radius*.23,Color.WHITE)

func _ready() -> void:
	bird(false)
	bird(true)
	bear()
	Kit.contact(cast.major,Vector3.ZERO,2.73,1.63)
	beast(false)
	beast(true)
	adult(false)
	adult(true)
	for key in ["cat","coyote"]:
		ground[key]=Kit.contact(self,Vector3.ZERO,1.42,2.31)
		ground[key].hide()

const Plumage=preload("res://art/plumage.gd")

func bird(owl:bool) -> void:
	var key:="owl" if owl else "polly"
	var a:=actor(key)
	if owl: Plumage.horned_owl(a)
	else: Plumage.nuthatch(a)
	Plumage.wings(a,owl,limbs[key])
	a.scale=Vector3.ONE*(1.155 if owl else .743)

const Wildlife=preload("res://art/wildlife.gd")
func bear() -> void:
	var a:=actor("major")
	Wildlife.bear(a,limbs.major)

func beast(cat:bool) -> void:
	var key:="cat" if cat else "coyote"
	var a:=actor(key)
	Wildlife.quadruped(cat,a,limbs[key])

func adult(dad:bool) -> void:
	var key:="dad" if dad else "mom"
	var a:=actor(key)
	parents.append(a)
	family_arms[key]=[]
	var m:=Kit.new()
	var shirt:=Color("20836b") if dad else Color("9f5bc5")
	var hair:=Color("964b29") if dad else Color("603026")
	var skin:=Color("ffc08c")
	m.ball(Vector3(0,1.26,0),Vector3(.404,.57,.308),shirt,Vector3.ZERO,16)
	if not dad: m.tube(Vector3(0,.93,0),.48,.64,shirt,Vector3.ZERO,.67)
	m.ball(Vector3(0,2.06,0),Vector3(.418,.443,.39),skin,Vector3.ZERO,22)
	m.ball(Vector3(0,2.286,-.06),Vector3(.45,.3,.42),hair,Vector3.ZERO,18)
	m.ball(Vector3(-.133,2.363,.236),Vector3(.32,.118,.178),hair,Vector3(0,0,.29))
	if dad: m.ball(Vector3(0,1.864,.131),Vector3(.381,.291,.282),hair,Vector3.ZERO,18)
	else: m.ball(Vector3(0,1.987,-.19),Vector3(.512,.674,.322),hair)
	eyes(m,Vector3(0,2.106,.356),.162,.069)
	m.smile(Vector3(0,1.887,.416 if dad else .366),.111,.046,Color("5a2326"))
	m.ball(Vector3(0,2.009,.396),Vector3(.057,.043,.048),Color("f89d6c"))
	var trim:=Color("54c4a6") if dad else Color("f088ab")
	m.ball(Vector3(0,1.653,0),Vector3(.326,.099,.264),trim)
	if dad: m.tube(Vector3(0,.85,0),.341,.087,BROWN,Vector3.ZERO,1.077,22)
	else: m.tube(Vector3(0,.641,0),.485,.063,trim,Vector3.ZERO,.971,28)
	if not dad:
		m.ball(Vector3(-.264,2.42,-.284),Vector3(.295,.29,.297),hair)
		m.ball(Vector3(-.276,2.419,-.111),Vector3(.279,.266,.149),trim)
		m.star(Vector3(0,1.576,.264),.085,.024,HONEY)
	else:
		m.box(Vector3(0,.85,.348),Vector3(.138,.087,.035),HONEY)
		for j in 3: m.ball(Vector3(.0,1.516-.174*j,.312-.053*max(1-j,0)),Vector3.ONE*.024,CREAM)
	for j in 4:
		var x:=.284-j*.137
		m.lock(Vector3(.152,2.541,.014),Vector3(x,2.559,.448),Vector3(x-.136,2.295+.038*sin(j),.364-.73*(x-.136)**2),Vector3.BACK,.121,.066,hair.lightened(.034*j))
	for s in [-1.,1.]:
		m.ball(Vector3(s*.418,2.011,0),Vector3(.079,.104,.067),skin)
		m.ball(Vector3(s*.166,2.226,.353),Vector3(.09,.019,.021),hair,Vector3(0,s*.41,-s*.137))
		m.ball(Vector3(s*.252,2.002,.306),Vector3(.067,.032,.015),Color("fa8e69"),Vector3(.18,s*.649,0))
		m.lock(Vector3(.131*s,2.478,.123),Vector3(.494*s,2.463,.271),Vector3(.401*s,2.03 if dad else 1.53,.115),Vector3(s,0,1),.118,.061,hair)
		m.tube(Vector3(s*.183,.516,0),.146,.791,Color("424468") if dad else skin,Vector3.ZERO,.951,18)
		m.ball(Vector3(s*.183,.069,.073),Vector3(.179,.062,.268),Color("492e32"))
		Kit.contact(a,Vector3(s*.183,0,.07),.714,.926)
		m.ball(Vector3(s*.183,.137,.051),Vector3(.17,.14,.266),hair)
		var arm:=Kit.new()
		arm.loft([[-.088,.009,.01],[-.055,.098,.099],[.025,.143,.142],[.147,.151,.151],[.293,.131,.134],[.351,.12,.122],[.373,.124,.126,0,0,trim],[.394,.122,.125,0,0,trim],[.404,.084,.089,0,0,trim]],shirt,false,18)
		arm.ball(Vector3(0,-.402,0),Vector3(.106,.123,.105),skin,Vector3.ZERO,16)
		var item:=arm.mount(a)
		item.position=Vector3(.358*s,1.561,0)
		var fore:=Kit.new()
		fore.loft([[-.067,.039,.04],[-.044,.074,.077],[0.,.101,.101],[.072,.104,.1],[.141,.094,.09],[.264,.074,.066],[.329,.062,.06],[.349,.032,.033]],skin)
		var elbow:=fore.mount(item)
		elbow.position=Vector3(0,-.428,0)
		var hand:=Hand.new()
		hand.fit(elbow,Vector3(0,-.329,0),s,1.374,skin,0,(s<0.)==dad)
		family_arms[key].append([item,elbow,hand])
	m.mount(a)
	if dad: a.scale=Vector3.ONE*1.084

func family(phase:float, time:float, remaining:=0.) -> void:
	for i in 2:
		var s:=i*2.-1.
		var p:Node3D=parents[i]
		p.show()
		p.position=Vector3(s*lerpf(1.54,1.011,phase),0,lerpf(-1.73,-.3,phase)-remaining)
		p.rotation.y=-s*.163
		p.rotation.z=.021*sin(3.3*time+1.85*i)
		var arm:Array=family_arms[p.name][i]
		var other:Array=family_arms[p.name][1-i]
		var beat:=time*(4.79+i*.426)+i*2.4
		arm[0].rotation=Vector3(.094,-s*.327,s*(1.97+.06*sin(beat)))
		arm[1].rotation=Vector3(-.185,0,s*(.662+.12*sin(beat)))
		arm[2].pose(1.,beat,0.)
		other[0].rotation=Vector3(-.136,0,-s*(.237+phase*.63))
		other[1].rotation=Vector3(-.346,0,-s*phase*.672)
		other[2].pose(0.,beat,0.)

func reset() -> void:
	for a in cast.values(): a.hide()
	for shade in ground.values(): shade.hide()
	who=""
	t=0.
	warned=false
	passed=false
	ducked=false
	called=false
	chase=false
	gift=false

func begin(friend:String) -> void:
	reset()
	stride=0.
	steering=0.
	last_x=0.
	last_z=6. if friend=="coyote" else -2.49
	who=friend
	if friend=="return": who="polly"
	cast[who].show()
	chase=who=="coyote"

func animate(dt:float, distance:float, x:float,travel:=0.,hazards:=[]) -> void:
	if who=="": return
	t+=dt
	var a:Node3D=cast[who]
	match who:
		"polly","owl":
			var owl:=who=="owl"
			var k:=smoothstep(2.16,3.14,t)
			if owl:
				var leave:=smoothstep(2.796,3.94,t)
				var bank:=smoothstep(2.759,3.48,t)
				var away:float=flank if ducked else flank*smoothstep(3.093,3.48,t)
				a.position=Vector3(x+2.73*bank*away,3.06-1.071*k+6.*leave,-13.+12.72*k+11.*leave)
				a.rotation=Vector3(.18*sin(k*PI)-.48*bank,.341*bank*away,.479*bank*away)
			else:
				var enter:=smoothstep(0.,1.33,t)
				var leave:=smoothstep(5.23,6.53,t)
				a.position=Vector3(2.53+.271*sin(t*2.),4.9-2.374*enter+.144*sin(t*4)+5.*leave+1.104*exp(-.5*pow((distance-20.)/3.3,2.)),2.6-3.87*enter-16.*leave)
				a.rotation=Vector3(-.109+.053*cos(t*5.24),-1.258+.17*sin(t*2.82)-.787*leave+.292*(1.-smoothstep(2.16,3.45,t)),.102+.165*cos(4.*t))
			Plumage.beat(limbs[who],owl,t)
			if t>(4.32 if owl else 6.55): reset()
		"major":
			a.position=Vector3(3.85,0,distance-47.)
			a.rotation.y=-.42
			Wildlife.greet(limbs.major,t,atan2(x-3.85,47.-distance)+.42)
			gift=distance>13.
			if distance>54.: reset()
		"coyote","cat":
			var cat:=who=="cat"
			var start:=smoothstep(0.,1.33,t)
			var end:=smoothstep(6.8,8.38,t)
			var side:=flank*(2.961+3.3*(1.-start+end)+.097*sin(t*3.2) if cat else 3.021+.062*sin(t*4.))
			var z:float=-2.24+.48*sin(t*2.) if cat else 6.-5.196*start+.311*sin(t*3.2)+12.*end
			var lift:=0.
			var low:=0.
			for ob in hazards:
				var d:float=ob.at-distance+z
				if absf(d)>6.5: continue
				var approach:=1.-smoothstep(1.44,6.24,absf(d))
				if ob.kind in ["stream","log"]:
					lift=(.93 if cat else 1.064)*maxf(0.,1.-pow(d/4.49,2))
				elif ob.kind=="branch":
					low=approach
					side-=flank*.286*approach
				elif int(flank) in ob.lanes:
					side+=flank*.457*approach
			# Point along the path of travel so a planted foot does not slip
			# sideways when the animal veers onto the verge.
			var forward:=maxf(0.,travel+last_z-z)
			var across:float=side-last_x if last_x!=0. else 0.
			last_x=side
			var yaw:=clampf(atan2(-across,maxf(.068,forward)),-.53,.53)
			steering=move_toward(steering,yaw,dt*1.63)
			stride+=Vector2(across,forward).length()/(a.scale.x*(Wildlife.STRIDE_CAT if cat else Wildlife.STRIDE_DOG))
			last_z=z
			a.position=Vector3(side,lift,z)
			a.scale.y=(.847 if cat else 1.092)*(1.-.16*low)
			ground[who].show()
			ground[who].position=Vector3(side,.018,z)
			a.rotation.y=PI+steering
			Wildlife.run(limbs[who],cat,t,flank,stride,lift,low)
			if t>7.18: chase=false
			if t>8.47: reset()
