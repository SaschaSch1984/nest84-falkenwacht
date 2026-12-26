extends Node
## Falkenwacht. Two music stems, one event cue, one spoken line and a
## bounded set of effect voices. All timings here use real playback time.

const FX_CHANNELS = 10
const SONGS = ["theme","battle"]
const INTERVAL_MS = {
	"hit":115, "sword":102, "slash":96, "bow":120, "arrow":120,
	"magic":170, "heal":370, "coin":175, "wall":240, "fall":190,
	"stone":160, "portal":230, "bark":620, "gaze":650, "horn":900,
	"win":1200, "loss":1200, "heerbann":3000, "click":45
}
const MIX_DB = {
	"click":-8.0, "hit":-18.0, "sword":-15.0, "slash":-15.0, "arrow":-14.0,
	"bow":-14.0, "magic":-13.0, "heal":-13.0, "wall":-11.0, "coin":-12.0,
	"fall":-16.0, "bark":-5.0, "gaze":-5.0, "win":-5.0, "loss":-5.0
}
var _songs = []
var _pool = []
var _speech: AudioStreamPlayer
var _march: AudioStreamPlayer
var _moon: AudioStreamPlayer
var _puppy: AudioStreamPlayer
var _cache = {}
var _next = {}
var _rng = RandomNumberGenerator.new()
var _music_enabled = true
var _effects_enabled = true
var _voice_enabled = true
var _fighting = false
var _suspended = false
var _mix = 0.0
var _gain = 0.0
var _duck = 1.0
var _tts_active = false
var _tts_end_ms = 0

func _player(label:String) -> AudioStreamPlayer:
	var p=AudioStreamPlayer.new()
	p.name=label
	add_child(p)
	return p

func _file(cue:String):
	if _cache.has(cue):
		return _cache[cue]
	if cue.is_empty() or cue.get_file()!=cue or ".." in cue:
		return null
	for ext in ["ogg","mp3","wav"]:
		var path="res://music/"+cue+"."+ext
		if not ResourceLoader.exists(path):
			continue
		var resource=load(path)
		if resource is AudioStream:
			_cache[cue]=resource
			return resource
	_cache[cue]=null
	return null

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	_rng.randomize()
	_speech=_player("Helden")
	_march=_player("Heerbann")
	_moon=_player("Blutmond")
	_puppy=_player("Dackelblick")
	_moon.stream=_file("bloodmoon")
	_puppy.stream=_file("puppy")
	_puppy.volume_db=-5.0
	for j in FX_CHANNELS:
		_pool.append(_player("Klang%d"%j))
	for name_id in SONGS:
		var p=_player("Musik_"+name_id)
		var clip=_file(name_id)
		if clip is AudioStreamOggVorbis or clip is AudioStreamMP3:
			clip.loop=true
		elif clip is AudioStreamWAV:
			clip.loop_mode=AudioStreamWAV.LOOP_FORWARD
			clip.loop_end=clip.get_length()*clip.mix_rate
		p.stream=clip
		p.volume_db=-80.0
		_songs.append(p)
	_mix=1.0 if _fighting else 0.0

func config(opts:Dictionary):
	_music_enabled=bool(opts.get("music",true))
	_voice_enabled=bool(opts.get("voice",true))
	_effects_enabled=bool(opts.get("fx",true))
	if not is_node_ready():
		return
	if not _voice_enabled:
		_speech.stop()
		_stop_tts()
	if not _music_enabled:
		_march.stop()
		_moon.stop()
		_puppy.stop()
	if not _effects_enabled:
		for p in _pool:
			p.stop()
		_next.clear()

func mood(fighting:bool):
	_fighting=fighting

func _process(dt:float):
	if _suspended:
		return
	_mix=move_toward(_mix,1.0 if _fighting else 0.0,dt*0.85)
	_gain=move_toward(_gain,1.0 if _music_enabled else 0.0,dt*(1.2 if _music_enabled else 7.0))
	if _tts_active and Time.get_ticks_msec()>_tts_end_ms and not DisplayServer.tts_is_speaking():
		_tts_active=false
	var speaking=_speech.playing or _tts_active
	if _moon.playing:
		_moon.volume_db=-19.0 if _march.playing or _puppy.playing or speaking else -8.0
	var destination=0.07 if _march.playing or _moon.playing or _puppy.playing else (0.32 if speaking else 1.0)
	_duck=move_toward(_duck,destination,dt*(7.0 if _duck>destination else 1.5))
	_march.volume_db=-15.0 if speaking or _puppy.playing else -6.0
	for j in 2:
		var p=_songs[j]
		if not p.stream:
			continue
		var weight=_mix if j==1 else 1.0-_mix
		if not _songs[1-j].stream:
			weight=1.0
		var amount=_gain*sqrt(weight)*_duck
		if amount<=0.0001:
			if p.playing:
				p.stop()
		else:
			p.volume_db=(-11.0 if j==0 else -12.0)+linear_to_db(amount)
			if not p.playing:
				p.play()

func play(cue:String):
	if _suspended or not is_node_ready():
		return
	if cue in ["victory","defeat"]:
		_march.stop()
		_moon.stop()
	if cue in ["puppy","bloodmoon"]:
		var musician=_puppy if cue=="puppy" else _moon
		if _music_enabled and musician.stream:musician.play()
		return
	var special=cue in ["heerbann","bossintro"]
	if (special and not _music_enabled) or (not special and not _effects_enabled):
		return
	var now=Time.get_ticks_msec()
	if now<_next.get(cue,0):
		return
	var clip=_file(cue)
	if not clip:
		return
	_next[cue]=now+INTERVAL_MS.get(cue,95)
	if special:
		if not _march.playing or cue=="heerbann":
			_march.stream=clip
			_march.volume_db=-8.0
			_march.play()
		return
	var target=null
	var quietest=float(MIX_DB.get(cue,-9.0))
	for player in _pool:
		if not player.playing:
			target=player
			break
		if player.volume_db<quietest:
			quietest=player.volume_db
			target=player
	if target==null:
		return
	target.stream=clip
	target.pitch_scale=_rng.randf_range(0.94,1.07) if cue in ["sword","arrow","bow","hit","slash","wall","bark"] else 1.0
	target.volume_db=float(MIX_DB.get(cue,-9.0))
	target.play()

func say(hero:int,words:String):
	if not _voice_enabled or _suspended or not is_node_ready() or hero<0 or hero>6:
		return
	_speech.stop()
	_stop_tts()
	var clip=_file("voice%d"%hero)
	if clip:
		_speech.stream=clip
		_speech.volume_db=-2.5
		_speech.play()
	elif not words.is_empty() and DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
		# Only use a German device voice. The on-screen line remains available
		# where no German language data has been installed.
		# Desktop Linux can report TTS even if libspeechd is absent.
		if OS.get_name()=="Linux" and not ["/usr/lib/x86_64-linux-gnu/libspeechd.so.2","/usr/lib64/libspeechd.so.2","/usr/lib/libspeechd.so.2","/lib/x86_64-linux-gnu/libspeechd.so.2"].any(func(path):return FileAccess.file_exists(path)):return
		var choices=DisplayServer.tts_get_voices_for_language("de")
		if not choices.is_empty():
			var selected=choices[hero%choices.size()]
			var pitch=[0.89,1.06,1.11,1.15,0.82,0.97,0.80][hero]
			DisplayServer.tts_speak(words,selected,87,pitch,0.98,hero+1,true)
			_tts_active=true
			_tts_end_ms=Time.get_ticks_msec()+700

func _stop_tts():
	if _tts_active:
		DisplayServer.tts_stop()
		_tts_active=false

func _notification(what):
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_RESUMED]:
		_suspended=what==NOTIFICATION_APPLICATION_PAUSED
		if _suspended:
			_stop_tts()
		for p in get_children():
			if p is AudioStreamPlayer:
				p.stream_paused=_suspended

func _exit_tree():
	_stop_tts()
