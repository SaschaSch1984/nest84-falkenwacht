extends SceneTree
# Full game simulation, no live game saves. Run in v6 with an empty isolated XDG_DATA_HOME.
var failures=0
var parties=[]
func _initialize():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.is_absolute_path() or "qa" not in temp.get_file().to_lower() or not OS.get_user_data_dir().begins_with(temp+"/") or FileAccess.file_exists("user://rose1.json"):
		printerr("Please set XDG_DATA_HOME to an empty qa directory")
		quit(2)
		return
	call_deferred("go")
func check(y, item):
	if not y:
		failures+=1
		printerr("ERROR test: ",item)
func go():
	var game=load("res://chronicle.gd")
	for i in 8:
		var g=game.new()
		root.add_child(g)
		g.opts.fx=false
		g.opts.voice=false
		g.opts.music=false
		g.sound.config(g.opts)
		parties.append(g)
	var host=parties[0]
	host.d.realm.crew[0]=1
	host.d.realm.pair=2
	host.d.realm.nick="SpielTest"
	host.b.gold+=200
	host.d.gold=host.b.gold
	host.reset_field()
	host.start_battle()
	check(host.coop.host()=="","Host opened")
	var room="127.0.0.1#"+host.coop.code
	for i in range(1,8):
		var g=parties[i]
		check(g.coop.join(room)=="","Guest join")
	await create_timer(.8).timeout
	for i in range(1,8):
		var g=parties[i]
		check(g.visiting,"Visiting")
		check(g.d.realm.nick=="SpielTest","New realm fields")
		check(g.b.phase=="fight" and g.b.climate==host.b.climate and g.b.combo==2,"Synced battle")
	var initial=host.b.gate
	parties[1].issue("gate")
	parties[2].issue("power",0)
	parties[3].issue("form",2)
	await create_timer(.7).timeout
	check(host.b.gate!=initial and host.b.formation==2 and host.b.gaze>0,"Host used commands")
	for i in range(1,8):
		var g=parties[i]
		check(g.b.formation==2 and g.b.gaze>0 and g.b.gate==host.b.gate,"Synchronized")
	host.coop.stop()
	await create_timer(.6).timeout
	for i in range(1,8):
		var g=parties[i]
		check(not g.visiting,"Guest returns to own profile")
	for g in parties:g.queue_free()
	await process_frame
	print("LAN game results: ", failures, " failures with seven guests")
	quit(1 if failures>0 else 0)

