extends SceneTree
# Run this script using Falkenwacht as --path to prepare the integration check.
const E=preload("res://game/empire.gd")
func _initialize():
	var regions=[]
	regions.resize(500)
	regions.fill(1)
	for i in range(415,500):regions[i]=0
	var p={"realm":{"hold":regions,"nick":"Sascha","xp":11640},"empire":{"equipped":0,"crafted":[{"name":"Himmelsfeuer"}],"metzger":1,"roses":7,"deed":2},"wall":678}
	print(E.passport(p))
	var response=OS.get_environment("HEIM_CODE")
	if response!="":
		var e={}
		if not E.visit(e,response) or e.gear!="Himmelsfeuer" or e.guest!="Sascha" or e.deed!=2:
			quit(3)
			return
		print("OK · Falkenwacht → Heimweg → Falkenwacht")
	quit()

