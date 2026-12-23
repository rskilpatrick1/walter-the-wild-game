extends RefCounted
const Kit=preload("res://art/kit.gd")
const CAP=Color("182331")
const CHEEK=Color("fff8ea")
const SLATE=Color("647e9c")
const FLIGHT=Color("35475f")
const BARK=Color("654d40")
const BISCUIT=Color("e9c999")
const EBONY=Color("221c25")

# The bird faces local +Z. One continuous outline from rump through
# forehead keeps the breast, throat and nape together in profile.
static func nuthatch(a:Node3D) -> void:
	var m:=Kit.new()
	var sections:=[
		[-.578,.034,.038,0,.053],[-.486,.132,.118,0,.018],
		[-.338,.217,.194,0,-.006],[-.236,.249,.232,0,-.018],[-.141,.27,.255,0,-.022],[-.047,.283,.278,0,-.024],
		[.05,.286,.283,0,-.021],[.188,.262,.267,0,.005],
		[.29,.228,.243,0,.065],[.38,.21,.224,0,.119],
		[.489,.193,.194,0,.161],[.575,.153,.145,0,.181],
		[.644,.096,.09,0,.179],[.676,.026,.036,0,.177]]
	m.loft(sections,SLATE,true,32)
	for i in sections.size():
		for j in 32:
			var y:=sin(TAU*j/32.)
			var hue:=Color("f6ffff")
			if i<8:
				hue=Color("f6ffff").lerp(SLATE,smoothstep(-.46,.01,y))
				if i<3: hue=hue.lerp(Color("be6832"),smoothstep(.39,1.,-y)*.91)
			else:
				var border:float=[-.14,.363,.48,.48,.29,.11][i-8]
				hue=Color("f6ffff").lerp(CAP,smoothstep(border-.116,border+.099,y))
			m.colors[i*32+j]=hue
	# The simple white cheek frames one dark eye in profile.
	for s in [-1.,1.]:

		var p:=Vector3(.181*s,.197,.513)
		m.ball(p,Vector3(.027,.043,.045),Color("737479"),Vector3(0,-s*.31,0),16)
		m.ball(p+Vector3(.005*s,0,.004),Vector3(.031,.041,.043),Color("101421"),Vector3(0,-s*.31,0),18)
		m.ball(p+Vector3(.029*s,.015,.02),Vector3.ONE*.009,CHEEK)
		# Outer tail feathers have a white splash and a dark terminal band.
		for i in 4:
			var x:float=s*(.026+i*.047)
			var end:=Vector3(x,.062,-.902+.022*i)
			m.lock(Vector3(.039*s,.097,-.38),Vector3(x*.79,.089+.005*i,-.781),end,Vector3.UP,.057,.018,FLIGHT if i<3 else CHEEK)
		for j in 3:
			m.limb(Vector3(.102*s,-.182,-.189),Vector3(.104*s,-.2,-.301),.014,.008,CAP)
			m.limb(Vector3(.104*s,-.2,-.301),Vector3(s*(.076+.033*j),-.179,-.386),.009,.004,CAP,6)
	# Slightly upturned black upper mandible and a slate lower cutting edge.
	m.loft([[.586,.061,.053,0,.163],[.682,.044,.036,0,.16],[.799,.024,.019,0,.17],[.914,.003,.003,0,.191]],CAP,true,14,Color("818692"))
	m.mount(a,7)

static func horned_owl(a:Node3D) -> void:
	var m:=Kit.new()
	var cross_sections:=[]
	for i in 42:
		var u:=i/41.
		var z:=lerpf(-.941,.608,u)
		var h:=sqrt(maxf(.002,1.-pow((z+.1665)/.775,2)))
		var bell:=smoothstep(-.894,.318,z)
		cross_sections.append([z,(.28+.183*bell)*h,(.23+.284*bell)*h,0.,-.121*bell])
	m.loft(cross_sections,BARK,true,44)
	for i in m.vertices.size():
		var v:=m.vertices[i]
		var bar:=smoothstep(-.44,.39,cos(v.z*56.-2.3*absf(v.x)+.6*sin(v.x*35.)))
		var band:=smoothstep(-.58,-.179,v.z)
		var fleck:=smoothstep(.61,.94,cos(40.*v.x+2.*v.z))
		m.colors[i]=Color("eccda0").lerp(Color("513c32"),.17+.52*bar+.22*fleck).lerp(BARK,smoothstep(-.13,.09,v.y)*band)
	m.ball(Vector3(0,.18,.402),Vector3(.459,.389,.366),BARK,Vector3.ZERO,26)
	m.ball(Vector3(0,-.105,.499),Vector3(.262,.132,.202),CHEEK)
	for s in [-1.,1.]:
		# The face discs meet around the bill beneath the brow.
		var eye:=Vector3(.171*s,.199,.721)
		var rot:=Vector3(0,.343*s,0)
		m.ball(eye-Vector3(0,.02,.136),Vector3(.238,.256,.158),Color("382c28"),rot,26)
		var start:int=m.vertices.size()
		m.ball(eye-Vector3(0,.019,.117),Vector3(.218,.227,.159),Color("ab7246"),rot,32)
		for k in range(start,m.vertices.size()):
			var v:=m.vertices[k]-eye
			var t:=atan2(v.y,v.x)
			var rad:=Vector2(v.x,v.y).length()
			var ring:=smoothstep(.096,.19,rad+.011*sin(t*15.))
			m.colors[k]=Color("402b27").lerp(Color("cc935c"),ring).darkened(.22*absf(sin(t*21.)))
		m.ball(eye-Vector3.BACK*.015,Vector3(.119,.113,.073),EBONY,rot,20)
		m.ball(eye+Vector3(.008*s,0,.025),Vector3(.078,.074,.049),Color("ffbb16"),rot,22)
		m.ball(eye+Vector3(.008*s,0,.052),Vector3(.05,.053,.029),Color("17141c"),rot,20)
		m.ball(eye+Vector3(-.017,.029,.081),Vector3.ONE*.014,CHEEK)
		for j in 3:
			var c:=Color("392c26") if j==2 else Color("c2a681")
			m.lock(Vector3(0,.255+j*.031,.82-j*.034),Vector3(.231*s,.417+j*.031,.741),Vector3(.415*s,.409+j*.055,.52),Vector3.BACK,.035,.029,c)
			m.lock(Vector3(.18*s,.437,.449),Vector3(.34*s,.553,.429),Vector3((.453-.069*j)*s,.725-.047*j,.243),Vector3.BACK,.071,.053,BARK if j else EBONY)
		for j in 4:
			m.lock(Vector3(0,.04,-.545),Vector3(.057*s*j,0,-.964),Vector3(s*(j+.5)*.088,.021,-1.247+.037*j),Vector3.UP,.081,.023,BARK)
	m.loft([[.665,.083,.085,0,.122],[.78,.069,.076,0,.128],[.855,.043,.065,0,.093],[.879,.007,.033,0,.038]],Color("403c43"),true,12)
	m.limb(Vector3(0,.103,.849),Vector3(0,-.019,.859),.046,.004,EBONY,10)
	m.mount(a,7)

# Fan the primaries from the wrist and overlap the roots with the
# secondaries. Each wrist trails the leading edge by part of a wingbeat.
static func wings(a:Node3D, owl:bool, parts:Array) -> void:
	var cover:=BARK if owl else SLATE
	var tips:=Color("47372f") if owl else FLIGHT
	for s in [-1.,1.]:
		var m:=Kit.new()
		var wrist:=Vector3(.657*s,.065,.016)
		m.ball(Vector3(.283*s,0,0),Vector3(.455,.085,.292),cover,Vector3(0,-s*.087,s*.136),16)
		for j in 8:
			var x:float=s*(.046+.086*j)
			var p:=Vector3(x,.048,.206)
			var q:=Vector3(x+s*.053,-.023,-.626+.079*cos(j*.62))
			m.lock(p,p.lerp(q,.55)+Vector3.UP*.043,q,Vector3.UP,.111,.038,tips.lightened(.057*(j%3)))
			m.lock(p,p.lerp(q,.42)+Vector3.UP*.083,p.lerp(q,.775),Vector3.UP,.099,.042,cover.lightened(.114*(j%2)))
		var arm:=m.mount(a,7)
		arm.position=Vector3((.284 if owl else .153)*s,.127,.043)
		var hand:=Kit.new()
		hand.ball(Vector3(0,.009,.014),Vector3(.189,.072,.228),cover,Vector3.ZERO,14)
		for j in 10:
			var u:=j*.111111
			var end:=Vector3(s*(.145+(.981 if owl else .797)*sin(u*1.61)),.013-.147*u,-.651+.804*pow(u,1.85))
			var start:=Vector3(-.129*s,0,.031+.126*u)
			var mid:=start.lerp(end,.52)+Vector3(.067*s,.054,.014)
			var shaft:=tips.lightened(.062*(j%3))
			feather(hand,start,mid,end,shaft,owl)
			feather(hand,start+Vector3.UP*.028,mid+Vector3.UP*.057,start.lerp(end,.614)+Vector3.UP*.039,cover.lightened(.083*(j%2)),false)
		var outer:=hand.mount(arm,7)
		outer.position=wrist
		parts.append([arm,outer])

static func feather(m,start:Vector3,mid:Vector3,end:Vector3,c:Color,barred:bool) -> void:
	var side:Vector3=(end-start).cross(Vector3.UP).normalized()
	var base:int=m.vertices.size()
	for i in 13:
		var t:=i/12.
		var center:=start.lerp(mid,t).lerp(mid.lerp(end,t),t)
		var w:=.107*sqrt(maxf(.0001,1.-pow(t,5.)))
		var tint:=c.lightened(.352 if barred and i in [5,7,10] else 0.)
		for j in 6:
			var u:=j*TAU/6.
			m.vertices.append(center+w*(side*cos(u)+Vector3.UP*.192*sin(u)))
			m.normals.append((.28*side*cos(u)+Vector3.UP*sin(u)).normalized())
			m.colors.append(tint.lightened(.083 if j==0 else 0.))
			if i>0:
				var k:=base+i*6+j
				var l:=base+i*6+(j+1)%6
				m.indices.append_array(PackedInt32Array([k-6,l,k,l,k-6,l-6]))

static func beat(parts:Array,owl:bool,time:float) -> void:
	var phase:=time*(9.52 if owl else 28.4)
	var sailing:=smoothstep(2.04,2.58,time)*(1.-smoothstep(3.21,3.82,time)) if owl else .52*pow(.5+.5*cos(time*4.67),4.)
	var rise:=lerpf(.178+sin(phase)*(.455 if owl else .749),.149,sailing)
	var bend:=lerpf(-.119+.38*sin(phase-.849),-.266,sailing)
	for i in 2:
		var side:=i*2.-1.
		parts[i][0].rotation=Vector3((.247 if owl else 0.)+.106*cos(phase)*(1.-sailing),.089*side,side*rise)
		parts[i][1].rotation=Vector3(.12*sin(phase-.9)*(1.-sailing),side*(.135+.165*cos(phase)*(1.-sailing)),side*bend)
