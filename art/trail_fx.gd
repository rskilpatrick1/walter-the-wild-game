extends Node3D
# The specks sit in world space so they pass the camera as Walter runs.
const Kit = preload("res://art/kit.gd")
var motes: Array[MeshInstance3D] = []
var dust: Array[MeshInstance3D] = []
var next := 0
var timer := 0.

func _ready() -> void:
	var model := Kit.new()
	model.ball(Vector3.ZERO,Vector3.ONE,Color("fff8a5"),Vector3.ZERO,6)
	var light := model.mesh(2)
	model = Kit.new()
	model.ball(Vector3.ZERO,Vector3(1.,.79,1.),Color("ffe4a7"),Vector3.ZERO,7)
	var sand := model.mesh()
	for i in 84:
		var item := MeshInstance3D.new()
		item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(item)
		if i<68:
			item.mesh=light
			motes.append(item)
		else:
			item.mesh=sand
			dust.append(item)
	reset()

func reset() -> void:
	next=0
	timer=0.
	for item in dust: item.hide()
	for item in motes: item.hide()

func update(dt: float, clock: float, runner: Vector3, running: bool) -> void:
	for i in motes.size():
		var item:=motes[i]
		var z:=fposmod(i*17.81+runner.z,36.)-4.
		var s:=1. if i%2==0 else -1.
		item.position = Vector3(s*(2.55+fposmod(i*1.54,2.83)+.47*sin(clock+i)),1.92+1.44*cos(i*1.52)+.27*sin(clock*1.7+i),runner.z-z)
		var intensity:=.5+.5*sin(clock*2.6+i*4.3)
		item.visible=intensity>.13
		item.scale=Vector3.ONE*(.012+.026*intensity)
	for item in dust:
		if item.visible:
			item.position.y+=dt*.59
			item.scale-=Vector3.ONE*dt*.21
			if item.scale.x<.009: item.hide()
	if not running or runner.y>0.: return
	timer-=dt
	if timer<=0:
		timer=.104
		for j in 2:
			var item:=dust[next]
			item.show()
			item.position=runner+Vector3((.17+j*.084)*(1 if next%4<2 else -1),.074,.14+j*.13)
			item.scale=Vector3.ONE*(.077-j*.03)
			next=(next+1)%dust.size()
