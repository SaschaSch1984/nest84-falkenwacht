extends SceneTree
# From v4. Always point the test at a disposable XDG_DATA_HOME.
# XDG_DATA_HOME="$(mktemp -d "$PWD/qa-ui.XXXXXX")" godot --headless --path game --script "$PWD/qa_ui4.gd"
# XDG_DATA_HOME="$(mktemp -d "$PWD/qa-ui.XXXXXX")" godot --headless --main-pack "$PWD/game.pck" --script "$PWD/qa_ui4.gd"
# The --main-pack argument can also point to a Windows EXE or Linux executable with an embedded PCK.
# For APK assets, create a ZIP with project.binary and the .godot directory at its root:
# out=$(mktemp -d "$PWD/qa-apk.XXXXXX")
# unzip -q Falkenwacht-4.0.apk 'assets/*' -d "$out"
# (cd "$out/assets" && zip -q -0 -r ../assetpack.zip . -x 'dexopt/*')
# XDG_DATA_HOME="$out" godot --headless --main-pack "$out/assetpack.zip" --script "$PWD/qa_ui4.gd"
# Main-pack tests use Godot desktop; they test bundled assets, not JS or Android integrations.
var g
var checks=0
var failures=0
const STAMP="ebaf015982178532ade1897c6f12c03e"
const GIFT={"ok":true,"id":STAMP,"gold":483,"gems":12}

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

func frame():
	g.queue_redraw()
	await process_frame
	await process_frame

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
			g.b._damage(e,1e9)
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

func gifts():
	print("Promo window, balances, receipts, old slot migration")
	check(visible("v4:hall") and visible("start"),"first HUD")
	await click("pause")
	await click("promo")
	check(g.gift_showing and is_instance_valid(g.gift_entry),"promo entry displayed")
	g.gift_entry.text="wrong"
	g._gift_submit()
	check(g.b.gold==350 and g.d.gems==5 and "ungültig" in g.gift_hint.text,"invalid code rejected")
	g.gift_entry.text=" THEO2021 "
	g.gift_entry.text_submitted.emit(g.gift_entry.text)
	await frame()
	check(g.d.gold==5350 and g.b.gold==5350 and g.d.gems==55 and saved().gift_theo_2021,"Theo amount and durable marker")
	check(g.try_gift("theo2021")=="used","duplicate Theo blocked")
	g._close_gift(true)
	await frame()
	check(g.receipt({"ok":true,"id":"bad","gold":7,"gems":1})=="wrong","invalid promo receipt refused")
	check(g.receipt(GIFT.duplicate())=="ok" and g.b.gold==5833 and g.d.gems==67,"new web award applied")
	await reload_profile()
	check(g.d.gift_theo_2021 and g.d.promo_ids==[STAMP] and g.receipt(GIFT.duplicate())=="used","both promo markers persist")
	var clean=g.d.duplicate(true)
	clean.erase("promo_ids")
	clean.erase("gift_theo_2021")
	g._take_save(clean)
	check(g.d.gift_theo_2021 and g.receipt(GIFT.duplicate())=="used" and saved().promo_ids==[STAMP],"slot retains both receipts on older import")
	g.close_page()
	var legacy=g.blank_profile()
	legacy.gift_theo_2021=true
	legacy.gold=5350
	legacy.gems=55
	g.write_disk(g.slpath(2),legacy)
	g.init_game()
	g.choose_slot(2)
	g.fresh()
	await frame()
	await click("pause")
	await click("promo")
	check(g.d.gift_theo_2021 and g.try_gift("theo2021")=="used" and g.d.promo_ids==[] and g.d.gold==5350,"3.0.1 marker migration")
	g._close_gift(true)
	g.choose_slot(1)
	g.fresh()
	await frame()

func hall():
	print("All hall cards, first locked items, child pages")
	await click("v4:hall")
	for p in ["hunt","relics","prestige","arena","fort","sandbox"]:
		check(g.page=="four_hall" and g.clickareas.size()>=7,"hall for "+p)
		await click("v4:"+p)
		check(g.page=="four_"+p,"visible "+p)
		match p:
			"hunt":check(visible("page:gear") and visible("v4:relics"),"hunt actions")
			"relics":
				for i in 3: check(visible("v4:attune:"+str(i)),"relic "+str(i))
				await click("v4:attune:1")
				check(g.d.attuned.count(true)==0,"locked relic stays inactive")
			"prestige":
				await click("v4:renew")
				check(g.d.prestige==0,"premature prestige refused")
			"arena":
				for i in 4: check(visible("v4:boss:"+str(i)),"boss "+str(i))
				for i in 3: check(visible("v4:rank:"+str(i)),"difficulty "+str(i))
				await click("v4:duel")
				check(g.trial=="","arena locked")
			"fort":
				for i in 6:check(visible("v4:object:"+str(i)),"editor "+str(i))
			"sandbox":
				for i in range(-1,22):check(visible("v4:foe:"+str(i)),"enemy card "+str(i))
				for i in [1,-1,10,-10,100,-100]:check(visible("v4:wave:"+str(i)),"wave delta "+str(i))
		await click("close")
	await click("close")

func fort():
	print("Editor anchors, save, reload, cancel, defaults")
	await click("v4:hall")
	await click("v4:fort")
	var plan=[]
	for k in 6:
		await click("v4:object:"+str(k))
		var pt=(g.Sim.FORT_MIN[k]+(g.Sim.FORT_MAX[k]-g.Sim.FORT_MIN[k])*.67).round()
		plan.append(pt)
		await click("v4:place",pt)
		check(g.draft[k]==pt,"editor anchor "+str(k))
	await click("v4:save")
	check(g.page=="four_hall" and g.b.fort==plan and saved().fort==g.pairs(plan),"fort applied to simulation and disk")
	await click("close")
	await reload_profile()
	check(g.b.fort==plan,"fort survived reload")
	await click("v4:hall")
	await click("v4:fort")
	await click("v4:defaults")
	check(g.draft==g.Sim.FORT_DEFAULT,"defaults preview")
	await click("close")
	check(g.b.fort==plan and saved().fort==g.pairs(plan),"cancel kept previous positions")
	await click("close")

func sandbox():
	print("Isolated sandbox, free shopping, editor, start, gate, Theo, retry, return")
	var original=snapshot()
	var before=g.d.duplicate(true)
	await click("v4:hall")
	await click("v4:sandbox")
	await click("v4:wave:10")
	await click("v4:foe:21")
	await click("v4:weak")
	await click("v4:test")
	check(g.trial=="sandbox" and g.b.sandbox and g.b.wave==11 and g.b.wall==1,"sandbox configuration")
	check(g.b.enemies[0].kind==21 and g.d.unlocked.count(true)==3,"chosen monster and all relics")
	var size=g.b.units.size()
	await click("buy:4")
	check(g.b.units.size()==size+1 and g.b.gold==999999,"free purchase")
	await click("v4:fort")
	await click("v4:defaults")
	await click("v4:save")
	check(g.b.fort==g.Sim.FORT_DEFAULT and g.page=="","temporary layout")
	await click("pause")
	check(not visible("promo") and not visible("page:profile") and visible("v4:return"),"no training slot edit or promo")
	await click("close")
	await click("start")
	await click("gate")
	await click("v4:breach")
	check(g.b.theo_saved and g.b.wall>0 and g.b.divine_used and g.b.last_stand>9.0 and g.b.keep==g.b.keep_max,"open-gate breach activates Theo")
	await click("new:skip")
	check(not visible("v4:breach") and g.b.cool[0]==0,"no second button, normal gaze ready")
	check(snapshot()==original and g.slot_data[0]==before,"no disk or slot leak")
	await click("v4:return")
	check(g.d==before and not g.trial and g.b.wave==before.wave and snapshot()==original,"return from fight restores campaign")
	await click("v4:test")
	await click("start")
	await finish(false)
	await click("retry")
	check(g.trial=="sandbox" and g.b.phase=="prep" and not g.b.theo_saved,"training retry")
	await click("start")
	await finish(true)
	check(visible("retry") and visible("v4:return") and snapshot()==original,"sandbox victory isolated")
	await click("v4:return")
	await click("close")
	await click("close")
	check(g.d==before and snapshot()==original,"training exit preserved original")

func arena():
	print("Arena defeat and retry, all four reward types, duplicate rewards")
	g.d.best=20
	g.fresh()
	g.save_now()
	await frame()
	var campaign=g.d.duplicate(true)
	await click("v4:hall")
	await click("v4:arena")
	for k in [0,1,2,3,3]:
		await click("v4:boss:"+str(k))
		await click("v4:rank:"+str(k%3))
		await click("v4:duel")
		check(g.trial=="arena" and g.b.arena==g.BOSSES[k] and g.b.difficulty==k%3,"arena configuration")
		await click("start")
		if k==0:
			await finish(false)
			check(saved().medals4[0]==0 and saved().unlocked.count(true)==0,"arena defeat no loot")
			await click("retry")
			check(g.trial=="arena" and g.b.phase=="prep","arena retry")
			await click("start")
		await finish(true)
		check(saved().medals4[k]==k%3+1,"arena medal immediately persisted")
		await click("v4:return")
		check(g.page=="four_arena" and g.d.men==campaign.men and g.d.gold==campaign.gold and g.d.wave==campaign.wave,"arena does not change troops, gold or wave")
		if k<3:
			check(g.d.attuned[k] and g.d.unlocked[k] and g.b.relics[k],"arena legendary "+str(k))
		else:
			check(g.d.gems==campaign.gems+25,"fourth arena +25 once")
	await click("close")
	await click("v4:relics")
	await click("v4:attune:0")
	check(not saved().attuned[0] and not g.b.relics[0],"unequip on disk and in battle")
	await click("v4:attune:0")
	await click("close")
	await click("close")
	await reload_profile()
	check(g.d.medals4==[1,2,3,1] and g.d.attuned.count(true)==3,"arena progress reload")

func campaign():
	print("Campaign defeat, retry, treasure, wave 1000 ending, prestige")
	var initial=snapshot()
	await click("start")
	await finish(false)
	await click("retry")
	check(g.b.phase=="prep" and g.d.wave==1 and snapshot()==initial,"campaign retry no leak")
	await click("start")
	await finish(true)
	check(g.d.finds==1 and not g.d.last_find.is_empty() and saved().finds==1,"first treasure")
	await click("next")
	check(g.d.wave==2 and g.b.wave==2,"advance")
	g.d.wave=1000
	g.d.best=999
	g.d.build[0]=1
	g.d.research[0]=1
	g.fresh()
	await frame()
	await click("start")
	await finish(true)
	check(g.page=="won" and g.d.prestige_ready and g.d.complete and saved().prestige_ready,"prestige available")
	await click("v4:prestige")
	await click("close")
	check(g.page=="won" and visible("next"),"victory screen reachable after closing prestige")
	var old=g.d.duplicate(true)
	await click("v4:prestige")
	await click("v4:renew")
	check(g.d.prestige==1 and g.b.prestige==1 and not g.d.prestige_ready and not g.d.complete and g.b.wave==1,"prestige resets campaign")
	check(g.d.gems==old.gems and g.d.level==old.level and g.d.build[0]==0 and g.d.research[0]==1 and g.d.gold==350,"prestige retention and resets")
	check(g.d.attuned==old.attuned and g.d.fort==old.fort and g.d.medals4==old.medals4,"prestige retains relics, fort, arena")
	await reload_profile()
	check(g.d.prestige==1 and not g.d.prestige_ready and saved().gift_theo_2021 and g.d.promo_ids==[STAMP] and g.receipt(GIFT)=="used","prestige and both receipts persisted")

func run_all():
	var scene=load("res://main.tscn")
	g=scene.instantiate()
	root.add_child(g)
	await frame()
	if not g.get("is_up") or not g.has_method("sandbox_page") or g.clickareas.is_empty():
		printerr("Failed to render v4 HUD")
		quit(2)
		return
	g.opts.fx=false
	g.opts.music=false
	g.opts.voice=false
	g.sound.config(g.opts)
	await gifts()
	await hall()
	await fort()
	await sandbox()
	await arena()
	await campaign()
	print("V4 UI ",checks," checks, ",failures," failures. Art textures loaded ",g.pictures.size())
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)
