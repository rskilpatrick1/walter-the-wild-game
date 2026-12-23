extends Node3D
const Kit = preload("res://art/kit.gd")
static var models := {}
var width := 6.68
var passed := false

func setup(span: float) -> void:
	width = span
	if not models.has(span):
		var m := Kit.new()
		var along := Vector3(0,0,PI/2)
		m.tube(Vector3(0,.304,0),.303,width,Color("783724"),along,1.,16)
		for j in 11:
			var a := j*TAU/11.
			m.tube(Vector3(0,.30+.273*sin(a),.273*cos(a)),.052,width-.09,Color("ac5026") if j%2 else Color("904023"),along,1.,6)
		for s in [-1.,1.]:
			for i in 4:
				m.tube(Vector3(s*(width*.5+i*.006),.305,0),.259-.058*i,.016,Color("ffcb78") if i%2==0 else Color("d78438"),along,1.,16)
			m.tube(Vector3(s*(width*.5-.23),.31,0),.341,.102,Color("fec457"),along,1.,16)
			m.box(Vector3(.155*s,.413,.31),Vector3(.435,.121,.072),Color("fff3a4"),Vector3(0,0,-s*.56))
			if width>5.:
				for t in [-1,1]:
					m.box(Vector3(2.*t+.155*s,.413,.31),Vector3(.435,.121,.072),Color("fff3a4"),Vector3(0,0,-s*.56))
		m.tube(Vector3(-width*.32,.602,0),.097,.251,Color("864123"),Vector3(0,0,.73))
		m.tube(Vector3(-width*.32-.082,.698,0),.083,.023,Color("ffcf79"),Vector3(0,0,.73))
		for j in 22:
			var x:=.246*j-2.7
			if absf(cos(x*3.512))<.36: continue
			m.ball(Vector3(x,.593,.028),Vector3(.251,.048+.054*sin(j*.844),.171),Color("82a431"),Vector3(0,j*.124,.071),8)
		models[span] = m.mesh(5)
	var item := MeshInstance3D.new()
	item.mesh = models[span]
	add_child(item)
