extends Node3D
const Kit=preload("res://art/kit.gd")
var fingers:Node3D
var side:float

# Hand coordinates are measured from the wrist. The fingers are at -Y,
# palm facing +Z, so the thumb rotates toward the face in a wave.
func fit(parent:Node3D,root:Vector3,s:float,size:float,skin:Color,kind:int,relaxed:=false) -> void:
	parent.add_child(self)
	side=s
	position=root
	scale=Vector3.ONE*size
	var palm:=Kit.new()
	palm.loft([[-.027,.029,.028],[-.014,.042,.037],[.001,.047,.041],[.019,.053,.041],
		[.044,.066,.044,s*.003,.003],[.072,.072,.038],
		[.097,.071,.033],[.108,.065,.027],[.115,.052,.017],[.12,.004,.005]],skin,false,20)
	# The thumb sweeps away from the heel and turns forward at the tip.
	palm.loft([[.018,.008,.009,s*.031,.007],[.037,.029,.027,s*.044,.014],
		[.058,.031,.029,s*.061,.019],[.073,.027,.023,s*.075,.017],
		[.088,.023,.021,s*.09,.022],[.104,.021,.019,s*.098,.029],
		[.114,.017,.016,s*.101,.035],[.12,.011,.01,s*.101,.038],
		[.123,.001,.001,s*.1,.038]],skin)
	palm.mount(self,kind)
	var digits:=Kit.new()
	for i in 4:
		var x:float=s*[.051,.016,-.019,-.051][i]
		var fan:float=s*[.018,.004,-.008,-.021][i]
		var r:float=[.0185,.0184,.0173,.0157][i]
		var l:float=[.104,.115,.106,.084][i]
		var rows:=[]
		for station in [[-.12,.57],[.0,1.04],[.18,1.],[.46,.912],[.73,.872],[.86,.84],[.94,.68],[.987,.38],[1.,.022]]:
			var t:float=station[0]
			var w:float=r*station[1]
			var curl:=.024*maxf(0.,t-.17)*t
			if relaxed: curl*=2.48+.26*i
			var along:=l*t-(.035 if relaxed else .005)*t*t*t
			rows.append([along,w,w*1.12,x+fan*t*(.367 if relaxed else 1.),curl+.001*i+.002*i*t*t])
		digits.loft(rows,skin,false,12)
	fingers=digits.mount(self,kind)
	fingers.position=Vector3(0,-.096,0)

func pose(wave:float,phase:float,action:float) -> void:
	rotation=Vector3(-.082,side*lerpf(-2.574,.035,wave),side*wave*(.481+.179*sin(phase)))
	fingers.rotation.x=lerpf(-.286-action*.474,-.052-.082*cos(phase),wave)
