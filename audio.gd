extends Node
signal cue_played(key:String,db:float)
var players:={}
var muted:=false
var music:=true

func _ready() -> void:
	for key in ["theme","owl","jump","bump","splash","home","chase","bird","bear","cat","paw","star","click"]:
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
		var db:float={"theme":-14.,"chase":-10.,"paw":-17.,"star":-15.,"click":-21.,"jump":-11.}.get(k,-7.)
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
