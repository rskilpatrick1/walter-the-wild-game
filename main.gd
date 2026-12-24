extends Node3D
const Forest=preload("res://art/forest.gd")
const Route=preload("res://route.gd")
const Props=preload("res://art/props.gd")
const Friends=preload("res://art/friends.gd")
const TrailFX=preload("res://art/trail_fx.gd")
const Audio=preload("res://audio.gd")
enum {TITLE, START, RUN, PAUSE, HOME}
var state:=TITLE
var route:=Route.new()
var forest:=Forest.new()
var props:=Props.new()
var rig:=Node3D.new()
var friends:=Friends.new()
var effects:=TrailFX.new()
var sound:=Audio.new()
var slippers:=[]
var shadow:=MeshInstance3D.new()
var clock:=0.
var transition:=0.
var index:=0
var s:=0.
var spring_at:=-1.
var dodge_until:=-1.
var recovery_lane:=0
var leg:Dictionary
var queued:=false
var tracks:=0
var stars:=0
var bumps:=0
var tower:=false
var kites:=[]
var records:=[0,0]
var next_cheer:=0.
var cheers:=0
var best:=0
var new_best:=false
var drag_start:=Vector2.ZERO
var dragging:=false
var home_start:=0.
var next_bird:=8.
var save_path:="user://walter-best.cfg"
var played:=false
var closing:=false
var visits:=[]
@onready var player=$Walter
@onready var camera:Camera3D=$Camera3D
@onready var hud=$Canvas/HUD

func _ready() -> void:
	get_tree().auto_accept_quit=false
	add_child(rig)
	player.reparent(rig)
	camera.reparent(rig)
	rig.add_child(friends)
	rig.add_child(effects)
	add_child(sound)
	make_shadow()
	props.prepare()
	forest.prepare()
	hud.action.connect(on_action)
	var cfg:=ConfigFile.new()
	if cfg.load(save_path)==OK:
		records=[int(cfg.get_value("run","score",0)),int(cfg.get_value("tower","score",0))]
	build_route(randi())
	reset()

func build_route(run_seed:int) -> void:
	for child in $Forest.get_children():
		$Forest.remove_child(child)
		child.queue_free()
	forest.groves.clear()
	route.tower=tower
	route.plan(run_seed)
	forest.plant_ground($Forest,route.legs)
	for section in route.legs:
		var root:=Node3D.new()
		root.transform=section.frame
		$Forest.add_child(root)
		forest.grow(root,section)
		props.layout(root,section)

func make_shadow() -> void:
	var tex := GradientTexture2D.new()
	tex.width=64
	tex.height=64
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(.5,.5)
	tex.fill_to = Vector2(1,.5)
	tex.gradient = Gradient.new()
	tex.gradient.colors = PackedColorArray([Color("5b261dba"),Color("5b261d00")])
	var mat := StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture=tex
	var plane := PlaneMesh.new()
	plane.size=Vector2(1.36,.83)
	plane.material=mat
	shadow.mesh=plane
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rig.add_child(shadow)
	for i in 2:
		slippers.append(Forest.Kit.contact(rig,Vector3.ZERO,.451,.593))


func reset() -> void:
	state=TITLE
	best=records[int(tower)]
	next_cheer=0.
	cheers=0
	kites.clear()
	hud.kites=kites
	hud.tower=tower
	hud.records=records
	index=0
	leg=route.legs.front()
	s=0.
	dodge_until=-1.
	spring_at=-1.
	clock=0.
	transition=0.
	next_bird=9.
	queued=false
	dragging=false
	tracks=0
	stars=0
	bumps=0
	new_best=false
	visits.clear()
	player.reset()
	effects.reset()
	friends.reset()
	sound.stop_all()
	rig.transform=Transform3D.IDENTITY
	effects.position.z=0
	shadow.position=Vector3(0,.025,0)
	shadow.scale=Vector3.ONE
	player.model.rotation.y=-.33
	forest.follow(0,0.)
	hud.show_page("title")
	hud.best=best
	frame_camera(0.)

func on_action(which:String) -> void:
	match which:
		"play","tower":
			var selected:=which=="tower" or (state==HOME and tower)
			if played or tower!=selected:
				tower=selected
				build_route(randi())
			played=true
			reset()
			state=START
			sound.play("theme")
			hud.show_page("start")
		"pause":
			if state==RUN:
				state=PAUSE
				dragging=false
				sound.pause_all(true)
				hud.show_page("pause")
		"resume":
			state=RUN
			sound.pause_all(false)
			hud.show_page("run")
		"title":
			tower=false
			build_route(randi())
			played=false
			reset()
		"mute","music":
			if which=="mute": sound.muted=not sound.muted
			else: sound.music=not sound.music
			sound.volume()
			hud.muted=sound.muted
			hud.music=sound.music
			hud.audio_notice=1.3
		"left","right","jump","duck":
			if state!=RUN: return
			if which=="jump":
				if not owl_hold() and player.position.y<.41:
					var target:=approach(["stream","log"])
					if target>0 and target-s>player.speed*.402 and player.position.y==0:
						spring_at=target
						hud.prompt=""
					else:
						spring_at=-1.
						player.jump()
						sound.play("jump")
			elif which=="duck":
				spring_at=-1.
				player.duck()
				var at:=approach(["branch"])
				if at>=0: player.duck_timer=maxf(player.duck_timer,(at-s)/player.speed+.231)
				if friends.who=="owl" and friends.warned: friends.ducked=true
				sound.play("click")
			else: steer(-1 if which=="left" else 1)

# Let children act on the first visible prompt. Launch early presses
# inside the same arc used by a perfectly timed manual jump.
func approach(types:Array) -> float:
	for ob in leg.hazards:
		if ob.done: continue
		if ob.kind in types and ob.at>=s and ob.at-s<=player.speed*.93: return ob.at
		break
	return -1.

func turn_zone() -> bool:
	return leg.turn!=0 and leg.size-s<=Route.TURN_ZONE

func steer(direction:int) -> void:
	if s<dodge_until: return
	if turn_zone():
		if queued: return
		if direction==leg.turn:
			queued=true
			hud.note=""
			sound.play("star")
		else:
			hud.note=""
			sound.play("bump")
	else:
		player.step(direction)
		sound.play("click")

func _notification(what:int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and not closing:
		closing=true
		set_physics_process(false)
		set_process_unhandled_input(false)
		sound.stop_all()
		# Let the mixer release its active streams before the window closes.
		await get_tree().create_timer(.121).timeout
		get_tree().quit()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state==RUN and is_physics_processing(): on_action("pause")

func _unhandled_input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_2,KEY_KP_2:
				if state==TITLE: on_action("tower")
			KEY_1,KEY_KP_1:
				if state==TITLE: on_action("play")
			KEY_ENTER,KEY_SPACE,KEY_KP_ENTER:
				if state in [TITLE,HOME]: on_action("play")
				elif state==PAUSE: on_action("resume")
				else: on_action("jump")
			KEY_ESCAPE,KEY_P:
				if state==PAUSE: on_action("resume")
				elif state==HOME: on_action("title")
				else: on_action("pause")
			KEY_M: on_action("mute")
			KEY_N: on_action("music")
			KEY_LEFT,KEY_A: on_action("left")
			KEY_RIGHT,KEY_D: on_action("right")
			KEY_W,KEY_UP: on_action("jump")
			KEY_S,KEY_DOWN: on_action("duck")
	if state!=RUN: return
	# Godot emulates a left mouse press and release for a single touch.
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			drag_start=event.position
			dragging=true
		elif dragging:
			dragging=false
			var swipe:Vector2=event.position-drag_start
			if absf(swipe.x)>maxf(32.,absf(swipe.y)): steer(1 if swipe.x>0 else -1)
			elif swipe.y>32.: on_action("duck")
			else: on_action("jump")

func bump(reason:String, force:=false) -> void:
	if player.safe>0 and not force: return
	bumps+=1
	var lost:=mini(tracks,3)
	tracks-=lost
	player.stumble()
	sound.play("splash" if reason=="stream" else "bump")
	var msg:String={"branch":"Duck under branches","log":"Jump over logs","stream":"Jump over water",
		"turn":"Turn at the sign","owl":"Duck for the owl"}.get(reason,"Change lanes")
	if reason in ["rock","stump"]:
		hud.feedback("Rock!" if reason=="rock" else "Barrel!" if leg.bridge else "Stump!",false,lost)
	else:
		hud.feedback(msg+("  −%d"%lost if lost else ""),false)

func cheer(word:String) -> void:
	if (clock<next_cheer and word!="wow") or player.bump_timer>0.: return
	next_cheer=clock+10.
	sound.play(word)
	cheers+=1

func check_trail() -> void:
	hud.prompt=""
	for ob in leg.hazards:
		if ob.done:
			if ob.kind=="branch" and s>ob.at+7.: ob.node.hide()
			continue
		var d:float=ob.at-s
		var solid:bool=ob.kind in ["rock","stump"]
		var span:=1.06 if solid else .88 if ob.kind=="stream" else .44
		if d>span:
			if d<player.speed*(1.08 if solid else .92) and player.bump_timer<=0. and hud.prompt=="":
				match ob.kind:
					"branch": hud.prompt="↓  Duck!" if player.duck_timer<d/player.speed+.039 else ""
					"stream","log": hud.prompt="↑  Jump!" if player.position.y<.04 and spring_at<0 else ""
					_:
						if player.lane in ob.lanes:
							if hud.good: hud.note=""
							hud.prompt=("←  Dodge!" if ob.path<player.lane else "→  Dodge!") if solid else "Change lanes!"
			continue
		if d < -span:
			ob.done=true
			if solid: hud.feedback("Great dodge!",true)
			if ob.kind in ["log","branch","stream"] and not (leg.bridge and ob.kind=="log"):
				hud.feedback("Nice!",true)
				if not tower and ob.kind in ["log","stream"] and not friends.who in ["coyote","cat"] and clock>2. and clock>next_cheer+4. and index<route.legs.size()-2:
					cheer("woo" if cheers%2==0 else "yeah")
			continue
		var hit:=false
		match ob.kind:
			"log": hit=player.position.y<.45
			"stream": hit=player.position.y<.3
			"branch": hit=player.duck_timer<=0 or player.position.y>.15
			_:
				for lane in ob.lanes:
					if absf(lane*2.-player.position.x)<(1.16 if solid else 1.03) and (solid or player.position.y<.75): hit=true
		if hit:
			ob.done=true
			if solid:
				# A collision arrests forward progress. Step around the object
				# before resuming, even under repeat-hit score protection.
				dodge_until=ob.at+1.08
				recovery_lane=ob.path
				player.lane=recovery_lane
				player.vertical_speed=minf(0.,player.vertical_speed)
				player.buffered_jump=0
				spring_at=-1.
				hud.speech=0.
			bump(ob.kind)
	for it in leg.loot:
		if it.taken: continue
		var d:float=it.at-s
		if it.gift and s>=13.: it.node.show()
		if (d>39 and not it.has("kite")) or not it.node.visible: continue
		if d< -1.:
			it.node.hide()
			continue
		if it.height>0:
			it.node.rotation.y=.57*sin(clock*3.+it.at)
			it.node.position.y=it.height+.095*sin(clock*4.+it.at)
		if it.has("kite"):
			var catch:=1.-smoothstep(.35,6.8,d)
			var side:float=1. if it.lane<=0 else -1.
			it.node.position.x=it.lane*2.+side*.83*catch
			it.node.position.y+=.29+.22*sin(PI*catch)
			it.node.rotation.z=-.042*side-.306*side*catch+.095*sin(clock*4.7)
		if absf(d)>.84 or absf(it.lane*2.-player.position.x)>.95: continue
		if it.height>0 and absf(player.position.y+.9-it.height)>=1.: continue
		it.taken=true
		it.node.hide()
		if it.has("kite"):
			kites.append(it.kite)
			hud.feedback("Kite caught!",true)
			cheer("yeah" if cheers%2==0 else "woo")
		if it.height>0: stars+=1
		else: tracks+=1
		sound.play("star" if it.height>0 else "paw")
		hud.spark(camera.unproject_position(it.node.global_position),it.height>0)

func owl_hold() -> bool:
	return friends.who=="owl" and friends.ducked and not friends.passed

func start_visit(key:String) -> void:
	visits.append(key)
	friends.begin(key)
	friends.flank=1. if key=="cat" else -1.
	if key in ["cat","coyote"]:
		for it in leg.loot:
			if it.at>8. and it.lane!=0:
				friends.flank=-float(it.lane)
				break
	match key:
		"polly","return":
			if tower: hud.say("Polly","Catch a kite on each bridge!" if key=="polly" else "Look! The water tower!")
			else: hud.say("Polly","Follow the glowing bear tracks!" if key=="polly" else "I can see your house!")
			sound.play("bird")
		"owl":
			hud.say("The Great Wolf Owl","Who’s running through my woods?",2.3)
			sound.play("owl")
		"major": hud.say("Major","Some stars for your journey!")
		"coyote":
			hud.say("Coyote","Yip, yip! Race you to the bend!",3.)
			sound.play("yip")
			sound.play("chase")
		"cat":
			hud.say("The cat","Mrrow! Follow me!")
			sound.play("cat")

func visit(dt:float,travel:float) -> void:
	if leg.friend!="" and not visits.has(leg.friend) and s>=3.:
		start_visit(leg.friend)
	friends.animate(dt,s,player.position.x,travel,leg.hazards)
	match friends.who:
		"owl":
			if friends.t>=1.35 and not friends.passed:
				friends.warned=true
				if player.duck_timer>0.: friends.ducked=true
				hud.prompt="Stay low!" if friends.ducked else "↓  Duck!"
				if friends.t>=3.18:
					friends.passed=true
					hud.prompt=""
					if friends.ducked: hud.feedback("Phew!",true)
					else: bump("owl")
		"major":
			if friends.gift and not friends.called:
				sound.play("bear")
				friends.called=true
		"coyote":
			if friends.t>3.2 and not friends.called:
				hud.say("Walter","Run, Walter, run!",2.7)
				friends.called=true
			if friends.t>7.2 and not friends.passed:
				hud.say("Coyote","Awoooo! You got away!",2.5)
				sound.play("howl")
				next_bird=maxf(next_bird,5.2)
				friends.passed=true
		"cat","polly":
			if friends.t>3.6 and not friends.called:
				sound.play("mew" if friends.who=="cat" else "bird")
				friends.called=true

func finish() -> void:
	state=HOME
	home_start=player.position.x
	transition=0.
	player.model.show()
	friends.reset()
	if not tower: friends.family(0.,clock)
	sound.stop_all()
	if not tower: sound.play("hooray")
	sound.play("home")
	var score:=tracks+stars*5
	new_best=score>best
	if new_best:
		best=score
		var cfg:=ConfigFile.new()
		cfg.load(save_path)
		records[int(tower)]=best
		cfg.set_value("tower" if tower else "run","score",best)
		if cfg.save(save_path)!=OK: push_warning("Could not save this run to disk.")
	hud.best=best
	hud.new_best=new_best
	hud.totals=route.totals
	hud.bumps=bumps
	hud.show_page("home")

func run(dt:float) -> void:
	if spring_at>=0 and spring_at-s<=player.speed*.402:
		player.jump()
		sound.play("jump")
		spring_at=-1.
	var prior_s:=s
	var airborne:bool=player.position.y>0.
	var step:float=player.advance(dt,(leg.start+s)/route.length,friends.chase,owl_hold())
	if airborne and player.position.y<=0.: sound.play("land")
	if s>=dodge_until or absf(player.position.x-2.*recovery_lane)<.18:
		s+=step
	check_trail()
	visit(dt,s-prior_s)
	if tower and leg.turn==0 and s>25. and prior_s<=25.: cheer("wow")
	next_bird-=dt
	if next_bird<=0. and friends.who=="" and not sound.players.howl.playing:
		sound.play("bird")
		next_bird=randf_range(6.,10.)
	if turn_zone(): player.lane=0
	if s>=leg.size:
		if leg.turn==0:
			s=leg.size
			finish()
			return
		if not queued: bump("turn",true)
		s-=leg.size
		index+=1
		dodge_until=-1.
		leg=route.legs[index]
		queued=false
	hud.turn=leg.turn if turn_zone() else 0
	hud.queued=queued
	hud.fork=leg.fork
func frame_camera(t: float) -> void:
	# Hold the camera level during a jump so the takeoff point stays clear.
	camera.fov = lerpf(35.,59.,t)
	camera.position = Vector3(lerpf(-1.42,player.position.x*.32,t),lerpf(1.25,3.94,t),player.position.z+lerpf(4.18,6.05,t))
	camera.rotation = Vector3(lerpf(-.046,-.276,t),lerpf(-.088,0.,t),0)
	if tower and leg.turn==0:
		camera.rotation.x+=.145*smoothstep(13.,57.,s)
	if state==HOME:
		var f := smoothstep(.59,2.06,transition) if tower else smoothstep(0.,1.34,transition)
		camera.position = Vector3(lerpf(home_start*.32,-1.98,f),lerpf(3.94,1.69,f),player.position.z+lerpf(6.05,5.49,f))
		camera.rotation = Vector3(lerpf(-.276,.009,f),-.069*f,0)
		camera.fov = lerpf(59.,44.,f)
		if tower:
			camera.position=Vector3(lerpf(home_start*.32,-.57,f),lerpf(3.94,1.28,f),lerpf(6.05,4.56,f))
			camera.rotation=Vector3(lerpf(-.131,.056,f),-.022*f,0.)
			camera.fov=lerpf(59.,43.,f)


func _physics_process(dt:float) -> void:
	if state==PAUSE: return
	clock+=dt
	if tower: forest.lookout.lake.set_shader_parameter("seconds",clock)
	props.brook.water.set_shader_parameter("seconds",clock)
	forest.Kit.material(4).set_shader_parameter("breeze",clock)
	transition+=dt
	var t:=1.
	match state:
		TITLE:
			t=0.
			player.model.pose(dt,0.,0.,0.,0.,true)
		START:
			t=smoothstep(0.,.86,transition)
			player.model.rotation.y=lerpf(-.33,-PI,t)
			player.model.pose(dt,t,0.,0.,0.,false)
			if transition>=.86:
				state=RUN
				hud.show_page("run")
		RUN:
			run(dt)
			if not tower and leg.turn==0 and state==RUN:
				friends.family(0.,clock,maxf(0.,leg.size-s))
		HOME:
			var f:=smoothstep(.52,1.91,transition) if tower else smoothstep(0.,1.12,transition)
			player.position.x=lerpf(home_start,0.,f)
			player.position.y=move_toward(player.position.y,0.,dt*5.)
			player.model.rotation.y=lerpf(PI,-.12,f)
			player.model.pose(dt,1.-smoothstep(0.,.43,transition) if tower else 1.-f,0.,0.,0.,f>.65)
			if not tower: friends.family(f,clock)
			else:
				forest.fly(kites,clock,transition)
				if transition>=1.63 and transition-dt<1.63: sound.play("hooray")
	var dist:float=leg.start+s
	rig.transform=route.frame(index,s)
	forest.follow(index,s)
	effects.position.z=dist
	effects.update(dt,clock,player.position+Vector3.FORWARD*dist,state==RUN)
	shadow.position=Vector3(player.position.x,.025,0)
	shadow.scale=Vector3.ONE*(1.-player.position.y*.21)
	for i in 2:
		var foot:Vector3=rig.to_local(player.model.knees[i].to_global(Vector3(0,-.258,.067)))
		var contact:=1.-smoothstep(.048,.201,foot.y)
		slippers[i].visible=contact>.02
		slippers[i].position=Vector3(foot.x,.016,foot.z)
		slippers[i].scale=Vector3(.421*contact,1.,.584*contact)
	var pulse:=smoothstep(0.,.28,player.safe)*(.5+.5*sin(player.safe*18.)) if state==RUN else 0.
	forest.Kit.material(21).set_shader_parameter("pulse",pulse)
	forest.Kit.material(3).set_shader_parameter("pulse",pulse)
	frame_camera(t)
	hud.update_run(tracks,stars,dist/route.length)
