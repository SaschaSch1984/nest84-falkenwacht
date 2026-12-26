extends SceneTree
# From v5. Always point the test at a disposable XDG_DATA_HOME.
# XDG_DATA_HOME="$(mktemp -d "$PWD/qa-ui.XXXXXX")" godot --headless --path game --script "$PWD/qa_realm_ui.gd"
# XDG_DATA_HOME="$(mktemp -d "$PWD/qa-ui.XXXXXX")" godot --headless --main-pack "$PWD/game.pck" --script "$PWD/qa_realm_ui.gd"
# The --main-pack argument can also point to a Windows EXE or Linux executable with an embedded PCK.
# For APK assets, create a ZIP with project.binary and the .godot directory at its root:
# out=$(mktemp -d "$PWD/qa-apk.XXXXXX")
# unzip -q Falkenwacht-5.0.apk 'assets/*' -d "$out"
# (cd "$out/assets" && zip -q -0 -r ../assetpack.zip . -x 'dexopt/*')
# XDG_DATA_HOME="$out" godot --headless --main-pack "$out/assetpack.zip" --script "$PWD/qa_realm_ui.gd"
# Main-pack tests use Godot desktop; they test bundled assets, not JS or Android integrations.
var g
var checks=0
var failures=0

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",what," / ",g.page," / ",g.b.phase)

func _initialize():
	var temp=OS.get_environment("XDG_DATA_HOME")
	if not temp.is_absolute_path() or "qa" not in temp.get_file().to_lower() or not OS.get_user_data_dir().begins_with(temp+"/") or FileAccess.file_exists("user://rose1.json"):
		printerr("Use a fresh isolated XDG_DATA_HOME ending in qa-ui.XXXXXX")
		quit(2)
		return
	call_deferred("run_all")

var measured={}
func frame():
	g.queue_redraw()
	await process_frame
	await process_frame

	for pair in g.clickareas:
		var id=pair[1]
		if !id.begins_with("six:"):continue
		var token=[g.page,g.trial,id,pair[0]]
		if measured.has(token):continue
		measured[token]=true
		check(visible(id),"new control center "+id)

func area(id):
	for row in g.clickareas:
		if row[1]==id:return row[0]
	return Rect2()

func visible(id):
	var r=area(id)
	return r.has_area() and g.find_hit(r.get_center())==id and Rect2(0,0,1600,900).encloses(r)

func click(id,p=Vector2.ZERO):
	if not visible(id):
		check(false,"unreachable action "+id)
		return
	if p==Vector2.ZERO:p=area(id).get_center()
	check(g.find_hit(p)==id,"click "+id)
	for pressed in [true,false]:
		var e=InputEventMouseButton.new()
		e.button_index=MOUSE_BUTTON_LEFT
		e.position=p
		e.pressed=pressed
		g._input(e)
	await frame()

func snapshot():
	return FileAccess.get_file_as_string(g.slpath(g.slot))

func saved():
	return g.validate(g.disk(g.slpath(g.slot)))

func defaults():
	g.d=g.blank_profile()
	g.fresh()
	g.save_now()
	await frame()

func reload_profile():
	g.init_game()
	g.fresh()
	await frame()

func finish(win:bool):
	check(g.b.phase=="fight","fight before conclusion")
	# Resolve damage through the simulation and render the actual result overlay.
	# Flush the queue immediately to keep the UI test deterministic and quick.
	if win:
		while g.b._queue.size()>0:
			var item=g.b._queue.pop_front()
			g.b._monster(item[1],item[2])
		for e in g.b.enemies:
			for j in 3:g.b._damage(e,1e9)
	else:
		for burst in 5:
			g.b.last_stand=0.0
			g.b.theo_saved=true
			g.b._fortress(1e9,false,"test",Vector2(45,560))
	g.paused=false
	g._process(.01)
	g.end_delay=0.0
	g._process(.01)
	await frame()
	check(g.b.phase==("win" if win else "loss"),"simulation finished")
	check(g.page==(("won" if g.d.complete else "victory") if win else "lost"),"outcome displayed")

func seq6(ids):
	for id in ids:
		await click("six:"+id if !id.begins_with("/") else id.substr(1))

func run_all():
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await frame()
	g.opts.fx=false
	g.opts.music=false
	g.opts.voice=false
	g.sound.config(g.opts)
	g.set_process(false)
	Engine.max_fps=0
	var old=g.d.duplicate(true)
	old.erase("empire")
	old.complete=true
	old.wave=501
	old.realm.hold=old.realm.hold.slice(0,120)
	old.realm.hold[110]=1
	var upgraded=g.validate(old)
	check(!upgraded.complete and upgraded.realm.hold.size()==500 and upgraded.realm.hold[110]==1,"5.0 save migration")
	var start=snapshot()
	await seq6(["palace","play:0"])
	for j in 76:
		g._process(.16)
		if j%4==0:await frame()
	await frame()
	check(g.b.butcher6 and g.b.phase=="fight" and g.b.titan==6,"cinematic finished")
	await seq6(["orders","dog6:0","orders","rally6:1"])
	await seq6(["return"])
	check(start==snapshot(),"demo preserved slot")
	await seq6(["arc","arc","arc","endfilm"])
	check(g.b.butcher6 and g.b.phase=="fight","story route")
	await seq6(["orders","dog6:5"])
	for j in 3900:
		if g.b.phase!="fight":break
		g._process(.033)
		if g.page=="five_movie":g.finish_movie()
		if j%200==0:await frame()
	for j in 40:g._process(.15)
	await frame()
	check(g.page=="victory" and g.original.empire.metzger==1,"boss victory")
	await seq6(["return","/close"])
	if g.page!="":await click("close")
	await reload_profile()
	check(g.e6.metzger==1 and g.e6.chap==3,"story persistence")
	g.b.gold=9000
	g.d.gems=456
	g.r5.stone=4000
	g.save_now()
	g.fresh()
	await frame()
	await seq6(["hub","house"])
	for i in 8:await click("six:rose")
	check(g.e6.roses==8 and g.b.roses6==8,"rose household")
	await seq6(["/close","atlas","realm:29","province:2","/new:position:9"])
	check(g.site5==499,"final district")
	await seq6(["/close","/close","hub","embassy","convoy:1"])
	check(g.trial=="pirate","sea battle")
	await seq6(["/start","return","/close","/close","garden","tame","pet:1","tame","fuse"])
	check(g.e6.breeds==1,"crossbreed")
	await seq6(["/close","smith","metal:2","essence:2"])
	g.hero6.text="Saschas Glut"
	await seq6(["forge","enchant","potion"])
	check(g.e6.crafted[0].name=="Saschas Glut" and g.e6.potion and g.e6.equipped==0,"forge")
	await seq6(["/close","guardians","folk:1","kit","chronicles","/close","district"])
	g.e6.layers[0]=1
	await seq6(["rebuild","/start","return","/close","pass","copy"])
	check(g.code6.text.begins_with("ROSE6-"),"export")
	g.code6.text="HEIM6-"+Marshalls.raw_to_base64(JSON.stringify({"name":"Arn","lv":99,"weapon":"Axt","deed":2}).to_utf8_buffer())
	await seq6(["read"])
	check(g.e6.guest=="Arn" and g.e6.deed==2,"guest")
	await seq6(["/close","env","profile:0","profile:1","profile:2","wave:100","enemy:1","storm","season","party","play:6"])
	check(g.trial=="lab" and g.b.sandbox,"XXL")
	await seq6(["return","mode:4","horde6:1","return","mode:7","horde6:2","return","mode:5","/start"])
	await finish(true)
	await click("six:next:"+str(g.offers6[0]))
	check(g.trial=="rogue" and g.d.wave==2,"Rogue")
	await seq6(["return","mode:3","/start"])
	await finish(true)
	await seq6(["next:-1","return","mode:6","/close","/close","/start"])
	check(g.page=="six_confirm","hardcore")
	await seq6(["go"])
	await finish(false)
	check(g.e6.line.is_empty() and !g.e6.dead.is_empty() and saved().men.is_empty(),"hardcore retained")
	print("Empire · ",checks," controls and actions · ",failures," failures")
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)
