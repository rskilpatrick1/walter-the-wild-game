extends Node3D
# Local +Z is the front of the puppet. The same rig waves, runs and lands.
const Kit = preload("res://art/kit.gd")
const SKIN := Color("ffbd8a")
const TEE := Color("ff5727")
const GOLD := Color("ffb22b")
const DENIM := Color("31599a")
var hips := Node3D.new()
var chest := Node3D.new()
var head := Node3D.new()
var arms := []
var elbows:=[]
var hands:=[]
const Hand=preload("res://art/hand.gd")
var welcome:=1.
var legs := []
var knees := []
var eyes := Node3D.new()
var clock := 0.
var stride := 0.

func joint(parent: Node3D, p: Vector3) -> Node3D:
	var node := Node3D.new()
	node.position = p
	parent.add_child(node)
	return node

func _ready() -> void:
	add_child(hips)
	hips.add_child(chest)
	chest.add_child(head)
	head.add_child(eyes)
	build_face()
	build_clothes()
	for side in [-1.,1.]:
		build_limbs(side)
	pose(0.,0.,0.,0.,0.,true)

func build_face() -> void:
	var face := Kit.new()
	var gaze := Kit.new()
	face.ball(Vector3.ZERO,Vector3(.465,.455,.429),SKIN,Vector3.ZERO,32)
	face.ball(Vector3(0,-.076,.425),Vector3(.052,.043,.045),Color("fa9e6b"),Vector3.ZERO,18)
	for s in [-1.,1.]:
		face.ball(Vector3(.45*s,-.048,0),Vector3(.094,.114,.072),SKIN)
		face.ball(Vector3(.478*s,-.046,.046),Vector3(.047,.068,.03),Color("ed8863"))
		var tilt := Vector3(0,.37*s,0)
		var at := Vector3(.168*s,-.021,.395)
		gaze.ball(at,Vector3(.078,.105,.029),Color("fffdf3"),tilt,20)
		gaze.ball(at+Vector3(-.001*s,0,.014),Vector3(.064,.09,.031),Color("292138"),tilt,20)
		gaze.ball(at+Vector3(.002*s,-.016,.021),Vector3(.053,.068,.030),Color("2796be"),tilt,20)
		gaze.ball(at+Vector3(.004*s,.006,.029),Vector3(.047,.068,.026),Color("221b2a"),tilt,20)
		gaze.ball(at+Vector3(-.012,.038,.056),Vector3.ONE*.021,Color.WHITE)
		gaze.ball(at+Vector3(.026,-.03,.047),Vector3.ONE*.009,Color.WHITE)
		face.ball(Vector3(.184*s,.126,.379),Vector3(.078,.021,.02),Color("9e4b1c"),Vector3(0,.4*s,-.13*s),16)
		face.ball(Vector3(.272*s,-.123,.327),Vector3(.071,.035,.012),Color("ff906c"),Vector3(.28,.64*s,0),16)
		for i in 3:
			var x := .215+.038*i
			var y := -.116+.017*(i%2)
			var z := .429*sqrt(1.-pow(x/.465,2)-pow(y/.455,2))
			face.ball(Vector3(s*x,y,z+.011),Vector3.ONE*.008,Color("bc5c33"))
	face.smile(Vector3(0,-.19,.389),.122,.046,Color("6a3029"))
	# The darker foundation shows through in the part and at the nape.
	face.ball(Vector3(0,.17,-.068),Vector3(.508,.414,.473),Color("ed911a"),Vector3.ZERO,28)
	face.ball(Vector3(0,.028,-.154),Vector3(.48,.385,.36),Color("cd681a"),Vector3.ZERO,22)
	for i in 13:
		var a:float=(i-6)*.291
		var n:=Vector3(sin(a),0,-cos(a))
		var side:=Vector3(cos(a),0,sin(a))
		var rise:=.048*cos(i*4.3)
		face.lock(n*.229+Vector3.UP*.427,n*.735+side*.071+Vector3.UP*.03,n*.381+side*.154-Vector3.UP*(.223+rise-.137*smoothstep(1.11,1.82,absf(a))),n,.135,.083,Color("f6971c") if i%3 else Color("ffab25"))
	for i in 12:
		var a:float=(i-5.5)*.32
		var n:=Vector3(sin(a),0,-cos(a))
		var side:=Vector3(cos(a),0,sin(a))
		face.lock(Vector3(.1,.54,-.06),n*.737+Vector3.UP*.48,n*.546+side*.114+Vector3.UP*(.004+.092*sin(3.8*i)),n+Vector3.UP*.41,.157,.095,GOLD if i%3 else Color("ffc237"))
	for s in [-1.,1.]:
		face.lock(Vector3(s*.205,.489,.184),Vector3(s*.554,.293,.268),Vector3(s*.427,-.056,.18),Vector3(s,0,1),.13,.078,GOLD)
	# A swept fringe that breaks the outline in front of the ears.
	for i in 4:
		var x:=.301-.128*i
		var tip:=.059-.124*i
		face.lock(Vector3(x-.053,.477,.092),Vector3(x+.048,.406+i*.039,.507),Vector3(tip,.137+.025*i,.433-.76*tip*tip),Vector3(0,.52,1),.142,.074,Color("ffc039") if i%2 else GOLD)
	face.lock(Vector3(.084,.524,.13),Vector3(.426,.415,.44),Vector3(.383,.151,.294),Vector3(.33,.5,1),.114,.067,Color("ffaf25"))
	face.lock(Vector3(.107,.455,-.114),Vector3(.026,.785,0),Vector3(-.237,.625,.12),Vector3.UP,.097,.061,GOLD)
	face.lock(Vector3(.116,.44,-.1),Vector3(.119,.696,-.08),Vector3(.262,.642,.035),Vector3.UP,.066,.045,Color("ffca38"))
	face.mount(head,3)
	gaze.mount(eyes,3)

func build_clothes() -> void:
	var clothes := Kit.new()
	clothes.ball(Vector3.ZERO,Vector3(.251,.134,.22),DENIM)
	clothes.tube(Vector3(0,.234,0),.271,.413,TEE,Vector3.ZERO,.86,24)
	clothes.ball(Vector3(0,.432,0),Vector3(.246,.105,.206),TEE)
	clothes.tube(Vector3(0,.054,0),.272,.038,Color("ff922c"),Vector3.ZERO,.99,24)
	clothes.star(Vector3(0,.26,.255),.131,.025,Color("fff7cb"))
	# A teal hiking pack with a patch matching the collectible tracks.
	clothes.ball(Vector3(0,.241,-.232),Vector3(.247,.263,.138),Color("064957"),Vector3.ZERO,20)
	clothes.ball(Vector3(0,.253,-.257),Vector3(.233,.24,.135),Color("119e9a"),Vector3.ZERO,20)
	clothes.ball(Vector3(0,.151,-.339),Vector3(.18,.103,.082),Color("0e777d"))
	clothes.ball(Vector3(0,.297,-.384),Vector3(.104,.104,.022),Color("ffd14c"),Vector3.ZERO,18)
	clothes.paw(Vector3(0,.297,-.405),.114,Color("79402c"))
	clothes.ball(Vector3(0,.132,-.37),Vector3(.15,.057,.064),Color("09515c"),Vector3.ZERO,18)
	clothes.ball(Vector3(0,.123,-.377),Vector3(.148,.053,.063),Color("34bba8"),Vector3.ZERO,18)
	clothes.ball(Vector3(-.087,.149,-.428),Vector3(.018,.035,.014),Color("ffd45c"))
	for i in 14:
		var a:=i*TAU/14
		clothes.ball(Vector3(.087*cos(a),.297+.087*sin(a),-.398),Vector3(.007,.004,.004),Color("fff8c8"),Vector3(0,0,a+PI*.5),6)
	for s in [-1,1]:
		clothes.ball(Vector3(s*.174,.334,.174),Vector3(.036,.209,.069),Color("0c6a72"),Vector3(-.145,0,-.08*s))
		clothes.box(Vector3(s*.173,.316,.239),Vector3(.053,.033,.013),Color("ffc139"))
		clothes.tube(Vector3(.213*s,.153,-.249),.063,.14,Color("063b50"))
		clothes.tube(Vector3(.213*s,.228,-.249),.061,.018,Color("ffd45c"))
	clothes.ball(Vector3(0,.513,0),Vector3(.251,.08,.256),Color("10b5aa"))
	clothes.mount(chest,3)

func build_limbs(s: float) -> void:
	var arm := joint(chest,Vector3(.256*s,.406,0))
	var leg := joint(hips,Vector3(.123*s,0,0))
	var knee := joint(leg,Vector3(0,-.242,0))
	arms.append(arm)
	legs.append(leg)
	knees.append(knee)
	var part := Kit.new()
	part.ball(Vector3(0,-.078,0),Vector3(.109,.155,.118),TEE)
	part.tube(Vector3(0,-.163,0),.104,.055,Color("ff922c"))
	part.ball(Vector3(0,-.197,0),Vector3(.072,.108,.075),SKIN,Vector3.ZERO,16)
	part.mount(arm,3)
	var elbow:=joint(arm,Vector3(0,-.232,0))
	elbows.append(elbow)
	part=Kit.new()
	part.loft([[-.052,.036,.034],[-.031,.062,.062],[0.,.072,.072],[.048,.07,.07],[.11,.061,.059],[.169,.048,.046],[.191,.046,.044],[.209,.036,.034],[.216,.012,.011]],SKIN)
	part.mount(elbow,3)
	var hand:=Hand.new()
	hand.fit(elbow,Vector3(0,-.194,0),s,1.,SKIN,3,s<0.)
	hands.append(hand)
	part = Kit.new()
	part.ball(Vector3(0,-.11,0),Vector3(.128,.187,.122),DENIM)
	part.mount(leg,3)
	part = Kit.new()
	part.tube(Vector3(0,-.043,0),.111,.174,DENIM,Vector3.ZERO,1.08)
	part.tube(Vector3(0,-.119,0),.118,.069,Color("5286bf"))
	part.ball(Vector3(0,-.173,0),Vector3(.081,.095,.082),SKIN)
	part.loft([[-.09,.004,.004,0,-.236],[-.078,.051,.045,0,-.235],[-.041,.081,.066,0,-.232],
		[.014,.088,.071,0,-.227],[.065,.095,.062,0,-.233],[.112,.108,.053,0,-.241],
		[.141,.097,.041,0,-.25],[.163,.063,.028,-s*.021,-.253],[.172,.001,.001,-s*.033,-.251]],SKIN,true,20)
	for toe in 5:
		part.ball(Vector3(s*(-.072+toe*.036),-.261,.166-.006*toe),Vector3(.029,.035,.05)*(1.-.093*toe),SKIN,Vector3.ZERO,14)
	part.mount(knee,3)

func pose(dt: float, pace: float, jump: float, lean: float, bump: float, greeting: bool) -> void:
	clock += dt
	stride += dt*pace*15.
	var wave := sin(stride)
	var air := smoothstep(0.,.42,jump)
	welcome=move_toward(welcome,1. if greeting else 0.,dt*4.)
	var hi:=smoothstep(0.,1.,welcome)
	eyes.scale.y=.052+.948*smoothstep(.014,.089,absf(fmod(clock,3.64)-3.49))
	eyes.position.y=-.024*(1.-eyes.scale.y)
	var footfall:=.067*wave*wave-.024
	hips.position.y=.541+lerpf(-.006,footfall,minf(1.,pace))*(1.-air)
	chest.position.y=.009*sin(clock*3.)*hi
	chest.rotation=Vector3(.177*pace-.51*bump+.092*air,.153*wave*pace,lean*.25-.044*wave*pace+hi*.039*sin(clock*2.2))
	head.position=Vector3(0,.927,.036)
	head.rotation=Vector3(-chest.rotation.x*.78-.039+.029*sin(clock*3.5)*hi,lerpf(-.136*wave,.118*sin(clock*1.6),hi),.059*sin(2.*clock)-.055)
	for i in 2:
		var s:=i*2.-1.
		var swing:=s*wave
		var greeting_pose:=Vector3(.174,-.3,1.706+.043*sin(clock*5.)) if i==1 else Vector3(-.16,0,-.336+.041*sin(clock*3.))
		var run_pose:=Vector3(lerpf(.212+swing*.886*pace,-.337+s*.39,air),0,s*(.224+.11*pace+air*1.02))
		arms[i].rotation=run_pose.lerp(greeting_pose,hi)
		elbows[i].rotation=Vector3(lerpf(lerpf(-.858+swing*.294,-.27,air),-.084,hi),0,hi*(.707+.082*sin(clock*6.4)) if i==1 else 0.)
		hands[i].pose(hi if i==1 else 0.,clock*6.4,minf(pace,1.))
		legs[i].rotation=Vector3(lerpf(-.23*pace-swing*.82*pace,-.46-s*.77,air),0,s*(.071+.055*hi))
		knees[i].rotation.x=lerpf(.23*pace+maxf(0.,cos(stride)*s)*1.19*pace,.97,air)
	legs[0].rotation.x-=.039*hi
