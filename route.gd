extends RefCounted
# Positions in a leg are measured from its start along local -Z.
const COUNT := 14
const TURN_ZONE := 18.
const CAST := {1:"polly",3:"owl",4:"major",7:"coyote",10:"cat",12:"return"}
const RIDGE_CAST := {0:"polly",2:"cat",3:"owl",4:"major",7:"coyote",10:"return"}
var tower:=false
var rng := RandomNumberGenerator.new()
var legs := []
var length := 0.
var totals := [0,0]

func plan(run_seed: int) -> void:
	rng.seed=run_seed
	legs.clear()
	totals=[0,0]
	length=0.
	var start:=Vector3.ZERO
	var heading:=0
	var kinds:=["rock","stump","thorns"]
	var count:=11 if tower else COUNT
	for i in count:
		var turn:=(-1 if rng.randf()<.5 else 1) if heading==0 else -heading
		if i==count-1: turn=0
		var size:=float(rng.randi_range(78,111))
		if i==0: size=90.
		if i==3: size=100.
		if i==count-1: size=70.
		var bridge:=tower and i in [1,5,9]
		if bridge: size=110.
		var basis:=Basis(Vector3.UP,-heading*PI*.5)
		var leg:={"index":i,"frame":Transform3D(basis,start),"start":length,"size":size,
			"turn":turn,"fork":i>0 and turn!=0 and (i==2 or rng.randf()<.59),
			"bridge":bridge,"tower":tower,"friend":(RIDGE_CAST if tower else CAST).get(i,""),"hazards":[],"loot":[]}
		var gap:=22.-i*.38
		var at:=rng.randf_range(20.5,22.)
		if i==0: at=26.
		if i==3: at=69. # The owl has the trail to itself during its dive.
		if i==4: at=63.
		var stop:=size-(26. if turn else 31.)
		if tower and i==count-1: stop=0.
		if bridge:
			stop=0.
			# A single sidestep lines up the jump. Each crossing has a new line.
			var side:=1 if rng.randi_range(0,1) else -1
			var lane:=0 if i==1 else side
			var blocked:=[0,-side] if lane!=0 else [-1,1]
			leg.hazards.append({"at":32.,"kind":"stump","lanes":blocked,"path":lane,"done":false})
			for j in 9: reward(leg,22.+3.6*j,lane,0.)
			leg.hazards.append({"at":59.,"kind":"log","lanes":[],"path":lane,"done":false})
			reward(leg,59.,lane,2.36)
			leg.loot.back().kite=[1,5,9].find(i)
			for j in 4: reward(leg,65.+3.*j,0,0.)
			if i>1: leg.hazards.append({"at":81.,"kind":"branch","lanes":[],"path":0,"done":false})
		var n:=0
		var approach_lane:=0
		while at<stop:
			var deck:=["log","block","block","branch","stream"]
			var kind:String=deck[rng.randi_range(0,4)]
			if tower and i==0: kind=["branch","block","log"][mini(n,2)]
			elif i==0: kind=["log","block"][mini(n,1)]
			if i==1: kind="branch" if n==0 else "block" if n==1 else kind
			if i==2 and n==0: kind="stream"
			if i in [5,8,11] and n==0: kind="block"
			# Leave room for landing before a second jump cue. Allow for
			# the chase boost on the two stretches where it can be active.
			if n>0 and kind in ["stream","log"] and leg.hazards.back().kind in ["stream","log"]:
				var spacing:=20.45 if i in [7,8] or i>=10 or tower else 18.21
				at=maxf(at,leg.hazards.back().at+spacing)
				if at>=stop: break
			var lane:=rng.randi_range(-1,1)
			if i==0 or (i==1 and n==0): lane=0
			if n>0 and kind!="block" and leg.hazards.back().kind in ["rock","stump"]:
				lane=approach_lane
			var blocked:=[]
			if kind=="block":
				var look:int=(i/3)%3 if n==0 and i in [5,8,11] else rng.randi_range(0,2)
				kind="rock" if i==0 else "stump" if i==1 else kinds[look]
				if kind=="thorns":
					var choices:=[-1,0,1]
					choices.erase(lane)
					blocked.append(choices[rng.randi_range(0,1)])
					if i>4 and rng.randf()<.55: blocked=choices
				else:
					# The previous run of prints leads into the blocked lane.
					# Keep the next line reachable with a single sidestep.
					var direction:=1 if rng.randi_range(0,1) else -1
					lane=direction if approach_lane==0 else 0
					blocked.append(approach_lane)
					if i>4 and rng.randf()<.55:
						blocked.append(-lane-approach_lane)
			approach_lane=lane
			leg.hazards.append({"at":at,"kind":kind,"lanes":blocked,"path":lane,"done":false})
			if kind in ["log","stream"]: reward(leg,at,lane,2.12)
			var stars:=i>0 and rng.randf()<.25 and not kind in ["rock","stump"]
			for j in 3:
				var pos:float=at-11+j*2.55
				if kind in ["rock","stump"]: pos=at-7.4+j*4.15
				reward(leg,pos,lane,1. if stars else 0.)
			at+=gap+rng.randf_range(-1.,2.)
			n+=1
		if i==3:
			for j in 8: reward(leg,11+j*4.,0,0.)
		if i==4:
			for j in 6: reward(leg,30+j*2.4,0,1.,true)
		if i==count-1:
			for j in 6: reward(leg,size-19+j*2.4,0,0.)
		if turn:
			for j in 6: reward(leg,size-14+j*2.4,0,0.)
		if i>0:
			for j in 3: reward(leg,1.5+j*2.,0,0.)
		legs.append(leg)
		length+=size
		start+=basis*Vector3.FORWARD*size
		heading+=turn

func reward(leg: Dictionary, at: float, lane: int, height: float, gift:=false) -> void:
	leg.loot.append({"at":at,"lane":lane,"height":height,"taken":false,"gift":gift})
	totals[1 if height>0 else 0]+=1

# Roll the camera around the bend on a quadratic curve; the runner never
# snaps from one camera direction to the next at the join.
func frame(i: int, s: float) -> Transform3D:
	var leg:Dictionary=legs[i]
	var base:Transform3D=leg.frame
	var radius:=6.2
	if (s<radius and i>0) or (s>leg.size-radius and leg.turn):
		var n:=i-1 if s<radius else i
		var before:Transform3D=legs[n].frame
		var after:Transform3D=legs[n+1].frame
		var u:float=.5+(s if s<radius else s-leg.size)/(2.*radius)
		var a:=after.origin+before.basis.z*radius
		var b:=after.origin-after.basis.z*radius
		var pos:=a.bezier_interpolate(a.lerp(after.origin,2./3.),b.lerp(after.origin,2./3.),b,u)
		return Transform3D(before.basis.slerp(after.basis,smoothstep(0.,1.,u)),pos)
	return base.translated_local(Vector3.FORWARD*s)
