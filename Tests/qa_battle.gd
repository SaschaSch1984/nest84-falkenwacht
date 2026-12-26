extends SceneTree
# godot --headless --path game --script "$PWD/qa_battle.gd"
const Battle=preload("res://game/battle.gd")
var failures=0
var checks=0

func check(condition:bool,what:String):
	checks+=1
	if not condition:
		failures+=1
		printerr("FAIL ",what)

func field(cfg:Dictionary):
	var b=Battle.new()
	b.setup(cfg)
	return b

func last_stand_check(open:bool):
	var b=field({"wave":20,"sandbox":true,"fragile":true,"men":[[0,1.0,232,562],[3,1.0]],"hero":6})
	b.start()
	if open:
		b.order("gate")
	var boss=b.enemies[3]
	boss.pos=Vector2(350,562)
	boss.walk=true
	boss.attack=0.1
	b.burning=4.0
	b._fire_tick=0.5
	var victim=b.units[0]
	var hp=victim.hp
	var keep=b.keep
	var goal=Vector2(Battle.LINE,562)
	# Reverse iteration: a fireball breaks the wall. A concurrent missile
	# aimed at the keep and splash damage on the defender must be held back.
	b._shoot(boss.pos,null,"arrow",31,true,0.01,goal,true)
	b._shoot(boss.pos,null,"breath",31,true,0.01,goal,false)
	b.step(0.02)
	check(b.theo_saved and b.last_stand==10.0 and b.wall==0 and b.gate,"breach while gate open=%s"%open)
	check(b.keep==keep and victim.hp==hp and b.burning==0,"immediate splash blocked")
	check(b._missiles.size()==1 and b._missiles[0].time==0.01,"simultaneous projectile frozen")
	check(b.order("power",0)!="" and b.cool[0]==0.0,"Dackelblick not consumed")
	var start=b.t
	var boss_hp=boss.hp
	var arrivals=b.enemies.size()
	var freeze=true
	var positions={}
	for e in b.enemies:
		positions[e.id]=e.pos
	b._fortress(500,true,"breath",goal)
	b._damage(victim,500)
	for k in 100:
		b.step(0.1)
		for e in b.enemies:
			if not positions.has(e.id):positions[e.id]=e.home
			if e.walk or e.attack>0 or e.hidden or e.pos!=positions[e.id]:
				freeze=false
	check(freeze and positions.size()>arrivals,"all new and existing monsters kneel without moving")
	check(boss.hp<boss_hp,"allies attack")
	check(victim.hp==hp and b.keep==keep and b.burning==0,"no damage during protection")
	check(b.last_stand==0 and is_equal_approx(b.t-start,10.0),"exactly ten game seconds")
	check(b._missiles[0].time==0.01,"missile still frozen at endpoint")
	b.step(0.02)
	check(b.keep==keep-31,"projectile resumes after protection")
	check(b.order("power",0)=="" and b.gaze==5.0,"Dackelblick independent")
	b.step(5.0)
	check(b.order("power",1)=="" and b.wall>0,"guardians repaired wall")
	b._fortress(b.wall_max*4,false,"wall",goal)
	check(b.wall==0 and b.last_stand==0 and b.theo_saved,"no second trigger")
	var events=0
	for e in b.events:
		if e.type=="last_stand": events+=1
	check(events==1,"unique last stand event")
	b.setup({})
	check(not b.theo_saved and b.last_stand==0 and not b.sandbox and b.wall==1500,"new battle resets Theo")

func extra_triggers():
	for cause in ["fire","melee","manual","prior_gaze"]:
		var b=field({"sandbox":true,"wall":1,"men":[],"wave":15})
		b.start()
		match cause:
			"fire":
				b.burning=2
				b.step(0.03)
			"melee":
				var e=b.enemies[0]
				e.pos=Vector2(240,584)
				e.cd=0
				b.step(0.03)
			"manual","prior_gaze":
				if cause=="prior_gaze": b.order("power",0)
				b._fortress(b.wall_max*4,false,'wall',Vector2(225,562))
		check(b.last_stand==10.0,cause+" trigger")
		var pos=b.enemies[3].pos
		b.step(9.9999)
		check(b.last_stand>0 and b.enemies[3].pos==pos,cause+" lasts until 9.9999")
		b.step(0.0001)
		check(b.last_stand==0.0 and b.enemies[3].pos==pos,cause+" ends at 10")
		if cause=="prior_gaze":
			check(b.cool[0]==999 and b.gaze==0,"previous gaze retained")
		b.step(0.1)
		check(b.enemies[3].pos!=pos,cause+" boss resumes")

func modes():
	var b=field({"sandbox":true,"gold":0,"men":[]})
	for i in 10: check(b.order("buy",0)=="" and b.gold==0,"free sandbox recruit")
	check(b.order("buy",0)!="","sandbox type cap")
	for i in 9: b.order("buy",1)
	b.order("buy",2)
	check(b.units.size()==20 and b.order("buy",4)!="","sandbox total cap")
	b.setup({"gold":0,"men":[],"fragile":true})
	check(b.order("buy",0)!="" and b.wall==1500,"campaign paid recruits and intact wall")
	for i in Battle.FOE.size():
		b.setup({"wave":35,"foe":i,"sandbox":true,"men":[]})
		var good=not b.blood
		for e in b.enemies: good=good and e.kind==i
		for entry in b._queue: good=good and entry[1]==i
		check(good,"custom wave %d"%i)
	for boss in Battle.CHIEFS:
		var hp=0
		var dmg=0
		for d in 3:
			b.setup({"wave":7,"arena":boss,"difficulty":d,"men":[]})
			var proper=b.enemies[0].kind==boss and not b.blood and b._queue.is_empty()
			for e in b.enemies.slice(1):proper=proper and not e.boss
			check(proper and b.total==[3,5,8][d],"arena %d difficulty %d"%[boss,d])
			check(b.enemies[0].hp>hp and b.enemies[0].dmg>dmg,"difficulty scaling")
			hp=b.enemies[0].hp
			dmg=b.enemies[0].dmg
			b.start()
			for e in b.enemies:b._damage(e,1e9)
			b.step(0.01)
			check(b.phase=="win" and b.kills==b.total,"arena ends")
	b.setup({"prestige":11})
	check(b.prestige==10 and b.units[0].hp==540 and b.units[0].dmg==40,"prestige allies")
	check(b.enemies[0].hp==385 and b.enemies[0].dmg==56,"prestige enemies")

func hero_check():
	for h in 3:
		var regular=field({"hero":h,"wave":20})
		var legendary=field({"hero":h,"wave":20,"relics":[h==0,h==1,h==2]})
		for b in [regular,legendary]:
			b.start()
			b.units[0].hp=1
			b.order("power",1)
		match h:
			0:check(legendary.units.size()==regular.units.size()+2 and legendary.units[-1].kind==9,"Asgard +2 guardians")
			1:check(legendary._missiles.size()==2*regular._missiles.size(),"Yuna double daggers")
			2:
				check(legendary._missiles.size()==legendary.enemies.size() and regular._missiles.is_empty(),"Liora arrows")
				check(legendary.units[0].hp==190 and regular.units[0].hp==109,"Liora healing")

func terrain():
	var defaults=Battle.FORT_DEFAULT.duplicate()
	check(Battle.sanitize_fort(null)==defaults,"missing fort")
	var malformed=Battle.sanitize_fort([[9000,-10],[],false,Vector2(INF,0),"test"])
	check(malformed[0]==Vector2(850,420) and malformed.slice(1)==defaults.slice(1),"position bounds")
	var b=field({"men":[[0,1,519,569]],"fort":defaults})
	check(b.units[0].pos==Vector2(519,569),"legacy home unmodified")
	var anchors=[Vector2(510,450),Vector2(400,561),Vector2(359,499),Vector2(774,680),Vector2(774,558),Vector2(601,594)]
	var cfg={"fort":anchors,"tech":[0,1,1,1,1,1],"men":[[0,1,519,569]]}
	b.setup(cfg)
	check(b.units[0].pos==Vector2(625,601),"free custom formation")
	cfg.men=b.roster()
	b.setup(cfg)
	check(b.units[0].pos==Vector2(625,601),"formation does not drift")
	b.order("form",1)
	check(b.units[0].pos==Vector2(601,601),"shield wall follows line")
	b.start()
	b._artillery(2.0)
	var shots=0
	for e in b.events:
		if e.type=="shot":
			check(e.pos==anchors[shots]+Battle.MUZZLE[shots],"artillery muzzle %d"%shots)
			shots+=1
	check(shots==3,"all weapons present")
	var mob=b.enemies[3]
	mob.pos=Vector2(395,558)
	b._tricks(mob,0.02)
	check(not mob.pierced and mob.slow==0,"old trap position inert")
	mob.pos=Vector2(774,558)
	b._tricks(mob,0.02)
	check(mob.pierced and mob.slow>0 and mob.hp<mob.max_hp,"relocated traps work")
	var hp=mob.hp
	b._tricks(mob,0.02)
	check(hp==mob.hp,"stakes hit once")

func _initialize():
	last_stand_check(false)
	last_stand_check(true)
	extra_triggers()
	modes()
	hero_check()
	terrain()
	print("%d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
