extends RefCounted
const Kit=preload("res://art/kit.gd")
const UP:=Vector3.UP
const GOLD:=Color("ffb532")
var mesh:=Kit.new()
var spring:=0.
var velocity:=0.
var previous:=0.
var vertical:=0.
var roll:=0.

# The roots are buried in the scalp. Narrow the tips late and offset the
# highlight from the crest so a lock has a lit edge and a darker underside.
func lock(a:Vector3,b:Vector3,c:Vector3,d:Vector3,out:Vector3,w:float,h:float,tint:Color,flex:=1.) -> void:
	var base:int=mesh.vertices.size()
	const N:=16
	var cross_axis:=(b-a).cross(out).normalized()
	for i in 15:
		var t:=i/14.
		var p:=a.bezier_interpolate(b,c,d,t)
		var v:=a.bezier_derivative(b,c,d,t).normalized()
		var front:=cross_axis.cross(v).normalized()
		cross_axis=v.cross(front)
		var r:=maxf(.015,pow(sin(PI*t),.83)*(1.32-.71*t))
		for j in N:
			var u:=TAU*j/N
			var normal:=(cross_axis*cos(u)/w+front*sin(u)/h).normalized()
			var crest:=sin(u)
			var color:=tint.darkened(.14*(1.-crest)+.08*(1.-t)).lightened(.06*t)
			if j in [3,6]: color=color.lightened(.19 if j==3 else .094)
			color.a=t*t*flex
			mesh.vertices.append(p+r*(cross_axis*w*cos(u)+front*h*crest))
			mesh.normals.append((normal+v*(t-.5)*1.12).normalized())
			mesh.colors.append(color)
			if i>0:
				var k:=base+i*N+j
				var l:=base+i*N+(j+1)%N
				mesh.indices.append_array(PackedInt32Array([k-N,l,k,l,k-N,l-N]))

func style(head:Node3D,face) -> void:
	face.ball(Vector3(0,.144,-.11),Vector3(.461,.371,.392),Color("d78223"),Vector3.ZERO,28)
	face.ball(Vector3(0,.013,-.123),Vector3(.442,.347,.332),Color("bc631e"),Vector3.ZERO,24)
	# Taper into the neck and step upwards around the ears.
	for i in 15:
		var angle:float=(i-7)*.206
		var n:=Vector3(sin(angle),0,-cos(angle))
		var side:=Vector3(cos(angle),0,sin(angle))
		var ear:=smoothstep(.67,1.54,absf(angle))
		var sweep:=.139*sin(i*.807)+.049
		var low:=.328-.217*ear+.066*cos(3.68*i)
		lock(n*.21+UP*.26,n*.481+UP*.15,n*.489+side*(sweep*.64)-UP*.21,n*(.342+.108*ear+.054*cos(i))+side*sweep-UP*low,n,.099,.054,Color("eb942f").lightened(.081*sin(i)),.87+.12*sin(i*3.8))
	# Tousled layers sweep away from the part in opposing arcs.
	for i in 13:
		var a:float=(i-6)*.26
		var n:=Vector3(sin(a),0,-cos(a))
		var side:=Vector3(cos(a),0,sin(a))
		var wind:=.143*sin(1.25*i)-.091
		var height:=-.148+.077*sin(i*2.256)+.081*absf(a)
		var tip:=n*(.489+.052*sin(4.43*i))+side*wind+UP*height
		lock(Vector3(.097,.435,-.1),n*.442+UP*.49,n*.61+side*.041+UP*.09,tip,n+UP*.4,.126,.064,Color("f6a32d").lightened(.081*cos(i*2.4)),.9)
	for i in 10:
		var a:float=(i-4.5)*.343
		var n:=Vector3(sin(a),0,-cos(a))
		var side:=Vector3(cos(a),0,sin(a))
		var drift:=-.174 if i<5 else .125
		lock(Vector3(.097,.427,-.019),n*.278+UP*(.611+.039*sin(i*1.2)),n*.495+UP*.337+side*drift,n*(.536+.078*sin(4.18*i))+side*(drift+.064)+UP*(.141+.093*cos(2.65*i)),n+UP*.63,.125,.064,GOLD.lightened(.072*sin(1.7*i)))
	for side in [-1.,1.]:
		lock(Vector3(.22*side,.329,.06),Vector3(.53*side,.383,.193),Vector3(.495*side,.093,.169),Vector3(.421*side,-.078,.173),Vector3(side,0,1),.106,.062,Color("f2a322"),.57)
		lock(Vector3(.24*side,.336,.05),Vector3(.43*side,.344,.07),Vector3(.508*side,.2,.09),Vector3(.584*side,.099,-.041),Vector3(side,.3,.25),.083,.05,GOLD)
	# A long side part, a short split on the other side and wind-blown wisps.
	var front:=Vector3(0,.57,1)
	lock(Vector3(.17,.4,.107),Vector3(.064,.618,.274),Vector3(-.406,.443,.335),Vector3(-.463,.066,.181),front,.143,.083,Color("f8ae24"))
	lock(Vector3(.154,.38,.124),Vector3(.195,.633,.31),Vector3(-.184,.366,.485),Vector3(-.409,.119,.295),front,.145,.083,Color("ffbd32"))
	lock(Vector3(.154,.39,.126),Vector3(.126,.569,.337),Vector3(-.088,.315,.492),Vector3(-.247,.19,.407),front,.123,.066,Color("ffb52f"),.72)
	lock(Vector3(.174,.394,.125),Vector3(.308,.499,.296),Vector3(.273,.288,.427),Vector3(.16,.212,.408),front,.102,.045,Color("ffca43"),.83)
	lock(Vector3(.124,.428,.172),Vector3(.216,.505,.411),Vector3(.048,.272,.473),Vector3(-.089,.168,.459),front,.126,.058,Color("ffb52e"))
	lock(Vector3(.159,.431,.162),Vector3(.343,.489,.212),Vector3(.424,.251,.304),Vector3(.377,.094,.299),front,.12,.067,Color("ffbf36"))
	lock(Vector3(.035,.431,.086),Vector3(.033,.602,.182),Vector3(-.257,.556,.212),Vector3(-.444,.326,.336),front,.075,.054,Color("ffd053"))
	lock(Vector3(.121,.418,-.079),Vector3(.074,.674,.012),Vector3(-.107,.739,-.045),Vector3(-.246,.601,-.071),UP,.081,.049,GOLD)
	lock(Vector3(.119,.433,-.068),Vector3(.154,.556,-.14),Vector3(.275,.645,-.159),Vector3(.379,.573,-.13),UP,.056,.036,Color("ffca41"))
	lock(Vector3(-.033,.432,-.16),Vector3(-.203,.551,-.331),Vector3(-.331,.542,-.38),Vector3(-.481,.388,-.421),UP,.061,.043,Color("ffcc46"))
	mesh.mount(head,21)

func move(dt:float,clock:float,stride:float,pace:float,jump:float,lean:float) -> void:
	if dt<=0.:
		spring=0.
		velocity=0.
		previous=0.
		vertical=0.
		roll=0.
	else:
		var speed:=clampf((jump-previous)/dt,-9.,9.)
		velocity-=.246*(speed-vertical)
		vertical=speed
		previous=jump
		velocity+=(-215.*spring-17.*velocity)*dt
		spring+=velocity*dt
		roll=lerpf(roll,lean,minf(1.,dt*8.))
	var step:=pace*(1.-smoothstep(0.,.38,jump))
	Kit.material(21).set_shader_parameter("rebound",velocity*.047-.006*vertical)
	var lift:=.011*sin(clock*3.1)+pace*.038-.008*vertical+spring+.032*step*sin(2.*stride-.93)
	Kit.material(21).set_shader_parameter("toss",Vector3(.092*roll+.027*step*sin(stride-.6),clampf(lift,-.137,.192),pace))
	Kit.material(21).set_shader_parameter("breeze",clock)
