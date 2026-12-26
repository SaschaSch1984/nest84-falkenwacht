extends SceneTree
var g
var missed=0
var checks=0
func _initialize():
	call_deferred("run")
func ck(ok,label):
	checks+=1
	if not ok:
		missed+=1
		printerr("TEST FAIL ",label)
func reach(where):
	g.show_screen("")
	g.walk_to(where)
	for i in 300:
		g._process(.05)
		if g.a.distance_to(g.target(where))<1.78 and g.near==where:break
	ck(g.near==where,"travel to "+where+", got "+g.near)
	g.interact()
	ck(g.menu=="dialog","dialog "+where)
func run():
	if OS.get_environment("XDG_DATA_HOME")=="" or FileAccess.file_exists("user://heimweg_03_1.sav"):
		quit(2)
		return
	g=load("res://main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.set_process(false)
	g.new_name="Sascha"
	await g.begin(0)
	await process_frame
	ck(g.room=="wacht" and g.menu=="dialog","arrival")
	ck(not g.theo.visible and not g.npcs.fwTheo.ob.visible,"Theo hidden")
	var r=g.travel
	var data={"name":"Sascha","wall":678,"roses":7,"places":415,"weapon":"Himmelsfeuer","lv":195,"deed":2,"theo":1}
	var code="ROSE6-"+Marshalls.raw_to_base64(JSON.stringify(data).to_utf8_buffer())
	if OS.get_environment("TRAVELCODE"):code=OS.get_environment("TRAVELCODE")
	g.story.act("fw:panel")
	await process_frame
	await process_frame
	ck(g.menu=="passport" and r.field.visible,"code input")
	r.field.text="ROSE6-aaaa"
	r.act("read")
	ck(not r.state.imported,"bad input rejected")
	r.field.text=code
	r.act("read")
	await process_frame
	ck(r.state.imported,"import")
	ck(r.state.wall==678 and g.room=="wacht","wall entered")
	g.hud.action("back")
	reach("fwCaptain")
	g.story.act("fw:help")
	ck(r.state.trail==1 and r.state.path==2,"hero choices")
	reach("fwKitchen")
	g.story.act("fw:lure")
	ck(r.state.trail==2 and g.npcs.fwTheo.ob.visible,"Theo encountered")
	reach("fwTheo")
	g.story.act("fw:found")
	g.story.act("close")
	ck(g.theo.visible and not g.npcs.fwTheo.ob.visible and r.state.trail==3,"Theo recruited")
	reach("fwForge")
	g.story.act("fw:forge")
	ck(g.s.worn.weapon==r.blade and g.inv.label(r.blade)=="Himmelsfeuer","blade equipped")
	ck(g.inv.total.attack>=18,"attack bonus")
	g.hud.action("fw:panel")
	g.hud.action("fw:write")
	var code2=r.field.text
	var info=JSON.parse_string(Marshalls.base64_to_raw(code2.substr(6)).get_string_from_utf8())
	print("Travel ",code2)
	ck(code2.begins_with("HEIM6-") and info.weapon=="Himmelsfeuer" and info.name=="Sascha" and info.deed==2,"return")
	g.show_screen("")
	g.to_title()
	await g.begin(-1)
	ck(g.room=="wacht" and g.theo.visible and g.inv.label(g.s.worn.weapon)=="Himmelsfeuer","load")
	g.travel.act("return")
	ck(g.room=="" and g.menu=="dialog","new world")
	g.story.act("close")
	g.hud.action("fw:panel")
	g.hud.action("fw:trip")
	ck(g.room=="wacht" and g.menu=="" and g.theo.visible,"visit")
	g.leave()
	g.save_game()
	ck(g.read_slot().wacht.trail==3,"kept Theo")
	print("Portal ",checks," checks, ",missed," failures")
	g.queue_free()
	await process_frame
	await process_frame
	quit(1 if missed else 0)

