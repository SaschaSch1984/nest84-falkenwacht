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
		if !id.begins_with("new:"):continue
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

func open5(id):
	if not g.page:await click("new:realm")
	check(g.page=="five_realm","open kingdom")
	await click("new:"+id)
	check(g.page=="five_"+id,"enter "+id)

func movie():
	await defaults()
	var before=snapshot()
	await click("new:moviedemo")
	check(g.page=="five_movie" and g.b.divine_used and g.b.last_stand==10,"divine demo")
	for j in 84:
		g._process(.16)
		if j in [0,20,28,47,61,72,81]:
			await frame()
			check(visible("new:skip") and g.b.last_stand==10 and g.movie_cue==(0 if j<24 else 1 if j<46 else 2 if j<64 else 3),"movie "+str(j))
	await frame()
	check(g.movie5<0 and g.page=="" and g.b.phase=="fight","film resumes battle")
	await click("v4:return")
	check(snapshot()==before and !g.trial and g.b.phase=="prep","film test isolates profile")
	await defaults()
	await click("new:moviedemo")
	await click("new:skip")
	check(g.movie5<0 and g.page=="","film skip")
	await click("v4:return")

func fund():
	await defaults()
	g.b.gold=90000
	g.d.gems=800
	g.r5.stone=90000
	g.save_now()
	g.fresh()
	await frame()

func city():
	await fund()
	await open5("elite")
	await click("new:hire:0")
	check(g.r5.crew[0]==0,"tavern required")
	await click("new:capital")
	for j in 8:
		await click("new:tower:"+str(j))
		await click("new:plot:"+str(j))
		await click("new:build")
		check(g.r5.city[j]==1 and g.r5.capital[j]==j,"place building "+str(j))
	await click("new:voyage:0")
	await click("new:tower:2")
	await click("new:hatch")
	check(g.r5.return_at>0 and g.r5.egg>0,"timers")
	g.r5.egg=1
	g.r5.return_at=1
	g.collect5()
	check(g.r5.pets[3] and g.r5.voyages==1,"hatching and ship")
	await click("new:tower:3")
	var gem=g.d.gems
	var stone=g.r5.stone
	await click("new:swap:0")
	await click("new:swap:1")
	check(g.d.gems==gem+2 and g.r5.stone==stone+15,"market")
	await click("close")
	await open5("stable")
	for j in 4:
		await click("new:pet:"+str(j))
		await click("new:mount:"+str(j))
		check(g.r5.pet==j and g.r5.mount==(0 if j<3 else 3),"pet and mount "+str(j))
	await click("close")
	await open5("elite")
	for j in 10:
		for k in 3:await click("new:hire:"+str(j))
		check(g.r5.crew[j]==2 and g.b.elite_survivors()[j]==2,"party "+str(j))
	await click("close")
	await open5("avatar")
	g._process(.01)
	check(g.alias_box.visible,"name input visible")
	g.alias_box.text="  Sascha  "
	await click("new:name")
	check(saved().realm.nick=="Sascha","avatar saved")
	for j in 20:
		await click("new:job:"+str(j))
		await click("new:special:"+str(j%3))
		check(g.r5.spec==j%3 and g.r5.job==j and g.b.avatar_art==j%10,"role "+str(j))
	for j in 6:
		await click("new:move:"+str(j))
		check(g.r5.move==j,"skill "+str(j))
	await click("close")
	g._process(.01)
	check(!g.alias_box.visible,"hide name input")
	g.r5.bonds.fill(1)
	g.r5.theo=100
	await open5("bonds")
	for j in 6:
		await click("new:story:"+str(j))
		await click("new:combos:"+str(j))
		check(g.r5.pair==j and g.b.combo==j,"pair "+str(j))
	await click("close")
	await open5("dog")
	for j in 8:
		await click("new:ability:"+str(j))
		check(g.r5.talents[j]==1 and g.b.talents[j],"talent "+str(j))
	await click("close")
	await click("close")
	await reload_profile()
	check(g.r5.nick=="Sascha" and g.r5.crew.count(2)==10 and g.r5.talents.count(1)==8 and g.r5.job==19 and g.r5.pair==5,"roster saved")

func lands():
	await open5("lands")
	for i in 50:
		for j in 10:
			await click("new:position:"+str(j))
			check(g.site5==10*i+j,"select region "+str(g.site5))
		await click("new:land:1")
	await click("new:land:-1")
	await click("new:position:9")
	await click("new:march")
	check(g.trial=="" and g.site5==499,"prevent skipping lands")
	await click("new:land:1")
	await click("new:march")
	check(g.trial=="front","land prep")
	await click("start")
	await click("new:cast")
	check(g.b.avatar_cd>13 and g.training5==1,"cast")
	await click("new:cast")
	check(g.training5==1,"cooldown")
	await click("new:combat")
	await click("new:pair")
	check(g.b.combo_used,"combo")
	await click("new:combat")
	await click("new:god")
	check(g.page=="five_movie","divine")
	await click("new:skip")
	await finish(true)
	await click("new:exit")
	check(g.page=="five_lands" and g.r5.training[5]==1 and g.r5.hold[0]==1 and saved().realm.hold[0]==1 and g.d.wave==1,"land victory")
	await click("close")

func dungeon():
	await open5("dungeon")
	await click("new:descent")
	check(g.trial=="deep","dungeon prep")
	var j=g.roll5%3
	await click("start")
	await finish(true)
	await click("new:exit")
	check(g.page=="five_dungeon" and g.d.wave==1 and g.r5.dungeons==1 and saved().realm.parts.count(1)==1 and g.r5.training[5]==1,"dungeon returned")
	await click("new:forge")
	await click("new:stock:2")
	var n=g.r5.runes[j]
	await click("new:gem:"+str(j))
	await click("new:socket:1")
	check(g.r5.sockets[1]==j and g.r5.set_id==2 and g.r5.runes[j]==n-1,"socket")
	await click("new:socket:1")
	check(g.r5.runes[j]==n and g.r5.sockets[1]==-1,"unsocket")
	await click("close")
	await open5("titan")
	for k in 6:
		await click("new:giant:"+str(k))
		await click("new:challenge")
		check(g.trial=="worldboss" and g.b.titan==k,"titan prep "+str(k))
		await click("start")
		await click("new:combat")
		await click("new:plate:1")
		check(g.b.plate_target==1,"armor target")
		await finish(true)
		await click("new:exit")
		check(g.page=="five_titan" and saved().realm.trophies[k]==1,"titan victory")
	await click("close")

func chores():
	g.r5.rep=100000
	g.r5.wins=500
	g.r5.daily=[1,30,0,0]
	g.r5.weekly=[8,300,0,0]
	await open5("guild")
	for j in 8:
		await click("new:rank")
		check(g.r5.guild==j+1,"guild rank")
	await click("new:quests")
	var gems=g.d.gems
	for j in 4:
		await click("new:errand:"+str(j))
		await click("new:errand:"+str(j))
	check(g.d.gems==gems+30,"quests only once")
	for i in 10:
		for j in 10:check(visible("new:badge:"+str(i*10+j)),"achievement "+str(i*10+j))
		await click("new:badgepage:1")
	await click("new:badge:0")
	await click("new:badge:0")
	check(g.r5.badges[0]==1 and g.d.gems==gems+32,"badge only once")
	await click("close")
	await click("close")

func defend():
	check(g.r5.raider==0 and visible("new:lands"),"raid alert")
	await click("new:lands")
	check(g.site5==0 and g.page=="five_lands","focus on raid")
	await click("new:march")
	await click("start")
	await finish(true)
	await click("new:exit")
	check(g.r5.raider==-1 and saved().realm.hold[0],"raid repelled")
	await click("close")
	await click("close")

func migration():
	var old=g.blank_profile()
	old.best=100
	old.wave=101
	old.complete=true
	var upgraded=g.validate(old)
	check(!upgraded.complete and upgraded.wave==101 and upgraded.realm.theo==101 and upgraded.prestige_ready,"v4 clear upgraded to v5")
	upgraded.realm.job=123
	upgraded.realm.city=[-6]
	upgraded.realm.talents=[-1,2,-1,0,1,7,9,10]
	upgraded.realm.nick="abcdefgh123456789012"
	upgraded=g.validate(upgraded)
	check(upgraded.realm.job==19 and upgraded.realm.city.size()==8 and upgraded.realm.talents.max()==1 and upgraded.realm.nick.length()<=16,"bounded realm fields")

func sandbox():
	await defaults()
	var before=snapshot()
	await click("v4:hall")
	await click("v4:sandbox")
	await click("v4:test")
	await click("new:realm")
	check(visible("new:stable") and !visible("new:guild") and !visible("new:capital"),"sandbox roster links")
	if visible("new:weather"):
		for i in 6:
			await click("new:weather")
			if g.r5.climate>=0:check(g.b.climate==g.r5.climate,"sandbox climate")
		for i in 3:
			await click("new:cycle")
			if g.r5.cycle:check(g.b.night==(g.r5.cycle==2),"sandbox night")
	await open5("elite")
	await click("new:hire:0")
	check(g.b.elite_survivors()[0]==1,"sandbox hire")
	await click("close")
	await click("close")
	await click("start")
	await click("v4:breach")
	check(g.page=="five_movie" and g.b.theo_saved and g.b.divine_used,"divine wall trigger")
	await click("new:skip")
	await click("v4:return")
	check(snapshot()==before and !g.trial and g.r5.crew[0]==0,"sandbox isolation")

func retry():
	await defaults()
	await open5("dungeon")
	await click("new:descent")
	await click("start")
	await finish(false)
	await click("retry")
	check(g.b.phase=="prep" and g.trial=="deep","dungeon retry")
	await click("new:exit")
	check(g.page=="five_dungeon" and saved().realm.dungeons==0 and g.d.wave==1,"dungeon withdrawn")
	await click("close")
	await click("close")
	g.r5.hold[0]=1
	g.r5.raider=0
	g.save_now()
	await click("start")
	await finish(true)
	check(g.r5.hold[0]==0 and saved().realm.raider==-1,"unanswered raid")

func campaign():
	g.d.wave=1000
	g.d.best=999
	g.d.endless=false
	g.fresh()
	g.save_now()
	await frame()
	await click("start")
	await finish(true)
	check(g.page=="won" and g.d.prestige_ready and g.d.complete and saved().prestige_ready,"prestige available")
	await click("v4:prestige")
	await click("v4:renew")
	check(g.d.prestige==1 and g.b.wave==1 and not g.d.complete,"prestige reset")
	await reload_profile()
	check(g.d.prestige==1 and g.r5.nick=="Sascha" and g.r5.trophies.count(1)==6 and g.r5.hold[0],"prestige retention")

func promo():
	var coins=g.b.gold
	var gems=g.d.gems
	await click("pause")
	await click("promo")
	check(g.gift_showing and is_instance_valid(g.gift_entry),"promo displayed")
	g.gift_entry.text="  theo2021  "
	g.gift_entry.text_submitted.emit(g.gift_entry.text)
	await frame()
	check(g.b.gold==coins+5000 and g.d.gems==gems+50 and saved().gift_theo_2021,"theo2021")
	g._close_gift(true)
	await reload_profile()
	await click("pause")
	await click("promo")
	check(g.try_gift("theo2021")=="used" and g.r5.nick=="Sascha" and g.r5.trophies.count(1)==6,"promo persisted with realm")
	g._close_gift(true)

func run_all():
	var scene=load("res://main.tscn")
	g=scene.instantiate()
	root.add_child(g)
	await frame()
	g.opts.fx=false
	g.opts.music=false
	g.opts.voice=false
	g.sound.config(g.opts)
	g.set_process(false)
	Engine.max_fps=0
	migration()
	await movie()
	await sandbox()
	await retry()
	await city()
	await lands()
	await dungeon()
	await chores()
	await defend()
	await campaign()
	await promo()
	print("V5 realm UI ",checks," checks, ",failures," failures. Art textures loaded ",g.pictures.size())
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)

