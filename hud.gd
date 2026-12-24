extends Control
signal action(which: String)
const INK := Color("103942")
const DEEP := Color("092f36")
const MILK := Color("fff8db")
const GOLD := Color("ffcf38")
const MINT := Color("4ce0ba")
const JADE := Color("087675")
const ORANGE := Color("f77c21")
var face := FontFile.new()
var page := ""
var elapsed := 0.
var distance := 0.
var count := 0
var stars:=0
var tower:=false
var kites:=[]
var records:=[0,0]
var best:=0
var totals:=[]
var new_best:=false
var bumps:=0
var muted:=false
var music:=true
var audio_notice:=0.
var turn:=0
var fork:=false
var queued:=false
var prompt:=""
var speaker:=""
var line:=""
var speech:=0.
var note := ""
var good := false
var lost_tracks:=0
var note_age := 0.
var last_paw := 0.
var last_star:=0.
var hover:=0.
var speech_age:=0.
var spotlight:GradientTexture2D
var bursts := []
var buttons := {}
var wash: GradientTexture2D

func _ready() -> void:
	# A fresh checkout can launch directly, even before the first editor import.
	if FileAccess.file_exists("res://art/LilitaOne-Regular.ttf"):
		face.load_dynamic_font("res://art/LilitaOne-Regular.ttf")
	else:
		face = load("res://art/LilitaOne-Regular.ttf")
	spotlight=GradientTexture2D.new()
	spotlight.width=512
	spotlight.height=288
	spotlight.fill=GradientTexture2D.FILL_RADIAL
	spotlight.fill_from=Vector2(.5,.46)
	spotlight.fill_to=Vector2(1.191,.46)
	spotlight.gradient=Gradient.new()
	spotlight.gradient.offsets=PackedFloat32Array([0.,.501,.774,1.])
	spotlight.gradient.colors=PackedColorArray([Color("06273300"),Color("06273300"),Color("06273313"),Color("021d3059")])
	wash = GradientTexture2D.new()
	wash.gradient = Gradient.new()
	wash.gradient.colors = PackedColorArray([Color("042b38ac"),Color("042b3800")])
	wash.fill_to = Vector2(.68,0)
	for key in ["play","tower","resume","pause","title","mute","music"]:
		var b := Button.new()
		b.flat = true
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for style in ["hover","pressed","normal","hover_pressed","focus"]:
			b.add_theme_stylebox_override(style,StyleBoxEmpty.new())
		b.pressed.connect(emit_action.bind(key))
		b.accessibility_name = key.capitalize()
		add_child(b)
		buttons[key]=b

func emit_action(key: String) -> void:
	action.emit(key)

func place(key: String, x: float, y: float, w: float, h: float) -> void:
	var b: Button = buttons[key]
	b.position = Vector2(x-w*.5,y-h*.5)
	b.size = Vector2(w,h)
	b.show()

func show_page(value: String) -> void:
	page=value
	elapsed=0.
	if value in ["title","home","start"]:
		speech=0.
		prompt=""
		turn=0
	note=""
	bursts.clear()
	for b in buttons.values(): b.hide()
	match value:
		"title":
			place("play",200,475,274,93)
			place("tower",500,475,274,93)
			buttons.play.accessibility_name="Run home"
			buttons.tower.accessibility_name="Tower trail"
		"run": place("pause",1210,64,78,78)
		"pause":
			place("resume",640,386,318,86)
			place("title",640,497,250,61)
			place("mute",514,571,224,49)
			place("music",766,571,224,49)
	queue_redraw()

func update_run(paws: int, score_stars: int, meters: float) -> void:
	count=paws
	stars=score_stars
	distance=meters

func say(person:String, text:String, duration:=4.) -> void:
	speaker=person
	line=text
	speech=duration
	speech_age=0.

func feedback(message: String, success: bool, lost:=0) -> void:
	lost_tracks=lost
	note=message
	note_age=0.
	good=success

func spark(p:Vector2,is_star:bool) -> void:
	bursts.append([p,0.,is_star])
	if is_star: last_star=.24
	else: last_paw=.21

func _process(dt: float) -> void:
	if page!="pause": elapsed+=dt
	var key:="resume" if page=="pause" else "play"
	hover=move_toward(hover,1. if buttons[key].is_hovered() else 0.,dt*9.)
	speech_age+=dt
	last_star=maxf(0.,last_star-dt)
	audio_notice-=dt
	if page=="run": speech-=dt
	if page=="home" and elapsed>=(2.09 if tower else 1.32) and not buttons.play.visible:
		place("play",326,506,358,86)
		place("title",326,609,238,56)
	note_age+=dt
	last_paw=maxf(0.,last_paw-dt)
	for burst in bursts: burst[1]+=dt
	while not bursts.is_empty() and bursts.front()[1]>.48:
		bursts.pop_front()
	queue_redraw()

func pill(center: Vector2, size_: Vector2, color: Color, radius: float = 100.) -> void:
	var style:=StyleBoxFlat.new()
	style.bg_color=color
	style.set_corner_radius_all(int(minf(radius,size_.y*.5)))
	style.anti_aliasing = true
	draw_style_box(style,Rect2(center-size_*.5,size_))

func word(msg: String, at: Vector2, size_: int, tint: Color, edge := 0, outline := INK) -> void:
	var dim := face.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size_)
	var origin := at+Vector2(-dim.x*.5,face.get_ascent(size_)-dim.y*.5)
	if edge>0:
		draw_string_outline(face,origin,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,edge,outline)
	draw_string(face,origin,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size_,tint)

func poly(points: Array, color: Color) -> void:
	var pts := PackedVector2Array(points)
	draw_colored_polygon(pts,color)
	pts.append(pts[0])
	draw_polyline(pts,color,1.,true)

func star(pos: Vector2, radius: float, c: Color, n:=4, tilt:=0.) -> void:
	if radius<1.5: return
	var pts: Array = []
	for i in n*2:
		pts.append(pos+Vector2.UP.rotated(tilt+PI*i/n)*radius*((.33 if n==4 else .54) if i%2 else 1.))
	poly(pts,c)

func paw(pos: Vector2, r: float, c: Color) -> void:
	draw_circle(pos+Vector2(0,.24*r),.454*r,c,true,-1,true)
	for s in [-1.,1.]:
		draw_circle(pos+Vector2(.285*s,.403)*r,.294*r,c,true,-1,true)
	for i in 4:
		var a := (i-1.5)*.651
		draw_circle(pos+Vector2(sin(a),-cos(a))*.878*r,.205*r,c,true,-1,true)

func coin(p: Vector2,r: float) -> void:
	draw_circle(p,r+4.,INK,true,-1,true)
	draw_circle(p,r,ORANGE,true,-1,true)
	draw_circle(p-Vector2(0,2),r-2,Color("fff397"),true,-1,true)
	draw_circle(p-Vector2(0,2),r-6,GOLD,true,-1,true)
	paw(p,r*.639,Color("8e421c"))

func home_icon(p: Vector2) -> void:
	pill(p+Vector2(0,5),Vector2(42,35),INK,5)
	pill(p+Vector2(0,4),Vector2(34,31),MILK,3)
	pill(p+Vector2(0,12),Vector2(12,18),JADE,2)
	for s in [-1,1]:
		draw_line(p+Vector2(0,-20),p+Vector2(s*25,1),INK,16,true)
	for s in [-1,1]:
		draw_line(p+Vector2(0,-21),p+Vector2(s*25,0),Color("ff7348"),8,true)

func leaf(p: Vector2, rot: float, scale_: float) -> void:
	draw_set_transform(p,rot,Vector2.ONE*scale_)
	poly([Vector2(0,0),Vector2(7,-24),Vector2(31,-42),Vector2(61,-44),Vector2(52,-17),Vector2(30,-1)],DEEP)
	poly([Vector2(7,-6),Vector2(13,-21),Vector2(32,-36),Vector2(54,-38),Vector2(47,-20),Vector2(29,-7)],Color("97df46"))
	poly([Vector2(7,-6),Vector2(54,-38),Vector2(47,-20),Vector2(29,-7)],Color("34ac61"))
	draw_line(Vector2(4,-1),Vector2(37,-26),INK,4,true)
	draw_set_transform(Vector2.ZERO)

func logo_word(msg: String, p: Vector2, sz: int, color: Color, lip: Color, tilt: float) -> void:
	draw_set_transform(p,tilt)
	word(msg,Vector2(0,13),sz,DEEP,21,DEEP)
	word(msg,Vector2(0,4),sz,lip,17,INK)
	word(msg,Vector2(0,-4),sz,color)
	draw_set_transform(Vector2.ZERO)

# Draw back to front so neighbouring letters share a continuous ink edge.
func arch(msg:String, center:Vector2, sz:int, tint:Color, lip:Color, angle:float) -> void:
	var offset:=-face.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x*.5
	var centers:=[]
	var width:=-offset
	for ch in msg:
		var advance:=face.get_string_size(ch,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
		centers.append(offset+advance*.5)
		offset+=advance
	for layer in 3:
		for i in msg.length():
			var x:float=centers[i]
			var u:=x/width
			var p:=center+Vector2(x,16.*u*u-7.+3.*sin(i*4.91)).rotated(angle)
			draw_set_transform(p,angle+.108*u+.035*cos(i*4.1))
			match layer:
				0: word(msg[i],Vector2(0,13),sz,DEEP,21,DEEP)
				1: word(msg[i],Vector2(0,4),sz,lip,16,INK)
				2: word(msg[i],Vector2(0,-4),sz,tint)
	draw_set_transform(Vector2.ZERO)

func logo() -> void:
	leaf(Vector2(535,119),-.414,1.172)
	leaf(Vector2(559,119),.54,.95)
	arch("WALTER",Vector2(342,168),144,MILK,Color("e3ae61"),-.066)
	arch("WILD",Vector2(417,303),166,GOLD,Color("eb7227"),-.065)
	logo_word("the",Vector2(146,299),67,MILK,Color("e3ae61"),-.13)
	star(Vector2(100,91),19+3*sin(elapsed*3.),GOLD,4,-.13)
	star(Vector2(72,119),9,MILK)
	star(Vector2(663,230),21+4*cos(elapsed*3.1),MILK,4,.1)
	star(Vector2(687,199),11,GOLD)
	star(Vector2(211,375),14,GOLD)

func primary(key: String, label: String) -> void:
	var b: Button = buttons[key]
	var p:=b.position+b.size*.5
	if b.button_pressed: p.y+=6.
	else: p.y-=4.*hover
	var sz:=b.size+Vector2(9.,2.)*hover
	pill(p+Vector2(0,7),sz+Vector2(12,14),DEEP)
	pill(p+Vector2(0,4),sz+Vector2(1,6),Color("d86a1f"))
	pill(p-Vector2(0,3),sz,Color("fff290"))
	pill(p,sz-Vector2(4,8),Color("ffdf50") if b.is_hovered() else GOLD)
	draw_arc(p+Vector2(-sz.x*.5+sz.y*.5,0),sz.y*.5-7.,-2.62,-1.63,14,MILK,4,true)
	draw_line(p+Vector2(-sz.x*.5+49,-sz.y*.5+7),p+Vector2(-sz.x*.5+83,-sz.y*.5+7),MILK,4,true)
	draw_circle(p+Vector2(-sz.x*.5+92,-sz.y*.5+7),2,MILK,true,-1,true)
	var fs:=46 if label.length()>6 else 51
	var w:=face.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var tri:=p+Vector2(-w*.5-13,0)
	poly([tri+Vector2(-13,-18),tri+Vector2(15,0),tri+Vector2(-13,18)],INK)
	word(label,p+Vector2(25,-1),fs,INK)

func secondary() -> void:
	var b: Button=buttons.title
	var p:=b.position+b.size*.5
	pill(p,b.size+Vector2(7,7),DEEP)
	pill(p,b.size,MINT if b.is_hovered() else MILK)
	word("Main menu",p,30,INK)

func keycap(p: Vector2, label: String) -> void:
	var w:=41. if label!="Space" else 82.
	pill(p+Vector2(0,3),Vector2(w,40),Color("96c0b1"),9)
	pill(p,Vector2(w,39),MILK,9)
	if label=="Space":
		word(label,p,23,INK)
	else:
		var d:Vector2={"left":Vector2.LEFT,"right":Vector2.RIGHT,"up":Vector2.UP,"down":Vector2.DOWN}[label]
		var axis:=d.orthogonal()*9
		draw_line(p-11*d,p+10*d,INK,4,true)
		draw_polyline(PackedVector2Array([p-axis,p+d*10,p+axis]),INK,4,true)

func controls(p:Vector2) -> void:
	pill(p,Vector2(573,78),Color("0c3643f5"))
	keycap(p+Vector2(-246,-1),"left")
	keycap(p+Vector2(-197,-1),"right")
	word("Move / Turn",p+Vector2(-104,0),22,MILK)
	keycap(p+Vector2(-7,-1),"up")
	word("Jump",p+Vector2(57,0),26,MILK)
	keycap(p+Vector2(143,-1),"down")
	word("Duck",p+Vector2(210,0),26,MILK)

# Little speaker cameos follow the colours and markings of the 3D cast.
func portrait(p:Vector2, name_:String) -> void:
	var owl:=name_=="The Great Wolf Owl"
	var polly:=name_=="Polly"
	var cat:=name_=="The cat"
	var bear:=name_=="Major"
	var boy:=name_=="Walter"
	var cream:=Color("ffe5a7")
	var dark:=Color("241b35")
	var coat:=Color("926e54")
	if bear: coat=Color("57392f")
	if cat: coat=dark
	if boy: coat=Color("ffb780")
	if owl: coat=Color("6e4028")
	draw_circle(p,42,DEEP,true,-1,true)
	draw_circle(p,37,MINT if not boy else GOLD,true,-1,true)
	if bear:
		draw_set_transform(p)
		for s in [-1.,1.]:
			draw_circle(Vector2(s*16,-17),7.8,dark,true,-1,true)
			draw_circle(Vector2(s*16,-17),4.1,Color("815745"),true,-1,true)
		draw_circle(Vector2(0,-3),21,Color("3b3031"),true,-1,true)
		poly([Vector2(-19,-7),Vector2(19,-7),Vector2(13,17),Vector2(5,23),Vector2(-5,23),Vector2(-13,17)],Color("3b3031"))
		for s in [-1.,1.]:
			draw_circle(Vector2(9*s,-4),3.6,Color("170f12"),true,-1,true)
			draw_circle(Vector2(9*s-.81,-5),1.24,MILK,true,-1,true)
		poly([Vector2(-5,-3),Vector2(5,-3),Vector2(11,14),Vector2(6,21),Vector2(-6,21),Vector2(-11,14)],Color("bb8652"))
		draw_circle(Vector2(0,11),6.4,dark,true,-1,true)
		draw_set_transform(Vector2.ZERO)
		return
	if name_=="Coyote":
		draw_set_transform(p)
		for s in [-1.,1.]:
			poly([Vector2(s*5,-12),Vector2(s*18,-29),Vector2(s*22,-4),Vector2(s*24,5),Vector2(0,25),Vector2(0,-15)],coat)
			poly([Vector2(s*9,-14),Vector2(s*17,-23),Vector2(s*18,-9)],Color("513b38"))
			poly([Vector2(s*21,0),Vector2(s*26,6),Vector2(s*4,23),Vector2(0,16),Vector2(s*12,1)],cream)
			draw_circle(Vector2(s*9,-3),4.7,dark,true,-1,true)
			draw_circle(Vector2(s*9,-3),2.5,GOLD,true,-1,true)
		poly([Vector2(-5,0),Vector2(5,0),Vector2(10,17),Vector2(0,23),Vector2(-10,17)],Color("d4a477"))
		draw_circle(Vector2(0,16),6,dark,true,-1,true)
		draw_set_transform(Vector2.ZERO)
		return
	if polly:
		draw_set_transform(p)
		draw_circle(Vector2(-6,2),25,Color("5c7793"),true,-1,true)
		draw_circle(Vector2(1,0),23,dark,true,-1,true)
		poly([Vector2(-19,-5),Vector2(-8,-12),Vector2(8,-13),Vector2(21,-8),Vector2(23,1),Vector2(14,10),Vector2(6,22),Vector2(-5,26),Vector2(-8,11)],MILK)
		poly([Vector2(17,-6),Vector2(35,-7),Vector2(17,1)],dark)
		draw_circle(Vector2(7,-5),4.4,dark,true,-1,true)
		draw_circle(Vector2(8,-6),1.35,Color.WHITE,true,-1,true)
		draw_set_transform(Vector2.ZERO)
		return
	for side in [-1.,1.]:
		var ear:=p+Vector2(side*17,-16)
		if bear or boy:
			draw_circle(ear+Vector2(0,14 if boy else 0),9,coat,true,-1,true)
			if bear: draw_circle(ear,5,cream,true,-1,true)
		else:
			poly([ear+Vector2(-side*13,0),ear+Vector2(side*8,-14),ear+Vector2(side*7,12)],coat)
			poly([ear+Vector2(-side*6,1),ear+Vector2(side*5,-8),ear+Vector2(side*5,10)],Color("f58b6c"))
	draw_circle(p,25,coat,true,-1,true)
	for side in [-1.,1.]:
		var eye:=p+Vector2(side*10,-3)
		if owl: draw_circle(eye,12,MILK,true,-1,true)
		if owl or cat: draw_circle(eye,7,GOLD if owl else Color("c1d471"),true,-1,true)
		draw_circle(eye,4.5,dark,true,-1,true)
		draw_circle(eye+Vector2(-1.2,-1.4),1.6,Color.WHITE,true,-1,true)
	if owl:
		poly([p+Vector2(-7,5),p+Vector2(7,5),p+Vector2(0,14)],GOLD)
	elif boy:
		for i in 4: draw_circle(p+Vector2(i*10-15,-17+2*sin(i*3.)),10,ORANGE.lightened(.14),true,-1,true)
		draw_arc(p,11,.6,2.54,12,INK,2,true)
	else:
		if not cat: draw_circle(p+Vector2(0,10),11,cream,true,-1,true)
		draw_circle(p+Vector2(0,7),5,Color("ff94ac") if cat else dark,true,-1,true)

func kite(p:Vector2,i:int,full:bool) -> void:
	var color:Color=[Color("ff6953"),GOLD,MINT][i] if full else Color("41646a")
	var a:=p-Vector2(0,20)
	var b:=p+Vector2(16,-4)
	var c:=p+Vector2(0,20)
	var d:=p-Vector2(16,4)
	draw_polyline(PackedVector2Array([a,b,c,d,a]),MILK if full else Color("7aa49c"),4,true)
	poly([a,b,c,d],color)
	poly([d,a,p-Vector2(0,4)],MILK if full else Color("53787a"))
	poly([p-Vector2(0,4),b,c],color.darkened(.2))

func route_button(i:int) -> void:
	var b:Button=buttons[["play","tower"][i]]
	var p:=b.position+b.size*.5+Vector2(0,4 if b.button_pressed else -4 if b.is_hovered() else 0)
	var size_:Vector2=b.size
	var tint:=GOLD if i==0 else MINT
	pill(p+Vector2(0,5),size_+Vector2(12,16),DEEP,31)
	pill(p+Vector2(0,7),size_,Color("d86a1f") if i==0 else JADE,27)
	pill(p-Vector2(0,3),size_,MILK,27)
	pill(p,size_-Vector2(4,7),tint.lightened(.24 if b.is_hovered() else 0.),25)
	var q:=p-Vector2(105,0)
	draw_circle(q,19,INK,true,-1,true)
	word(str(i+1),q,24,MILK)
	word("Run Home" if i==0 else "Tower Trail",p+Vector2(20,-11),38,INK)
	word("Best   %s"%records[i] if records[i] else ("Find Mom & Dad" if i==0 else "Catch 3 kites"),p+Vector2(18,23),22,INK)

func top_bar() -> void:
	pill(Vector2(176,64),Vector2(279,58),Color("092f36f4"))
	draw_circle(Vector2(70,63),33,INK,true,-1,true)
	draw_circle(Vector2(70,63),28+4.*sin(last_paw*PI/.21),MINT,true,-1,true)
	paw(Vector2(70,63),20,INK)
	word(str(count),Vector2(138,63),34,MILK)
	star(Vector2(210,65),24,ORANGE,5)
	star(Vector2(210,62),23+6.*sin(last_star*PI/.24),GOLD,5)
	word(str(stars),Vector2(267,63),34,MILK)
	var p:=Vector2(640,58)
	pill(p,Vector2(442,32),DEEP)
	pill(p,Vector2(433,23),MILK)
	pill(p,Vector2(426,16),Color("a8cfbf"))
	var fill:=410.*distance
	pill(Vector2(435+fill*.5,58),Vector2(16+fill,16),GOLD)
	for i in [1,2]:
		draw_circle(Vector2(435+410./3*i,58),4,INK,true,-1,true)
	var tip:=Vector2(435+fill,58)
	coin(tip,19)
	if tower:
		var q:=Vector2(853,57)
		draw_circle(q,30,INK,true,-1,true)
		for side in [-1.,1.]: draw_line(q+Vector2(side*9,17),q+Vector2(-side*8,1),MILK,3,true)
		pill(q,Vector2(24,14),MILK,3)
		poly([q+Vector2(-16,-6),q+Vector2(0,-18),q+Vector2(16,-6)],ORANGE)
		pill(Vector2(1033,61),Vector2(158,60),INK)
		for i in 3: kite(Vector2(984+i*49,62),i,i in kites)
	else: home_icon(Vector2(853,57))
	var pause_p:=Vector2(1210,64)
	draw_circle(pause_p,34,DEEP,true,-1,true)
	draw_circle(pause_p,29,MINT if buttons.pause.is_hovered() else MILK,true,-1,true)
	for s in [-1,1]: pill(pause_p+Vector2(s*7,0),Vector2(9,26),INK,4)

func run_page() -> void:
	top_bar()
	if turn!=0:
		var dir:="left" if turn<0 else "right"
		pill(Vector2(640,144),Vector2(354,70),INK)
		keycap(Vector2(510,143),dir)
		var text:="Turn "+dir+"!"
		if queued: text="On track!"
		elif fork: text="Fork! Go "+dir
		word(text,Vector2(672,144),34,MINT if queued else GOLD)
	elif prompt!="":
		var hint:=prompt.trim_prefix("↓  ").trim_prefix("↑  ").trim_prefix("←  ").trim_prefix("→  ")
		var cx:=346 if speaker=="The Great Wolf Owl" and (speech>0 or prompt=="Stay low!" or (prompt=="↓  Duck!" and speech> -1.)) else 640
		pill(Vector2(cx,145),Vector2(312,73),INK)
		if hint!=prompt or hint=="Stay low!":
			keycap(Vector2(cx-111,144),"left" if prompt.begins_with("←") else "right" if prompt.begins_with("→") else "down" if prompt.begins_with("↓") or hint=="Stay low!" else "up")
		word(hint,Vector2(cx+25 if hint!=prompt or hint=="Stay low!" else cx,144),38,GOLD)
	if speech>0:
		var w:=maxf(419.,face.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,31).x+147.)
		var x:=314 if tower and speaker=="Polly" and distance>.9 else 640
		var y:=642.+116.*(1.-smoothstep(0.,.185,minf(speech_age,speech)))
		pill(Vector2(x,y+4),Vector2(w+3,100),DEEP,48)
		pill(Vector2(x,y),Vector2(w,96),INK,48)
		portrait(Vector2(x-w*.5+48,y),speaker)
		word(speaker,Vector2(x+38,y-21),24,GOLD)
		word(line,Vector2(x+38,y+17),31,MILK)
	elif distance<.013:
		controls(Vector2(640,647))
	if note_age<(1.28 if note=="Kite caught!" else .62 if good else 1.12) and note!="" and speech<=0:
		var p:=Vector2(640,639.-16*note_age)
		var w:=face.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,32).x+84
		if lost_tracks>0:
			pill(p,Vector2(w+92,62),INK)
			word(note,p-Vector2(48,0),32,GOLD)
			paw(p+Vector2(w*.5-53,0),15,MINT)
			word("−%d"%lost_tracks,p+Vector2(w*.5-2,0),31,MILK)
		else:
			pill(p,Vector2(w,59),INK)
			word(note,p,32,MINT if good else GOLD)
	for burst in bursts:
		var t: float=burst[1]/.48
		for s in [-1.,1.]:
			for j in 3:
				var a:float=t+.13*j
				var delta:=Vector2(s*(43.+45.*a-7.*j),-92.*a+73.*a*a+19*j)
				var radius:=11. if burst[2] else 7.5
				star(burst[0]+delta,radius*maxf(0.,sin(PI*a)),(GOLD if burst[2] else MINT) if j%2 else MILK,4,s*t)

func confetti() -> void:
	var palette:=[GOLD,MINT,Color("ff7654"),MILK,Color("ff829e")]
	for j in 79:
		var x:=fmod(j*417.8,1280.)+28.*sin(elapsed*2.+j)
		var y:=fmod(871.+j*151.4+elapsed*(108.+j%5*19),860.)-90.
		var edge:=maxf(maxf(0.,absf(y-364.)-254.),maxf(0.,absf(x-701.)-546.))
		if edge<1.: continue
		draw_set_transform(Vector2(x,y),j+elapsed*2.5,Vector2.ONE*smoothstep(0.,36.,edge))
		draw_rect(Rect2(-4,-8,8,16),palette[j%5])
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	draw_texture_rect(spotlight,Rect2(0,0,1280,720),false)
	match page:
		"title":
			draw_texture_rect(wash,Rect2(0,0,1280,720),false)
			logo()
			route_button(0)
			route_button(1)
			controls(Vector2(348,620))
		"run": run_page()
		"pause":
			draw_rect(Rect2(0,0,1280,720),Color("052c3caa"))
			pill(Vector2(640,350),Vector2(650,567),DEEP,58)
			pill(Vector2(640,344),Vector2(632,550),INK,52)
			leaf(Vector2(742,141),-.47,.95)
			leaf(Vector2(757,133),.52,.73)
			star(Vector2(491,135),16,GOLD)
			word("Paused",Vector2(640,155),74,MILK)
			controls(Vector2(640,248))
			for k in ["mute","music"]:
				var b:Button=buttons[k]
				var p:=b.position+b.size*.5
				pill(p,b.size,MILK if b.is_hovered() else MINT)
				var setting:="M    Sound  "+("off" if muted else "on") if k=="mute" else "N    Music  "+("on" if music else "off")
				word(setting,p,24,INK)
			primary("resume","Resume")
			secondary()
		"home":
			if not buttons.play.visible: return
			draw_texture_rect(wash,Rect2(0,0,1280,720),false)
			confetti()
			logo_word("Lookout!" if tower else "Home!",Vector2(320,115),92 if tower else 111,GOLD,ORANGE,-.04)
			pill(Vector2(326,316),Vector2(489,229),INK,37)
			paw(Vector2(136,247),18,MINT)
			star(Vector2(136,295),21,GOLD,5)
			word("Tracks",Vector2(235,247),31,MILK)
			word("Stars",Vector2(225,295),31,MILK)
			word("%d / %d"%[count,totals[0]],Vector2(448,247),32,MINT)
			word("%d / %d"%[stars,totals[1]],Vector2(448,295),32,GOLD)
			draw_line(Vector2(114,327),Vector2(536,327),Color("477279"),2.)
			var result:="No stumbles!" if bumps==0 else ("1 stumble" if bumps==1 else "%d stumbles"%bumps)
			word("%d points   •   %s"%[count+5*stars,result],Vector2(326,355),28,MILK)
			word("New best!" if new_best else "Best   %d"%best,Vector2(326,395),30,GOLD)
			if tower:
				pill(Vector2(326,192),Vector2(176,52),INK)
				for i in 3: kite(Vector2(274+i*52,190),i,i in kites)
			primary("play","Play again")
			secondary()
	if audio_notice>0 and page!="pause":
		pill(Vector2(1090,143),Vector2(298,53),DEEP)
		word("Sound %s    Music %s"%["off" if muted else "on","on" if music else "off"],Vector2(1090,143),24,MILK)
