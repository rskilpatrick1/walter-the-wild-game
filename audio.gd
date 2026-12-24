extends Node
signal cue_played(key:String,db:float)
var players:={}
var muted:=false
var music:=true

func _ready() -> void:
	for key in ["theme","owl","jump","land","bump","splash","home","chase","bird","bear","cat","mew","yip","howl","woo","hooray","yeah","wow","paw","star","click"]:
		var path:String="res://audio/"+key+".wav"
		var source:AudioStreamWAV
		if FileAccess.file_exists(path): source=AudioStreamWAV.load_from_file(path)
		else: source=load(path)
		var cue:=AudioStreamPlayer.new()
		add_child(cue)
		cue.stream=source
		if key=="theme":
			source.loop_mode=AudioStreamWAV.LOOP_FORWARD
			source.loop_end=int(source.get_length()*source.mix_rate)
		if key in ["paw","star"]: cue.max_polyphony=3
		players[key]=cue
	volume()

func volume() -> void:
	for k in players:
		var db:float={"theme":-14.,"cat":4.,"mew":1.,"yip":3.,"howl":-3.5,"woo":-5.,"hooray":0.,"wow":-5.,"yeah":-1.,"home":-15.,"chase":-13.,"paw":-19.,"star":-15.,"click":-24.,"jump":-4.,"land":-7.}.get(k,-7.)
		players[k].volume_db=-80. if muted or (not music and k in ["theme","chase"]) else db

func play(key:String) -> void:
	players[key].play()
	cue_played.emit(key,players[key].volume_db)

func pause_all(value:bool) -> void:
	for p in players.values(): p.stream_paused=value

func stop_all() -> void:
	for p in players.values():
		p.stop()
		p.stream_paused=false
