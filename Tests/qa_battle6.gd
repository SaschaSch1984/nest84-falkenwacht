extends SceneTree
# Run from the archive root on Linux after importing the game once.
# XDG_DATA_HOME="$(mktemp -d "$PWD/qa-battle.XXXX")" godot --headless --path game --script "$PWD/qa_battle6.gd"
const Sim=preload("res://game/battle.gd")
class Mute extends RefCounted:
	func play(_s):pass
	func say(_h,_s):pass
class Stage extends "res://game/field.gd":
	var frames=0
	func _draw():
		field()
		frames+=1

var checks=0
var failures=0
func check(x,msg):
	checks+=1
	if not x:
		printerr("FAIL ",msg)
		failures+=1

func sim(cfg={}):
	var b=Sim.new()
	b.setup(cfg)
	b.start()
	return b
func has_event(b,type):
	return b.events.any(func(e):return e.type==type)
func play_butcher():
	for difficulty in [0,1,2]:
		var b=sim({"wave":6,"threat":3,"butcher6":true,"duel6":true,"difficulty":difficulty})
		check(b.titan==6 and b.enemies[0].titan==6 and b.roses6==8,"Metzger der Verdammnis")
		check(b.dog6==250 and b.units.size()==12 and b.night,"Wurstheim")
		var boss=b.enemies[0]
		for sec in 95:
			if sec==2:b.order("dog6",3)
			if sec==6:b.order("rally6",0)
			if sec==9:b.order("dog6",5)
			if sec==12:b.order("rally6",2)
			if sec==16:b.order("rally6",1)
			if sec==18:b.order("dog6",4)
			if sec==20:b.order("power",1)
			if sec==24:b.order("dog6",0)
			b.events.clear()
			b.step(1)
			if b.phase!="fight":break
		print("Metzger ",difficulty," ",b.phase," ",b.t," s, HP ",b.titan_hp,"/ ",b.titan_max)
		check(b.phase=="win" and boss.stage==2 and b.titan_hp==0,"Butcher full duel "+str(difficulty))
		check(b.roster().size()<=6,"honor guard and horde units temporary")
	var b=sim({"wave":6,"threat":3,"butcher6":true})
	var boss=b.enemies[0]
	for phase in 3:
		b.events.clear()
		b._titan_rite(boss)
		check(has_event(b,"text"),"phase ability")
		b._damage(boss,999999)
		check(boss.stage==mini(2,phase+1),"plate cannot skip phase")
	check(boss.hp<=0 and b.plates==[0,0],"the butcher falls")
	b.setup({})
	check(!b.butcher6 and !b.reverse6 and !b.siege6 and !b.storm_t6 and b.dog6==1,"clean reset")
func lines():
	var b=sim({"siege6":true})
	check(b.layer6==0 and b.front6==300,"outpost")
	b._fortress(300,false,"hit",Sim.HOME)
	check(b.layer6==1 and b.front6==b.wall_max,"city wall")
	b._fortress(2000,false,"hit",Sim.HOME)
	check(b.layer6==2 and b.last_stand==10.0 and b.front6==345,"city fallback")
	b._fortress(99999,false,"hit",Sim.HOME)
	check(b.layer6==2 and b.front6==345,"Theo protects town")
	b.last_stand=0
	b._fortress(345,false,"hit",Sim.HOME)
	check(b.layer6==3 and b.keep==930 and b.front6==651,"castle")
	b._fortress(9000,false,"hit",Sim.HOME)
	check(b.layer6==4 and b.front6==279 and b.keep==279,"guild house")
	b._fortress(2000,false,"hit",Sim.HOME)
	b.step(0.1)
	check(b.phase=="loss" and b.front6==0,"last stand")
	check(b.events.filter(func(e):return e.type=="line6").size()==4,"all four transitions")
	var c=sim({"siege6":true,"wave":10,"divine":true})
	c._fortress(9999,false,"fire",Sim.HOME)
	check(c.wall==300 and c.layer6==1 and c.theo_saved,"divine intervention")
	c.step(10.1)
	check(c.phase=="fight" and c.wall>0 and !c.last_stand,"retained defenses")
	var v=sim({"wave":14,"nemesis6":3,"squad6":3,"siege6":true})
	check(v.enemies.filter(func(e):return e.has("nemesis6")).size()==1,"general")
	check(v.enemies.filter(func(e):return e.has("escort6")).size()==3,"retinue")
	check(v.units.filter(func(e):return e.has("converted")).size()==3 and v.roster().size()==6,"tamed monsters")
	check(v.hazard6==5 and v.blood,"blood moon invasion")
func powers():
	for key in 6:
		var b=sim({"dog6":Sim.UNLOCK6[key],"wave":5,"threat":2})
		var denied=sim({"dog6":Sim.UNLOCK6[key]-1})
		var enemy=b.enemies[0]
		b.coins=[Sim.HOME,Sim.HOME]
		check(denied.order("dog6",key)!="","power gated")
		check(b.order("dog6",key)=="" and b.dog_cd6[key]>0 and has_event(b,"imperial6"),"new power "+str(key))
		check(b.order("dog6",key)!="","power cooldown")
		match key:
			0:
				check(b.away6>0,"summon departure")
				b.step(2.5)
				check(b.away6<=0 and b.units.size()==9,"reinforcements")
			1:check(b.gold==354 and b.coins.is_empty(),"vacuum")
			2:
				var pos=enemy.pos
				b.step(1.0)
				check(b.wave6>0 and b.sleeping and enemy.pos==pos,"nap")
			3:check(b.units.size()==13 and b.enemies[3].hp>0,"defection")
			4:check(enemy.hp<enemy.max_hp and enemy.stun>0,"bell")
			5:check(b.horn==8 and enemy.hp<enemy.max_hp,"emergency")
	for key in 3:
		var b=sim({"roses6":key+1,"wave":18,"threat":4})
		check(b.order("rally6",key)=="" and b.order("rally6",key)!="","rally cooldown "+str(key))
		check(b.rally_cd6[key]>0 and has_event(b,"rally6"),"rally event")
		b.step(0.3)
		check(b.units.size()==[9,6,11][key],"rally units")
		if key==0:
			b.step(4)
			check(b.kills>0,"cavalry charge")
		if key==1:check(b.horn>0,"pipe morale")
		if key==2:check(b._army>0,"ghoul attack")
func seasons():
	for season in 4:
		for hazard in 6:
			var b=sim({"wave":20,"threat":1,"siege6":true,"hazard6":hazard,"season6":season,"tech":[2,1,1,1,1,1]})
			var initial=b.total
			b.step(7.5)
			check(b.season6==season and b.hazard6==hazard,"season")
			check(has_event(b,"hazard6")==bool(hazard) and bool(b.storm_t6)==bool(hazard),"event")
			if hazard==5:check(b.total>initial,"invasion")
			if hazard==3:check(b.front6<b.front_max6,"quake damage")
			b.step(7.1)
			check(b.storm_t6<=0,"weather clears")
func reverse():
	for key in 4:
		var b=sim({"reverse6":true,"wave":382,"tech":[4,4,4,4,4,4],"elite":[1,1,1,1,1,1,1,1,1,1],"divine":true})
		check(b.reverse6 and b.units.size()==5 and !b.theo_saved,"fixed scenario")
		check(b.order("power",1)!="" and b.order("reserve")!="" and b.order("dog6")!="","orders blocked")
		for sec in 92:
			if b.essence6>=Sim.COST6[key]:
				var before=b.enemies.size()
				check(b.order("horde6",key)=="" and b.enemies.size()==before+Sim.HORDES6[key].size(),"summoned")
				check(b.essence6>=0 and b.essence6<=100,"essence")
			b.events.clear()
			b.step(1)
			if b.phase!="fight":break
		print("Reverse ",key," ",b.phase," ",b.t," s, front ",b.layer6," wall ",b.wall," keep ",b.keep)
		if key==2:check(b.phase=="win" and b.keep==0,"ram breaks guild house")
	var passive=sim({"reverse6":true})
	passive.step(91)
	check(passive.phase=="loss" and passive.keep>0,"no defense victory for passive monster king")
func show_field(stage):
	stage.handle_fx(stage.b.events)
	stage.b.events.clear()
	stage.tick_effects(0.13,0.13)
	stage.queue_redraw()
	await process_frame
	await process_frame

func visuals():
	var stage=Stage.new()
	root.add_child(stage)
	stage.brushes()
	stage.sound=Mute.new()
	stage.d=stage.blank_profile()
	stage.d.tech=[2,2,2,2,2,2]
	for mode in 12:
		var b=stage.b
		stage.opts.detail=(mode+1+int(mode/6.0))%3
		var conf={"siege6":true,"season6":mode%4,"hazard6":mode%6,"wave":7,"threat":3,"dog6":250,"roses6":8,"squad6":3,"nemesis6":3,"tech":[2,2,2,2,2,2],"avatar_art":2,"aptitude":2.5,"duel6":true}
		if mode in [0,5,11]:conf.butcher6=true
		if mode==9:conf.reverse6=true
		if mode==3:conf.sea6=true
		b.setup(conf)
		b.start()
		stage.zoom=1.5 if mode%2==1 else 1.0
		await show_field(stage)
		if b.reverse6:
			b.order("horde6",0)
		else:
			if b.butcher6:b._titan_rite(b.enemies[0])
			b.order("dog6",mode%6)
			b.order("rally6",mode%3)
		b.step(0.3)
		await show_field(stage)
		b.step(7.5)
		await show_field(stage)
		for j in 4:
			b.last_stand=0.0
			b.wave6=0.0
			b._fortress(maxi(b.front6,1),false,"hit",Sim.HOME)
			await show_field(stage)
		stage.clear_art()
	for key in ["butcher","wurstheim","ruin6","cavalry6","dog4","u2","ghoul","rose"]:
		check(key in stage.pictures,"Texture "+key)
	check(stage.frames>=80,"field animation samples")
	stage.queue_free()
	await process_frame
func generals():
	var e=Sim.IMPERIAL6.blank()
	var a=Sim.IMPERIAL6.fighter(1,0)
	var c=Sim.IMPERIAL6.fighter(2,1)
	a.friend=c.id
	c.rival=a.id
	a.rank=4
	a.kit=3
	e.speaker=2
	e.line=[a,c]
	e.mark=Sim.IMPERIAL6.name_of(c)
	e.beasts=[0,0,3]
	e.genes=[0,0,3]
	var b=Sim.new()
	b.setup({"empire":e,"siege6":true,"sea6":true,"nemesis6":2,"squad6":1,"wave":6})
	b.units[0].veteran6=a.id
	b.units[3].veteran6=c.id
	b.start()
	var captain=b.enemies.filter(func(m):return m.has("nemesis6"))[0]
	check(captain.name6==Sim.IMPERIAL6.FOES[e.speaker],"revenge name")
	check(b.units[0].rank6==4 and b.units[0].kit6==3,"captain stats")
	check(b._seek(captain).id==b.units[3].id,"nemesis hunts specific rival")
	check(b.units[3].rival6==b.units[0].id and b.units[0].friend6==b.units[3].id,"squad relationships")
	check(b.units.filter(func(m):return m.get("drake6",false) and m.mutation6==3).size()==3,"dragon wing")
	b.step(6.7)
	check(has_event(b,"pirate6"),"broadside")
func run_all():
	play_butcher()
	generals()
	lines()
	powers()
	seasons()
	reverse()
	await visuals()
	print("V6 battle · %d checks, %d failures"%[checks,failures])
	quit(1 if failures>0 else 0)
func _initialize():
	call_deferred("run_all")

