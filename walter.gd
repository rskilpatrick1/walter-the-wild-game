extends Node3D
const Runner = preload("res://art/runner.gd")
const LANE_WIDTH:=2.
const BUMP_TIME:=.8
const DUCK_TIME:=.8
var lane:=0
var vertical_speed:=0.
var bump_timer:=0.
var safe:=0.
var duck_timer:=0.
var buffered_jump:=0.
var speed:=11.
var lean:=0.
var crouch:=0.
var model:=Runner.new()

func _ready() -> void:
	add_child(model)

func reset() -> void:
	position=Vector3.ZERO
	lane=0
	speed=11.
	vertical_speed=0.
	bump_timer=0.
	safe=0.
	duck_timer=0.
	buffered_jump=0.
	lean=0.
	crouch=0.
	model.welcome=1.
	model.show()
	model.rotation=Vector3.ZERO
	model.scale=Vector3.ONE
	model.pose(0.,0.,0.,0.,0.,true)

func step(direction:int) -> void:
	lane=clampi(lane+direction,-1,1)

func jump() -> void:
	duck_timer=0.
	buffered_jump=.14

func duck() -> void:
	duck_timer=DUCK_TIME
	buffered_jump=0.
	if position.y>0.: vertical_speed=-14.

func stumble() -> void:
	speed*=.4
	safe=1.8
	bump_timer=BUMP_TIME

func advance(dt:float, progress:float, chasing:bool, hold:bool) -> float:
	var target:=lane*LANE_WIDTH
	lean=move_toward(lean,clampf(target-position.x,-1.,1.),dt*8.)
	position.x=move_toward(position.x,target,12.*dt)
	if hold:
		duck_timer=maxf(.14,duck_timer)
		buffered_jump=0.
	if buffered_jump>0 and position.y<=0:
		vertical_speed=7.8
		buffered_jump=0.
	buffered_jump-=dt
	vertical_speed-=24.*dt
	position.y=maxf(0.,position.y+vertical_speed*dt)
	if position.y<=0: vertical_speed=0.
	bump_timer=maxf(0.,bump_timer-dt)
	safe=maxf(0.,safe-dt)
	duck_timer=maxf(0.,duck_timer-dt)
	var pace:=lerpf(11.,16.5,progress)*(1.15 if chasing else 1.)
	speed=lerpf(speed,pace*(.45 if bump_timer>0 else 1.),dt*1.5)
	model.visible=true
	model.rotation.y=PI-lean*.23
	model.pose(dt,minf(1.19,speed/11.7),position.y,lean,smoothstep(.3,.8,bump_timer),false)
	crouch=move_toward(crouch,1. if duck_timer>.117 else 0.,dt*8.6)
	if crouch>0.:
		var bend:=smoothstep(0.,1.,crouch)
		model.hips.position.y=lerpf(model.hips.position.y,.323+.029*absf(sin(model.stride)),bend)
		model.chest.rotation.x=lerpf(model.chest.rotation.x,1.247,bend)
		model.head.rotation.x=lerpf(model.head.rotation.x,-.88,bend)
		for i in 2:
			var step_phase:=sin(model.stride)*(i*2.-1.)
			model.legs[i].rotation.x=lerpf(model.legs[i].rotation.x,-1.09+.414*step_phase,bend)
			model.knees[i].rotation.x=lerpf(model.knees[i].rotation.x,1.748+.188*step_phase,bend)
			model.arms[i].rotation.x=lerpf(model.arms[i].rotation.x,.53-.312*step_phase,bend)
	return dt*speed
