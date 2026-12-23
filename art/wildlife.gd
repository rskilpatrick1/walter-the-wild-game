extends RefCounted
const Kit=preload("res://art/kit.gd")
const BLACK=Color("171520")
const CREAM=Color("f3deb9")
const FOX=Color("9b714d")
const SLATE=Color("2c2b39")
const MINK=Color("362b2a")
const ROOT=Color("211e24")
const CLAW=Color("a59176")

# Tapered locks break up the outline where long guard hairs overlap.
static func tuft(m,p:Vector3,v:Vector3,n:Vector3,r:float,c:Color) -> void:
	m.lock(p-n*r*.74,p+.49*v+n*.06*r,p+v*.78-n*r*.51,n,r*.77,.321*r,c.darkened(.067))

static func bear(a:Node3D,parts:Array) -> void:
	var m:=Kit.new()
	# Long haunches and heavy, plantigrade feet. The upper body can
	# turn to watch Walter pass without spinning the feet on the ground.
	for s in [-1.,1.]:
		m.loft([[-1.41,.241,.304,.355*s,-.052],[-1.021,.36,.404,.352*s,-.063],
			[-.748,.33,.358,.397*s,.018],[-.502,.279,.305,.431*s,.023],
			[-.31,.235,.271,.459*s,-.036],[-.124,.229,.266,.473*s,.028]],ROOT,false,21)
		m.ball(Vector3(.462*s,.142,.099),Vector3(.26,.147,.397),ROOT,Vector3.ZERO,18)
		for j in 5:
			var p:=Vector3(s*(.444+(j-2)*.088),.104,.412-.019*absf(j-2))
			m.ball(p,Vector3(.062,.082,.119),MINK)
			m.limb(p+Vector3(0,.012,.084),p+Vector3(0,-.023,.161),.027,.006,CLAW)
		Kit.contact(a,Vector3(.47*s,.002,.09),1.11,1.38)
	m.mount(a,8)
	var chest:=Node3D.new()
	a.add_child(chest)
	chest.position.y=1.04
	parts.append(chest)
	m=Kit.new()
	m.loft([[-2.992,.188,.198,0,.092],[-2.821,.422,.409,0,.063],[-2.56,.54,.498,0,.013],
		[-2.339,.644,.567,0,-.012],[-2.124,.693,.609,0,-.041],[-1.848,.698,.634,0,-.02],
		[-1.628,.717,.639,0,.002],[-1.298,.811,.71,0,.011],[-1.078,.79,.669,0,.018],
		[-.853,.678,.563,0,.052],[-.711,.468,.388,0,.049],[-.647,.074,.092]],MINK,false,36)
	for j in m.vertices.size():
		var p:=m.vertices[j]
		var collar:=smoothstep(.28,.55,p.z)*exp(-pow((p.y-2.285+.294*absf(p.x))/.236,2))
		m.colors[j]=ROOT.lerp(MINK,.22+.72*smoothstep(.751,2.601,p.y)).lerp(Color("674938"),.61*collar)
		if j>=72 and j<330 and absf(m.normals[j].x)>.922 and j%3!=1:
			var n:Vector3=m.normals[j]
			tuft(m,p-.006*n+Vector3.UP*.044*cos(j*58.1),Vector3((.079+.042*sin(j*1.58))*n.x,-.19-.087*sin(j*3.4),.057*n.z+.041*cos(j*4.77)),n,.049+.016*cos(j*2.17),m.colors[j])
	var body:=m.mount(chest,8)
	body.position.y=-1.04
	var head:=Kit.new()
	var muzzle:=Color("a87851")
	# Single bridge from forehead to nose, lighter guard hairs on the muzzle.
	head.loft([[-.433,.146,.211,0,.006],[-.3,.382,.374,0,.014],[-.124,.468,.432,0,.025],
		[.08,.486,.427,0,.015],[.24,.428,.377,0,-.009],[.372,.36,.317,0,-.039],
		[.46,.282,.273,0,-.065],[.556,.227,.224,0,-.089],[.691,.203,.195,0,-.119],
		[.81,.165,.15,0,-.136],[.882,.109,.091,0,-.122],[.902,.023,.038,0,-.096]],MINK,true,32)
	for j in head.vertices.size():
		var p:=head.vertices[j]
		var snout:=smoothstep(.375,.65,p.z-.31*absf(p.x)+.138*p.y)
		head.colors[j]=ROOT.lerp(Color("534039"),.47+.34*sin(14.*p.y+3.*p.z)).lerp(muzzle,snout).lerp(Color("d1a772"),snout*smoothstep(.146,.321,-p.y))
	head.loft([[.75,.11,.071,0,-.075],[.819,.163,.099,0,-.066],
		[.904,.144,.091,0,-.079],[.95,.094,.059,0,-.081],[.959,.024,.021,0,-.091]],BLACK,true,20)
	for s in [-1.,1.]:
		# Oval pinnae set on the sides of the crown with a deep inner cup.
		head.ball(Vector3(s*.367,.334,-.121),Vector3(.137,.161,.102),ROOT,Vector3(-.225,.48*s,-.357*s),20)
		head.ball(Vector3(s*.38,.354,-.075),Vector3(.089,.125,.065),Color("64483a"),Vector3(-.225,.48*s,-.357*s),18)
		head.ball(Vector3(s*.387,.348,-.052),Vector3(.08,.112,.059),BLACK,Vector3(-.225,.48*s,-.357*s),18)
		head.ball(Vector3(s*.079,-.071,.933),Vector3(.045,.029,.024),Color("06060b"),Vector3(0,.4*s,.23*s))
		head.lock(Vector3(s*.023,-.209,.871),Vector3(s*.174,-.248,.789),Vector3(s*.234,-.178,.493),Vector3(s,0,.3),.014,.012,BLACK)
		var eye:=Vector3(.211*s,.076,.429)
		var rot:=Vector3(0,.54*s,.113*s)
		head.ball(eye,Vector3(.083,.056,.032),ROOT,rot,20)
		head.ball(eye+Vector3(.005*s,0,.016),Vector3(.055,.048,.031),Color("120e10"),rot,20)
		head.ball(eye+Vector3(.009*s,-.006,.03),Vector3(.038,.036,.023),Color("985328"),rot,18)
		head.ball(eye+Vector3(.012*s,.003,.043),Vector3(.031,.03,.017),BLACK,rot,18)
		head.ball(eye+Vector3(.001*s,.016,.058),Vector3.ONE*.009,Color("fffad9"))
		for j in 14:
			var t:=j/14.
			var n:=Vector3(.78*s,.1-t*.49,.57)
			tuft(head,Vector3((.361-.058*t)*s,.164-.429*t,.236),Vector3(.081*s,-.166-.066*cos(j*4.),-.083),n,.051,Color("443229"))
	parts.append(head.mount(body,8))
	parts[1].position=Vector3(0,2.927,.314)
	parts[1].scale=Vector3(.93,.964,1.139)
	for s in [-1.,1.]:
		var arm:=Kit.new()
		arm.loft([[-.255,.091,.129],[-.158,.229,.231],[-.012,.283,.287],
			[.254,.288,.292],[.438,.247,.253],[.604,.225,.231,0,.023],
			[.826,.197,.202,0,.131],[.931,.172,.157,0,.153]],MINK,false,20)
		for j in arm.vertices.size():
			var p:=arm.vertices[j]
			arm.colors[j]=ROOT.lerp(MINK,smoothstep(-.846,.173,p.y))
			if j%3 and j<112 and j>25 and absf(arm.normals[j].x)>.89:
				var n:Vector3=arm.normals[j]
				tuft(arm,p-n*.012,Vector3(n.x*.067,-.213+.065*cos(j),n.z*.048+.047*sin(j*1.7)),n,.052,arm.colors[j])
		var item:=arm.mount(body,8)
		item.position=Vector3(.599*s,2.218,.026)
		item.rotation=Vector3(-.35,-.34,.256*s)
		var paw:=Kit.new()
		paw.loft([[-.118,.132,.141],[.014,.183,.194],[.179,.202,.148,0,.028],
			[.292,.21,.119,0,.051],[.356,.139,.088,0,.057]],ROOT,false,20)
		paw.ball(Vector3(0,-.178,.159),Vector3(.159,.119,.039),Color("694a42"))
		for j in 5:
			var p:=Vector3(s*(j-2)*.085,-.341+.017*absf(j-2),.063)
			paw.ball(p,Vector3(.062,.123,.105),ROOT)
			paw.ball(p+Vector3(0,-.02,.092),Vector3(.041,.059,.019),Color("815849"))
			paw.limb(p+Vector3(0,-.082,.019),p+Vector3(0,-.158,.068),.026,.004,CLAW,9)
		var wrist:=paw.mount(item,8)
		wrist.position=Vector3(0,-.872,.143)
		parts.append(item)
		parts.append(wrist)
	var stars:=Kit.new()
	for pos in [Vector2(-.48,2.265),Vector2(-.21,2.145),Vector2(.043,2.023),Vector2(.229,1.82),Vector2(.258,1.47),Vector2(.531,1.415),Vector2(.526,1.787)]:
		var x:float=pos.x-.071
		var y:float=pos.y
		var radius:=.696+.125*smoothstep(1.4,1.91,3.2-y)
		var z:float=(radius-.068)*sqrt(1.-pow(x/radius,2))+.054-.039*smoothstep(1.86,2.28,y)
		stars.star(Vector3(x,y,z),.079,.035,Color("fff3a2"))
		stars.ball(Vector3(x,y,z+.014),Vector3.ONE*.032,Color.WHITE)
	stars.mount(body,2)

static func greet(parts:Array,t:float,angle:float) -> void:
	parts[0].rotation=Vector3(.019*sin(t*2.7),angle*.348,-.111+.034*sin(2.3*t))
	parts[1].rotation=Vector3(.106+.057*cos(t*3.18),clampf(angle*.646-.31,-.839,.822),.074*sin(t*2.3))
	parts[2].rotation=Vector3(-.262,-.012,-1.94+.15*sin(4.6*t))
	parts[3].rotation=Vector3(.078,-.038,-.902+.416*sin(4.6*t-.53))
	parts[4].rotation.x=-.21+.06*sin(2.3*t)
	parts[5].rotation=Vector3(.184,-.955,-.217)


static func head(cat:bool,parent:Node3D) -> Node3D:
	var m:=Kit.new()
	var coat:=SLATE if cat else FOX
	var lip:=Color("5e5964") if cat else CREAM
	var length:=.356 if cat else .619
	var skull:=[[-.324,.012,.013],[-.27,.194,.187,0,.027],[-.166,.28,.257,0,.042],
		[-.014,.305,.29,0,.039],[.124,.275,.245,0,.024],
		[.218,.219,.194,0,-.012]]
	if cat:
		skull.append_array([[.275,.141,.11,0,-.052],[.306,.033,.033,0,-.076]])
	else:
		skull.append_array([[.262,.188,.157,0,-.049],[.31,.166,.129,0,-.077],[.427,.123,.113,0,-.089],[.533,.096,.087,0,-.081],[length,.055,.045,0,-.059]])
	m.loft(skull,coat,true,32,lip)
	if not cat:
		for i in m.vertices.size():
			var p:=m.vertices[i]
			var mask:=smoothstep(.065,.18,p.y+.061*sin(24.*p.x+1.57))
			var jaw:=smoothstep(.021,.112,-p.y+.045*sin(14.*p.z)+.058*cos(23.*p.x))
			var cheek:=smoothstep(.163,.28,absf(p.x))*smoothstep(-.21,.02,p.z)
			var tint:=Color("ae7851").lerp(Color("574942"),mask*.812+.154*cos(40.*p.x))
			var brow:=exp(-pow((absf(p.x)-.164)/.064,2)-pow((p.y-.121)/.051,2))*smoothstep(.089,.21,p.z)
			m.colors[i]=tint.lerp(Color("f9e9c8"),maxf(jaw,cheek*.89)).lerp(Color("f4d094"),.899*brow)
			if absf(p.x)>.237 and p.y<.008 and i%4==0:
				var n:=m.normals[i]
				tuft(m,p,Vector3(.083*signf(p.x),-.135+.039*cos(i*3.),-.171),n,.021,m.colors[i])
	for s in [-1.,1.]:
		# Ears have a dark outer edge, recessed warm interior and tipped pinnae.
		var h:=.459 if cat else .526
		m.loft([[-h,.003,.004,s*(.29 if cat else .367),-.088,BLACK],[-h+.029,.038,.02,s*(.284 if cat else .346),-.072,BLACK],
			[-.354,.094,.052,.243*s,-.045],[-.292,.131,.073,.213*s,-.038],
			[-.211,.145,.092,.193*s,-.037],[-.15,.126,.09,.183*s,-.047]],coat,false,16)
		m.loft([[-h+.046,.004,.006,s*(.277 if cat else .327),-.04],[-.351,.058,.017,s*.242,.003],
			[-.274,.086,.021,s*.204,.033],[-.208,.073,.016,s*.188,.042]],
			Color("975e54") if cat else Color("634139"),false,12)
		# Set the irises within the plane of the cheeks. Tip the outer
		# corners up and bring the eyelid forward over the top of the iris.
		var r:=.059 if cat else .047
		var eye:=Vector3(s*.157,.073,.221)
		var rot:=Vector3(0,s*.692,.195*s)
		var fwd:=Basis.from_euler(rot).z
		if not cat:
			m.lock(eye+Vector3(-.075*s,-.041,.05),eye+Vector3(.029*s,.025,-.005),eye+Vector3(.083*s,.046,-.116),fwd,.042,.014,Color("4b332a"))
		var orbital:=m.vertices.size()
		m.ball(eye,Vector3(r*1.29,r*.9,r*.34),BLACK,rot,18)
		m.ball(eye+fwd*.008,Vector3(r*1.06,r*.709,r*.252),Color("bbcc61") if cat else Color("ce822d"),rot,18)
		m.ball(eye+fwd*.016,Vector3(r*(.314 if cat else .616),r*.664,r*.163),Color("111018"),rot,18)
		m.ball(eye+fwd*(.016+r*.156)+Vector3(-.005,.011,0),Vector3.ONE*.0065,Color.WHITE)
		# Seat the visible surface in a shallow orbit, including the
		# highlight. At grazing angles the far eye hides behind the bridge.
		for j in range(orbital,m.vertices.size()):
			var offset:Vector3=m.vertices[j]-eye
			var advance:=offset.dot(fwd)
			var d:=offset.length_squared()-advance*advance
			m.vertices[j]+=fwd*(-.49*advance+.0077-.76*d)
		if cat:
			m.ball(Vector3(.062*s,-.085,.274),Vector3(.105,.073,.088),lip,Vector3.ZERO,16)
			for i in 3:
				m.limb(Vector3(s*.113,-.089+.019*i,.335),Vector3(s*.423,-.139+.052*i,.263),.006,.001,Color("ddd7cc"),5)
		else:

			var lip_line:=[Vector3(.054*s,-.105,.572),Vector3(.096*s,-.118,.525),Vector3(.12*s,-.128,.429),Vector3(.142*s,-.127,.369),Vector3(.154*s,-.117,.304)]
			for j in 4: m.limb(lip_line[j],lip_line[j+1],.006 if j else .002,.006 if j<3 else .002,BLACK,9)
	if cat:
		m.ball(Vector3(0,-.051,.348),Vector3(.045,.027,.024),Color("986161"))
	else:
		m.loft([[.553,.052,.042,0,-.031],[.599,.079,.06,0,-.03],[.65,.064,.048,0,-.045],[.668,.001,.001,0,-.053]],BLACK,true,16)
		for s in [-1.,1.]:
			m.ball(Vector3(.044*s,-.027,.645),Vector3(.021,.014,.012),Color("090609"))
	var node:=m.mount(parent,9)
	node.position=Vector3(0,.197,.378)
	return node


static func quadruped(cat:bool,a:Node3D,parts:Array) -> void:
	var coat:=SLATE if cat else FOX
	var dark:=BLACK if cat else Color("443933")
	var cream:=Color("4b4654") if cat else Color("f3e3c6")
	var m:=Kit.new()
	# Spine centered on the line between the hip and the shoulder.
	m.loft([[-.879,.014,.034],[-.832,.158,.18],[-.713,.237,.252],[-.581,.274,.302],
		[-.442,.26,.283,0,.016],[-.31,.223,.242,0,.039],[-.158,.209,.232,0,.027],
		[0.,.235,.276,0,-.03],[.19,.281,.342,0,-.064],[.342,.308,.38,0,-.061],
		[.467,.303,.392,0,-.038],[.586,.287,.389,0,-.007],[.69,.246,.331,0,.011],
		[.773,.159,.243,0,.028],[.836,.021,.063,0,.06]],coat,true,32)
	var body:=m.mount(a,11 if cat else 10)
	# Each foot has a mobile scapula or hip, elbow or stifle, carpus
	# or hock, and a short final segment connecting the pads to the leg.
	for k in 4:
		var s:=1. if k%2 else -1.
		var back:=k<2
		var w:=.152 if back else .139
		m=Kit.new()
		m.loft([[-.209,.041,.063],[-.146,w*.735,w*1.032],[-.043,w,w*1.289],
			[.092,w*1.02,w*1.257],[.217,w*.853,w*1.074],[.346,w*.631,w*.693],
			[.443,.069,.082],[.496,.01,.034]],coat,false,18)
		for j in m.vertices.size():
			var p:=m.vertices[j]
			m.colors[j]=coat.lerp(dark,.429*smoothstep(-.286,.103,p.y)).lerp(cream,.19*smoothstep(.182,.45,-p.y))
			m.normals[j]=m.normals[j].lerp(Vector3(s,0,0),.913*smoothstep(-.281,.012,p.y)).normalized()
		var upper:=m.mount(a,12)
		upper.material_override=Kit.material(13 if cat else 12).duplicate()
		m=Kit.new()
		var leg:=coat if cat else Color("b98551")
		m.loft([[-.072,.017,.028],[-.01,.076,.084],[.102,.08,.09],[.235,.064,.068],[.353,.047,.052],[.425,.055,.058],[.461,.034,.039]],leg,false,12)
		var lower:=m.mount(a,8)
		m=Kit.new()
		m.loft([[-.047,.021,.028],[0.,.054,.059],[.114,.044,.051],[.205,.041,.048],[.304,.059,.061],[.337,.036,.042]],leg,false,12)
		for j in m.vertices.size():
			m.colors[j]=leg.lerp(cream,.66*smoothstep(.02,.29,-m.vertices[j].y))
		var pastern:=m.mount(a,8)
		m=Kit.new()
		var sock:=coat if cat else Color("e2c090")
		m.ball(Vector3(0,.008,.028),Vector3(.076,.066,.104),sock,Vector3.ZERO,16)
		for j in 4:
			m.ball(Vector3(.037*(j-1.5),-.016,.09+.033*sin(j*PI/3.)),Vector3(.032,.045,.056),sock,Vector3.ZERO,10)
		var foot:=m.mount(a,9)
		parts.append([upper,lower,pastern,foot,Kit.contact(a,Vector3.ZERO,.46,.587)])
	m=Kit.new()
	m.loft([[-.382,.122,.13,0,.372],[-.294,.199,.197,0,.298],[-.162,.246,.25,0,.213],
		[-.034,.268,.293,0,.166],[.113,.254,.27,0,.099],[.244,.196,.186,0,.051],[.311,.049,.068,0,.048]],coat,false,22)
	var count:=m.vertices.size()
	for i in count:
		var p:=m.vertices[i]
		var v:=m.normals[i]
		var c:=coat.lerp(dark,.74*smoothstep(.035,.279,p.y*.687-p.z))
		if not cat:
			c=c.lerp(cream,smoothstep(.147,.347,p.z-p.y*.45))
			if i%2 and absf(v.x)>.89:
				tuft(m,p,Vector3(v.x*.061,-.138-.048*sin(i),-.143),v,.016,c)
		m.colors[i]=c
	var neck:=m.mount(a,9)
	neck.material_override=Kit.material(15 if cat else 14).duplicate()
	parts.append([neck,head(cat,neck),body])
	m=Kit.new()
	if cat:
		m.loft([[-1.292,.003,.004,0,.404],[-1.261,.041,.042,0,.416],[-1.196,.046,.054,0,.421],
			[-1.043,.056,.062,0,.365],[-.853,.061,.068,0,.26],[-.535,.064,.071,0,.12],
			[-.219,.074,.083,0,.052],[-.066,.087,.098,0,.039],[.05,.074,.093]],coat,true)
	else:
		m.loft([[-1.271,.003,.002,0,-.014,BLACK],[-1.216,.067,.071,0,-.02,BLACK],[-1.081,.117,.129,0,-.028,BLACK],[-.959,.139,.149,0,-.032,dark],
			[-.786,.164,.169,0,-.055],[-.548,.15,.147,0,-.033,FOX],[-.298,.126,.131,0,-.032],[-.147,.112,.118],[.08,.093,.104]],dark,true,18,Color("94755b"))
	var brush:=m.mount(a,9)
	brush.material_override=Kit.material(17 if cat else 16).duplicate()
	parts.append(brush)
	a.scale=Vector3.ONE*(.847 if cat else 1.092)

# One stride is measured in local body units. During stance the paw
# travels backwards exactly as far as the animal advances down the path.
const STRIDE_DOG:=4.44
const STRIDE_CAT:=4.2

static func bone(node:Node3D,p:Vector3,q:Vector3,length:float) -> void:
	var axis:=q-p
	node.position=p
	node.rotation.x=atan2(-axis.z,-axis.y)
	node.scale.y=axis.length()/length

static func run(parts:Array,cat:bool,time:float,side:float,cycle:float,flight:=0.,low:=0.) -> void:
	var stride:=STRIDE_CAT if cat else STRIDE_DOG
	# Hold a stretched airborne pose above the stream or log.
	var time_in_air:=smoothstep(.015,.754,flight)
	var wave:=TAU*cycle

	# The hips load first and launch the body into extension. Weight
	# then passes across the shoulders as the hind limbs gather again.
	var load:=lerpf(cos(wave-1.01),.16,time_in_air)
	var reach:=lerpf(cos(wave-2.454),1.,time_in_air)
	var flex:=.5+.5*reach
	var rise:=.042*cos(2.*wave+1.202)*(1.-time_in_air)
	var height:float=(.892 if cat else .951)+rise-.184*low
	var hip:=Vector3(0,height-.056*load,-.44-.126*flex)
	var shoulder:=Vector3(0,height+.052*load-.044,.437+.133*flex)
	var body:Node3D=parts[4][2]
	body.position=(hip+shoulder)*.5
	body.rotation=Vector3(-atan2(shoulder.y-hip.y,shoulder.z-hip.z),.026*sin(wave),.071*sin(wave+.438))
	body.scale=Vector3(1.,1.046-.083*flex,.879+.205*flex)
	var inverse:=body.transform.affine_inverse()
	var offsets:=[.0,.083,.519,.413] if not cat else [.0,.172,.525,.358]
	for i in 4:
		var rear:=i<2
		var bones:Array=parts[i]
		var u:float=fposmod(cycle-offsets[i],1.)
		var stance:=.228 if cat else .21
		var swing:=maxf(0.,(u-stance)/(1.-stance))
		var progress:=smoothstep(.016,.967,swing)
		var extension:=stride*(stance*.5-u+progress)
		var air:=maxf(0.,sin(swing*PI))
		var push:float=pow(sin(PI*minf(swing/.52,1.)),2)
		var lift:float=pow(air,1.55)*(.259 if rear else .339)+push*(.177 if rear else .021)
		extension-=push*.153 if rear else 0.
		extension=lerpf(extension,(-.943 if rear else .813)+.054*(i%2),time_in_air)
		lift=lerpf(lift,.173,time_in_air)
		push=lerpf(push,.89 if rear else .071,time_in_air)
		air=lerpf(air,.77 if rear else .153,time_in_air)
		var x:float=(1. if i%2 else -1.)*(.166 if rear else .141)
		var root:Vector3=hip if rear else shoulder
		root.x=x
		root.z+=.152*extension+.038*sin(wave)*(1. if i%2 else -1.)
		lift+=time_in_air*(.12 if rear else .201)
		var sole:=Vector3(x,.063+lift,(-.421 if rear else .542)+extension)
		# Hocks fold to the rear. A forepaw tucks under its wrist
		# during recovery, then opens as it reaches for the next plant.
		var pitch:float=clampf((.375 if rear else .018)+.892*extension-(.12 if rear else .805)*air-(.711 if rear else 0.)*push,-1.27,1.27)
		var ankle:=sole+Vector3(0,cos(pitch),-sin(pitch))*(.309 if rear else .228)
		var v:=ankle-root
		var distance:=v.length()
		var span:=maxf(distance*.5+.0001,.436)
		var bend:=sqrt(maxf(0.,span*span-distance*distance*.25))
		var joint:=root.lerp(ankle,.5)+Vector3(0,v.z,-v.y).normalized()*bend*(1. if rear else -1.)
		bone(bones[0],root,joint,.436)
		bones[0].material_override.set_shader_parameter("to_body",inverse*bones[0].transform)
		bone(bones[1],joint,ankle,.433)
		bone(bones[2],ankle,sole,.303)
		bones[3].position=sole
		bones[3].rotation.x=minf(1.58,air*(.689+.42*cos(swing*PI))+.766*push)*smoothstep(.012,.128,lift)
		var strength:=1.-smoothstep(.005,.228,lift+flight)
		bones[4].position=Vector3(sole.x,.019,sole.z+.069)
		bones[4].visible=strength>.05
		bones[4].scale=Vector3(.409*strength,1.,.57*strength)
	var glance:=smoothstep(1.036,1.626,time)*(1.-smoothstep(1.792,2.298,time))
	glance+=.77*smoothstep(4.22,4.9,time)*(1.-smoothstep(5.025,5.742,time))
	glance*=1.-maxf(low,time_in_air)
	var neck:Node3D=parts[4][0]
	neck.position=shoulder+Vector3(0,.119,.062)
	neck.rotation=Vector3(.175-.292*glance+.048*load+low*.362-time_in_air*.104,side*(.053+.481*glance),.03*sin(wave))
	neck.material_override.set_shader_parameter("to_body",inverse*neck.transform)
	var skull:Node3D=parts[4][1]
	skull.rotation=Vector3(-.072+.129*glance-.074*load-.259*low,side*(.139+.914*glance),-.087*side*glance)
	skull.position.y=.184-.038*load+.035*glance-.111*low
	var tail:Node3D=parts[5]
	tail.position=hip+Vector3(0,.076,-.206)
	tail.rotation=Vector3(-.037+glance*.302-.147*reach if cat else -.31+.113*reach,.18*sin(time*4.13)+.06*sin(wave-.77),.11*sin(time*3.21))
	tail.material_override.set_shader_parameter("to_body",inverse*tail.transform)
