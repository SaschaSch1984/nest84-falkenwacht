extends SceneTree
# godot --headless --path game --script "$PWD/qa_battle5.gd"
# Exercise the release battle code without reading/writing a normal save.
const Sim=preload("res://game/battle.gd")
const FULL=[true,true,true,true,true,true,true,true]
const LEGION=[2,2,2,2,2,2,2,2,2,2]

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
	return b
func has_event(b,type):
	return b.events.any(func(e):return e.type==type)

func basic():
	var b=sim()
	b.start()
	for action in ["combo","avatar","divine","armor"]:
		check(b.order(action)!="",action+" locked in unmodified legacy save")
	b.setup({"wave":500,"threat":100.0,"combo":1,"divine":true,"aptitude":2.5,"titan":1,"night":true,"elite":LEGION,"talents":FULL})
	check(b.units.size()==26 and b.roster().size()==6,"elite separate from roster")
	check(b.elite_survivors()==LEGION,"all elites deployed")
	b.setup({})
	check(b.titan==-1 and b.titan_max==0 and b.titan_damage==0 and b.plates==[0,0],"no titan data leak")
	check(b.talents.count(true)==0 and not b.divine and b.combo==-1 and b.avatar_art==-1,"no progression leak")
	check(not b.night and b.climate==0 and b.units.size()==6,"no weather/elite leak")
	var x=sim({"wave":500,"threat":100.0})
	var y=sim({"wave":100})
	check(x.enemies[3].hp==y.enemies[3].hp and x.enemies[3].dmg==y.enemies[3].dmg,"campaign threat scaling")
	check(x.wave==500 and x.total>y.total,"original wave counters and mob count")

func powers():
	for i in 6:
		var b=sim({"combo":i,"avatar_art":i,"aptitude":2.0,"wave":40})
		check(b.order("combo")!="" and b.order("avatar",i)!="","before battle")
		b.start()
		b.units[0].hp=11
		check(b.order("avatar",i)=="" and b.avatar_cd==14 and has_event(b,"avatar"),Sim.AVATAR_SKILLS[i])
		check(b.order("avatar",i)!="","single cooldown")
		check(b.order("combo")=="" and b.combo_used and has_event(b,"combo"),Sim.PAIRS[i])
		check(b.order("combo")!="","one per battle")
		match i:
			0:check(b.units.size()==9 and b._missiles.size()>0,"Shadows")
			1:check(b.units.size()==8 and b.units[0].hp>11 and b.safety>0,"Guardians")
			2:check(b.horn>0 and b._missiles.size()>8,"Moon")
			3:check(b.enemies[3].stun>=4 and b.units.size()==8,"Winter")
			4:check(b.units.size()==11 and b.units[0].hp>11,"Oskar")
			5:check(has_event(b,"heerbann") and b.units.size()==17,"Heerbann")
		b.step(14.01)
		check(b.avatar_cd<=0.01 and b.order("avatar",i)=="","recharged")
	var low=sim({"aptitude":1})
	var high=sim({"aptitude":6})
	for b in [low,high]:
		b.start()
		b.order("avatar",0,b.enemies[3].pos)
	check(low.enemies[3].hp>high.enemies[3].hp,"aptitude changes damage")

func theo():
	for trigger in ["wall","manual","fire","missile","prior"]:
		var b=sim({"divine":true,"talents":FULL,"wave":20,"wall":1})
		var e=b.enemies[3]
		b.units[0].hp=2
		b.start()
		if trigger=="prior":b.order("power",0)
		b._shoot(e.pos,null,"breath",9999,true,0.01,Sim.HOME)
		match trigger:
			"wall","prior":b._fortress(50,false,"wall",Sim.HOME)
			"manual":check(b.order("divine")=="","manual divine trigger")
			"fire":b.burning=4;b.step(0.02)
			"missile":b.step(0.02)
		check(b.divine_used and b.theo_saved and b.last_stand==10,trigger+" starts divine guard")
		check(b.wall>=300 and b.units[0].hp==b.units[0].max_hp and e.hp<e.max_hp,"divine healing and damage")
		check(b.order("divine")!="" and has_event(b,"divine"),"divine limited")
		b.step(10.0)
		check(b.last_stand==0 and b.safety>4.99 and b.wall>=300,"transition to invulnerable troops")
		check(not b._missiles.any(func(m):return m.enemy and m.dmg==9999),"hostile missile gone")
		b._damage(b.units[0],100000)
		check(b.units[0].hp>0,"invulnerability")
	var b=sim({"talents":FULL,"wave":5,"men":[[0,0.4]]})
	b.start()
	var initial=b.units[0].hp
	b.order("power",0)
	check(b.gaze==7.0 and b.enemies[3].stun==11.0,"boss duel and gaze")
	check(b.units[0].hp>initial and b.units.size()==2 and b.units[-1].has("converted"),"healing and sausage")
	b.coins=[Vector2(470,605)]
	var gold=b.gold
	b._fetch(0.1)
	check(b.coins.is_empty() and b.gold==gold+5,"scent and fetch")
	var half=sim({"wave":1,"talents":FULL,"tech":[0,1,1,1,1,1]})
	var base=sim({"wave":1,"tech":[0,1,1,1,1,1]})
	for x in [base,half]:x._artillery(2)
	check(half._missiles[0].dmg>base._missiles[0].dmg,"stronger defense")

func sky():
	var b=sim({"climate":-1})
	b.start()
	b.t=24.99
	b.step(0.025)
	check(b.night and b.climate!=0 and has_event(b,"climate"),"dynamic weather")
	for i in 5:
		b=sim({"climate":i,"men":[[3,1]],"wave":1})
		b.start()
		var e=b.enemies[0]
		var hp=e.hp
		b._damage(e,100,"fire")
		check(e.hp==hp-(65 if i in [1,4] else 100),"fire reduced")
		e.pos=Vector2(910,520)
		b._move(e,e.pos+Vector2(300,0),100,1)
		check(absf(e.pos.x-(986 if i==2 else 1010))<0.01,"snow")
		for a in b.enemies:a.pos=Vector2(1030,550)
		b.units[0].cd=0
		b._act(b.units[0],0.033)
		check(b._missiles.is_empty()==(i==3),"fog")
		b.t=3.79
		b.step(0.04)
		check(has_event(b,"bolt5")== (i==4),"lightning")

func titan():
	for i in 6:
		var prev=0
		for mode in 3:
			var b=sim({"wave":21,"titan":i,"difficulty":mode,"talents":FULL})
			var e=b.enemies[0]
			check(b.titan==i and e.titan==i and e.boss and not b.blood,"titan selected")
			check(e.hp>prev and b.total==[3,5,8][mode],"difficulty")
			prev=e.hp
			b.start()
			check(b.order("armor",1)=="" and b.focus==e.id,"plate targeting")
			var delay=e.special
			var damage=e.dmg
			b._damage(e,b.plate_max[1])
			check(e.hp==b.titan_max and b.plates[1]==0 and b.plate_target==0 and e.special>delay,"broken seal")
			check(b.order("armor",1)!="" and b.order("armor",0)=="","automatic retarget")
			b._damage(e,b.plate_max[0])
			check(b.plates[0]==0 and e.dmg<damage,"broken weapon")
			for stage in 3:
				check(e.stage==stage,"boss stage")
				b._titan_rite(e)
				b._damage(e,1e8)
			check(e.hp==0 and b.titan_hp==0 and b.titan_damage>=b.titan_max+b.plate_max[0]+b.plate_max[1],"all phase hits counted")
			if i==3:check(b._queue.size()>20,"spiderlings")
			b.step(2.4)
			for a in b.enemies:b._damage(a,1e8)
			b.step(0.04)
			check(b.phase=="win" and b.kills==b.total,"remaining adds cleared")
		var real=sim({"wave":10,"titan":i,"build":[3,3,3,3,0,0,0,0,0],"elite":LEGION,"combo":i,"aptitude":2.5,"level":30,"divine":true})
		real.start()
		real.order("armor",1)
		real.order("combo")
		real.order("power",1)
		for j in 35:
			if j==7:real.order("power",0)
			if real.avatar_cd<=0:real.order("avatar",0)
			real.step(1)
			if real.phase!="fight":break
		check(real.phase=="win","normal combat "+Sim.TITANS[i])

func companies():
	var b=sim({"wave":35,"men":[],"elite":LEGION,"veterans":[5,5,5,5,5,5,5,5,5,5]})
	b.start()
	check(b.units.size()==20 and b.roster().is_empty(),"20 elites are bonus troops")
	check(b.units[0].hp>Sim.CHAMPION[0][0],"veteran bonus")
	for k in 10:
		var ally=b.units[2*k]
		check(ally.elite==k and ally.veteran==5,"elite mapping")
		var e=b.enemies[3]
		ally.pos=e.pos-Vector2(15,0)
		ally.special=0.1
		b._bones.append(e.pos)
		b._champion_skill(ally,0.2)
		b._strike(ally,e,e.pos)
		check(ally.cd>0,Sim.ELITE[k])
		b._damage(ally,999999)
		check(b.elite_survivors()[k]==1,"deaths reflected")
	b.step(3.0)
	check(b.roster().is_empty(),"temporary summons never persist as garrison")

func visuals():
	var stage=Stage.new()
	root.add_child(stage)
	stage.brushes()
	stage.sound=Mute.new()
	stage.d=stage.blank_profile()
	stage.d.tech=[2,2,2,2,2,2]
	for i in 10:
		var b=stage.b
		stage.opts.detail=i%3
		b.setup({"titan":i%6,"climate":i%5,"night":i%2==1,"wave":35,"divine":true,"tech":[2,2,2,2,2,2],"elite":LEGION,"combo":i%6,"aptitude":2.0,"avatar_art":i})
		b.start()
		b.order("combo")
		b.order("avatar",i%6)
		b._damage(b.enemies[0],b.plates[0])
		b._titan_rite(b.enemies[0])
		stage.handle_fx(b.events)
		stage.tick_effects(0.13,0.13)
		stage.queue_redraw()
		await process_frame
		await process_frame
		b.events.clear()
		if i<4:
			b._fortress(999999,false,"wall",Sim.HOME)
			check(has_event(b,"tower_fall"),"tower collapse")
		else:
			b.order("divine")
		b.step(0.62)
		stage.handle_fx(b.events)
		stage.tick_effects(0.23,0.23)
		stage.queue_redraw()
		await process_frame
		await process_frame
		stage.clear_art()
	for key in ["e5_","t5_"]:
		for k in (10 if key=="e5_" else 6):
			check(stage.pictures.has(key+str(k)),"texture "+key+str(k))
	check(stage.frames>=20,"field drew with special effects")
	stage.queue_free()
	await process_frame

func run_checks():
	basic()
	powers()
	theo()
	sky()
	titan()
	companies()
	await visuals()
	print("V5 battle · %d checks, %d failures"%[checks,failures])
	quit(1 if failures>0 else 0)
func _initialize():
	call_deferred("run_checks")
