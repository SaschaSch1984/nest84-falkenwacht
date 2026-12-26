extends RefCounted
## Deterministic field simulation. All times are in game seconds.
## Rendering, save profiles, city income and rewards live outside this class.

const COST = [40,55,95,75,120,85,25]
const CAP = [10,9,5,4,4,4,7]
const COOLDOWN = [999,999,23,18,14,16,25]
const LINE = 225.0
const CITADEL = 45.0
const HOME = Vector2(198,605)
# Terrain anchors: tower, ballista, catapult, moat, stakes and defense line.
const FORT_DEFAULT = [Vector2(413,487),Vector2(292,499),Vector2(94,637),Vector2(403,678),Vector2(437,579),Vector2(495,562)]
const FORT_MIN = [Vector2(100,420),Vector2(100,450),Vector2(65,460),Vector2(340,570),Vector2(350,500),Vector2(380,500)]
const FORT_MAX = [Vector2(850,640),Vector2(900,665),Vector2(800,670),Vector2(1050,695),Vector2(1080,636),Vector2(820,625)]
const MUZZLE = [Vector2(-27,-159),Vector2(9,-69),Vector2(43,-106)]
const ENTOURAGE = {5:[0,1,3],12:[13,13,2],14:[6,11,4],21:[19,20,4]}
const LOW = 458.0
const HIGH = 670.0
const Y = [490,562,635]
const RANKS = [[580,535,494],[437,390,362],[682,712,639],[204,259,315,373],[303,283,242],[301,255,255],[493,540,470]]
# Health, attack, interval, speed, reach. Order follows the field guide.
const ALLY = [
	[270,20,1.04,109,76],[174,30,1.23,99,137],[341,41,1.12,211,100],
	[1,24,1.4,0,970],[118,45,2.1,83,488],[157,33,1.9,106,354],[113,12,1.09,108,76],
	[219,32,0.87,165,76],[255,58,1.79,94,519],[544,37,1.21,100,92]]
const FOE = [
	[110,20,1.31,74,72],[78,13,0.86,125,70],[89,19,1.83,65,363],
	[335,54,1.91,53,104],[133,31,2.21,58,326],[1010,67,1.72,57,127],
	[94,16,1.6,107,82],[298,33,1.63,57,87],[188,27,2.1,54,349],
	[512,156,2.33,62,107],[121,17,1.3,96,79],[330,40,2.26,78,259],
	[1410,84,1.86,61,125],[82,18,1.23,81,73],[1220,74,2.2,68,295],
	[637,98,2.26,49,111],[138,48,1.5,102,79],[151,60,1.52,88,81],
	[151,29,1.9,62,373],[129,43,1.21,109,69],[532,72,2.26,42,126],[1650,93,1.84,72,124]]
const CHIEFS = [5,12,14,21]
const NAMES = ["Kuno","Mats","Hannes","Birk","Herr Oskar"]
const INTRO = [
	Vector2(1045,486),Vector2(986,602),Vector2(1118,654),Vector2(1270,557),
	Vector2(1414,482),Vector2(1428,622),Vector2(1193,472),Vector2(1521,560)]

var phase = "prep"
var wave = 1
var blood = false
var t = 0.0
var wall = 1500
var wall_max = 1500
var keep = 930
var keep_max = 930
var gold = 0
var kills = 0
var remaining = 0
var total = 0
var units = []
var enemies = []
var theo = HOME
var sleeping = false
var gaze = 0.0
var last_stand = 0.0
var theo_saved = false
var sandbox = false
var arena = -1
var foe = -1
var difficulty = 1
var prestige = 0
var relics = [false,false,false]
var fort = FORT_DEFAULT.duplicate()
var _custom_line = false
var cool = []
var focus = 0
var gate = false
var formation = 0
var reserve = 0
var coins = []
var burning = 0.0
var events = []
var hero = 0
var level = 1
var heroic = 1
var horn = 0.0
var max_units = 20

var _rng = RandomNumberGenerator.new()
var _next_id = 0
var _queue = []
var _index = {}
var _missiles = []
var _fallen = []
var _bones = []
var _build = []
var _tech = []
var _tiers = []
var _study = []
var _skill = []
var _atk = 1.0
var _magic = 1.0
var _life = 1.0
var _spell = 1.0
var _foe_hp = 1.0
var _foe_atk = 1.0
var _fire_tick = 0.0
var _gate_timer = 0.0
var _space_timer = 0.0
var _siege = []
var _idle = 0.0
var _army = 0.0
var _march = 0.0
var _rush = false

# 5.0. Elite troops are attached to a company, separate from ordinary
# garrison recruitment. Their count and veteran levels live in the campaign.
const ELITE = ["Paladin","Assassine","Berserker","Zwergenkanonier","Drachenreiter","Kampfmagier","Nekromant","Kriegselefant","Wächterrüstung","Greifenreiter"]
const TITANS = ["Dreiköpfiger Höllenhund","Uralter Knochendrache","Wandelnde Bergfestung","Spinnenkönigin","Gefallener Erzengel","König der Finsternis","Metzger der Verdammnis"]
const PAIRS = ["Tanz der Schatten","Regen der schwarzen Rosen","Blutiger Vollmond","Ewiger Winter","Die letzte Einladung","Schwarzer Heerbann"]
const SKY = ["Klar","Regen","Schnee","Nebel","Gewitter"]
const WEATHER_EFFECT = ["Klare Sicht","Feuer −35 %","Bodentempo −24 %","Reichweite −32 %","Blitze treffen die Horde"]
const CHAMPION_BASE = [0,7,0,4,2,4,8,2,9,2]
# HP, damage, seconds between strikes, movement speed, attack range
const CHAMPION = [
	[485,41,1.23,109,91],[219,53,0.73,198,85],[345,67,1.03,161,103],
	[276,133,2.77,70,798],[332,62,1.65,186,310],[201,64,1.74,97,451],
	[258,52,1.81,91,468],[764,87,1.95,107,117],[669,45,1.23,92,115],[312,49,0.96,231,96]]
const TITAN_BASE = [1,11,15,10,6,21,21]
const RETINUE = [[1,1,0],[13,13,6],[9,17,0],[10,10,10],[6,4,2],[13,19,20],[1,17,3]]
# HP, damage, rate, speed, reach, phase special interval
const GIANT = [[2270,74,1.38,88,103,7.1],[2710,93,1.89,67,339,7.0],[3510,104,2.36,44,174,9.0],[2960,77,1.72,74,122,6.6],[3420,96,1.76,71,344,6.5],[3920,108,1.68,65,136,6.0],[4050,84,1.71,68,124,5.6]]
var titan = -1
var titan_damage = 0
var titan_hp = 0
var titan_max = 0
var plates = [0,0]
var plate_max = [0,0]
var plate_target = 0
var climate = 0
var night = false
var combo = -1
var combo_used = false
var divine = false
var divine_used = false
var talents = [false,false,false,false,false,false,false,false]
var safety = 0.0
var _threat = 1.0
var _cycle = false
var _next_sky = 25.0
var _next_strike = 3.8
var _titan_id = 0

func _fifth_setup(cfg:Dictionary):
	titan=clampi(int(cfg.get("titan",-1)),-1,5)
	if titan>=0:
		arena=-1
		foe=-1
	titan_damage=0
	titan_hp=0
	titan_max=0
	_titan_id=0
	plates=[0,0]
	plate_max=[0,0]
	plate_target=0
	climate=clampi(int(cfg.get("climate",0)),-1,4)
	_cycle=climate<0
	if _cycle:
		climate=[0,0,1,0,2,3,4][(wave-1)%7]
	night=bool(cfg.get("night",false))
	_next_strike=3.8
	_next_sky=25.0
	avatar_cd=0.0
	_aptitude=clampf(float(cfg.get("aptitude",0.0)),0.0,6.0)
	avatar_art=clampi(int(cfg.get("avatar_art",0)),0,9) if _aptitude>0 else -1
	combo=clampi(int(cfg.get("combo",-1)),-1,5)
	combo_used=false
	divine=bool(cfg.get("divine",false))
	divine_used=false
	safety=0.0
	var skills=cfg.get("talents",[])
	for j in 8:
		talents[j]=skills is Array and j<skills.size() and bool(skills[j])
	_threat=clampf(float(cfg.get("threat",wave)),1.0,50000.0)

func elite_survivors()->Array:
	var survivors=[0,0,0,0,0,0,0,0,0,0]
	for u in units:
		if u.has("elite") and u.hp>0:
			survivors[u.elite]+=1
	return survivors

func _deploy_elite(cfg:Dictionary):
	var count=cfg.get("elite",[])
	var rank=cfg.get("veterans",[])
	if not count is Array:
		return
	for k in mini(count.size(),10):
		var lv=clampi(int(rank[k]),0,99) if rank is Array and k<rank.size() else 0
		for j in clampi(int(count[k]),0,2):
			var kind=CHAMPION_BASE[k]
			var data=CHAMPION[k]
			var x=[510,627,587,282,449,395,349,550,476,652][k]
			var y=Y[(k+j)%3]+12*(j*2-1)
			var u=_ally(kind,Vector2(x-43*j,y),true)
			u.elite=k
			u.veteran=lv
			u.ranged=k in [3,4,5,6]
			u.air=k in [4,9]
			# Inherit equipment, research, buildings and prestige from the
			# same family of troops without consuming a normal garrison slot.
			u.max_hp=maxi(1,roundi(data[0]*float(u.max_hp)/ALLY[kind][0]*(1.0+lv*0.024)))
			u.hp=u.max_hp
			u.dmg=maxi(1,roundi(data[1]*float(u.dmg)/ALLY[kind][1]*(1.0+lv*0.024)))
			u.rate=data[2]
			u.speed=data[3]
			u.reach=data[4]
			u.special=3.3+k*0.13
			u.tier=0
			u.pos=_post(u)

func _titan_plan():
	_foe_hp*=[0.78,1.0,1.52][difficulty]
	_foe_atk*=[0.78,1.0,1.31][difficulty]
	var u=_monster(TITAN_BASE[titan],INTRO[3])
	var stats=GIANT[titan]
	_titan_id=u.id
	u.titan=titan
	u.boss=true
	u.air=titan in [1,4]
	u.ranged=titan in [1,4]
	u.mutant=false
	titan_max=maxi(1,roundi(stats[0]*_foe_hp))
	titan_hp=titan_max
	u.max_hp=titan_max
	u.hp=titan_hp
	plate_max=[ceili(titan_max*0.18),ceili(titan_max*0.14)]
	plates=plate_max.duplicate()
	u.dmg=roundi(stats[1]*_foe_atk)
	u.rate=stats[2]
	u.speed=stats[3]
	u.reach=stats[4]
	u.special=4.8
	for j in [2,4,7][difficulty]:
		_monster(RETINUE[titan][j%3],INTRO[j if j<3 else j+1])
	total=enemies.size()
	remaining=total

func _titan_armor(u:Dictionary,amount:int)->int:
	# Both plates can be focused. Shattering the heavy shield weakens
	# blows immediately, shattering the lighter one slows special attacks.
	for j in 2:
		if amount<=0:
			break
		var ix=plate_target
		if plates[ix]<=0:
			ix=1-ix
		if plates[ix]<=0:
			break
		var blocked=mini(amount,plates[ix])
		amount-=blocked
		plates[ix]-=blocked
		titan_damage+=blocked
		_emit("hit",u.pos,{"d":blocked,"enemy":true,"fx":"metal"})
		if plates[ix]==0:
			plate_target=1-ix
			if ix==0:u.dmg=maxi(1,roundi(u.dmg*0.75))
			else:u.special+=4.5
			_emit("plate",u.pos,{"index":ix})
			_msg(u.pos-Vector2(0,177),"Waffe zerbrochen · −25 % Schaden" if ix==0 else "Siegel gesprengt · Zauber verzögert")
	return amount

func _titan_rite(u:Dictionary):
	var stage:int=u.stage+1
	var power:float=u.dmg*(0.66+0.14*stage)
	u.casts+=1
	u.special=GIANT[titan][5]*(1.5 if plates[1]==0 else 1.0)*(1.06-stage*0.11)
	var v=_nearest(u.pos,units)
	var point:Vector2=v.pos if v else HOME
	match titan:
		0:
			# Three separate trajectories to the front and both flanks.
			for lane in Y:
				var prey=_nearest(Vector2(u.pos.x,lane),units)
				_shoot(u.pos,prey,"breath",power*0.53,true,0.48+lane*0.0007,Vector2(LINE,lane),u.inside)
			_msg(u.pos-Vector2(0,106),"Dreifacher Biss")
		1:
			_emit("ice",point)
			for a in units:
				if _near(a.pos,point,136+32*stage) and a.kind!=3:
					a.stun=maxf(a.stun,1.15+stage*0.25)
					_damage(a,power,"ice")
			_msg(u.pos-Vector2(0,106),"Knocheneis")
		2:
			for j in stage+1:
				var a=_nearest(Vector2(LINE+108*j,Y[j%3]),units)
				_shoot(u.pos,a,"stone",power*0.56,true,0.81+j*0.16,HOME,u.inside)
			_msg(u.pos-Vector2(0,106),"Steinhagel")
		3:
			# Keep hordes bounded on weaker devices. Spiderlings arrive in
			# bursts rather than all at once so each can be targeted.
			if u.casts<=12:
				for j in 5+stage*2:
					var at=Vector2(clampf(u.pos.x+72+22*j,360,1540),Y[j%3])
					_queue.append([t+0.23*j,10,at,0.29])
					total+=1
					remaining+=1
			for a in units:
				if _near(point,a.pos,147):a.slow=3.0
			_msg(u.pos-Vector2(0,106),"Spinnenbrut")
		4:
			for j in stage:
				var at=Vector2(point.x+j*77,Y[j%3])
				_emit("bolt5",at)
				for a in units:
					if _near(at,a.pos,125):_damage(a,power*0.60,"light")
			_msg(u.pos-Vector2(0,106),"Urteil des Himmels")
		5:
			var drained=0
			for a in units:
				if _near(a.pos,point,119+38*stage) and a.kind!=3:
					var old:int=a.hp
					_damage(a,power*0.68,"shadow")
					drained+=old-a.hp
			if drained>0 and not _rush:
				_heal(u,mini(ceili(titan_max*0.025),roundi(drained*0.46)))
			_emit("portal",point)
			_msg(u.pos-Vector2(0,106),"Seelenraub")
		6:
			_metzger6(u,point,power,stage)
	if titan!=3 and u.casts<=3 and enemies.size()<34:
		for j in stage:
			var at=Vector2(clampf(u.pos.x+116,275,1490),Y[j])
			_monster(RETINUE[titan][j],at,true)

func _sky_tick(dt:float):
	if _cycle and t>=_next_sky:
		_next_sky+=25.0
		climate=(climate+1+wave%3)%5
		night=not night
		_emit("climate",Vector2(800,335))
	if climate in [1,4] and burning>0:
		burning=maxf(0,burning-1.6*dt)
	if climate==4 and t>=_next_strike:
		_next_strike=t+6.6
		var u=_nearest(Vector2(809,559),enemies)
		if u!=null:
			var at:Vector2=u.pos
			_emit("bolt5",at)
			for v in enemies:
				if _near(v.pos,at,120):
					_damage(v,(62+mini(wave,160)*2.8)*_spell,"light")
					if not v.boss:v.stun=maxf(0.65,v.stun)


# Active skills for the player, independent of the selected companion.
const AVATAR_SKILLS = ["Klingensturm","Schildwall","Flammenstoß","Eislanze","Heilkreis","Beschwörung"]
var avatar_cd = 0.0
var avatar_art = -1
var _aptitude = 0.0

func _aim_at(p:Vector2):
	if p!=Vector2.ZERO:
		return p.clamp(Vector2(50,LOW),Vector2(1570,HIGH))
	var a=_index.get(focus)
	if a==null:a=_nearest(Vector2(602,555),enemies)
	if a:return a.pos
	return Vector2(1020,557)

func _avatar_power(i:int,p:Vector2)->String:
	if _aptitude<=0 or i<0 or i>=AVATAR_SKILLS.size():
		return "Keine Charakterfähigkeit gewählt."
	if avatar_cd>0:
		return "Deine Kraft lädt noch %d s."%ceili(avatar_cd)
	var target:Vector2=_aim_at(p)
	var power=_aptitude*_spell
	match i:
		0:
			# Cut through the closest ranks, bonus damage to the priority target.
			for a in enemies:
				if _near(a.pos,target,224):
					_emit("slash",a.pos,{"enemy":false})
					_damage(a,power*(244 if a.id==focus or a.boss else 132),"melee")
		1:
			safety=maxf(safety,2.4+0.6*_aptitude)
			if wall>0:
				wall=mini(wall_max,wall+roundi(72*power))
			else:
				keep=mini(keep_max,keep+roundi(55*power))
			_emit("horn",HOME)
		2:
			for j in 3:
				var pos=target+Vector2((j-1)*142,0)
				_missiles.append({"time":0.2+0.15*j,"pos":pos,"fx":"fire","target":0,"enemy":false,"dmg":(131 if j==1 else 77)*power,"main":j==1})
		3:
			_emit("ice",target)
			for a in enemies:
				if _near(a.pos,target,268):
					a.stun=maxf(a.stun,(1.2 if a.boss else 2.3)+0.4*_aptitude)
					_damage(a,power*56,"ice")
		4:
			for a in units:
				_heal(a,a.max_hp*minf(0.65,0.18+0.075*_aptitude))
			_emit("heal",HOME)
		5:
			if units.size()>=72:return "Kein Platz für weitere Wächter."
			for j in [0,2]:
				_summon(9,Vector2(371,Y[j]),0.8+0.38*_aptitude)
	avatar_cd=14.0
	_emit("avatar",Vector2(330,648),{"index":i})
	return ""

func _combo_power(p:Vector2)->String:
	if combo<0:
		return "Wähle erst ein Team aus."
	if combo_used:
		return "Eure gemeinsame Kraft ist verbraucht."
	var at:Vector2=_aim_at(p)
	var amp=1.0+0.15*_skill[0]
	var power=amp*_spell
	var friends=amp*(1.0+0.15*_build[7])*(1.0+0.012*(level-1))
	match combo:
		0:
			# Asgard + Yuna: assassins behind enemy lines and flying daggers.
			for j in 3:
				var u=_summon(7,Vector2(clampf(at.x+109,319,1480),Y[j]),friends*1.55)
				u.flank=3.0
			for a in enemies:
				if _near(a.pos,at,312) or a.boss:
					_shoot(at+Vector2(174,-149),a,"dagger",power*243,false,0.25)
		1:
			# The black rose volley shields the front with living armor.
			for j in [0,2]:_summon(9,Vector2(426,Y[j]),friends)
			for a in enemies:
				_shoot(a.pos-Vector2(151,303),a,"arrow",143*power,false,0.6)
			for u in units:_heal(u,u.max_hp*0.22)
		2:
			# Yuna and Liora: a linked second volley. The first draw spots
			# hidden foes so that the team can focus a weakened target.
			horn=maxf(horn,6.0)
			for a in enemies:
				a.hidden=false
				_shoot(HOME,a,"dagger",power*98,false,0.22)
				_shoot(HOME+Vector2(30,-123),a,"arrow",power*(228 if a.boss else 149),false,0.63)
		3:
			# Tavia and Asgard freeze every monster currently on the field.
			for j in 3:_emit("ice",Vector2(at.x+261*(j-1),Y[j]))
			for a in enemies:
				a.stun=maxf(a.stun,4.0 if a.boss else 7.0)
				_damage(a,92*power,"ice")
			for j in 2:_summon(4,Vector2(372,Y[j*2]),friends*1.3)
		4:
			for j in 4:
				_summon(7,Vector2(469+34*j,Y[j%3]),friends*1.45,NAMES[j])
			_summon(8,Vector2(313,558),friends*1.45,"Herr Oskar")
			for j in mini(4,_fallen.size()):
				var gone=_fallen[-1-j]
				var shade=_summon(gone.kind,gone.pos,friends*0.76)
				_emit("revive",shade.pos)
		5:
			_army=maxf(12.0,_army)
			_march=0.0
			horn=maxf(horn,8.0)
			for j in 9:
				_summon([7,2,9][j%3],Vector2(222+34*j,Y[j%3]),friends*1.27)
			_emit("heerbann",HOME)
	combo_used=true
	_emit("combo",at,{"index":combo})
	return ""

func _gift_of_theo():
	# Activated talents augment a successful gaze without costing another charge.
	if talents[2]:
		for a in enemies:
			if a.boss and a.hp>0:
				a.stun=maxf(a.stun,gaze+4.0)
				_msg(a.pos-Vector2(0,125),"Größenwahn!")
				break
	if talents[3]:
		var best=null
		for a in enemies:
			if a.boss or a.hp<=0 or a.kind in [9,15,20]:continue
			if best==null or best.hp<a.hp:best=a
		if best:
			var post:Vector2=best.pos
			_damage(best,best.hp,"bribe")
			var u=_summon(7,post,1.0+0.012*level,"Für eine Wurst!")
			u.dmg=maxi(u.dmg,best.dmg)
			u.max_hp=maxi(u.max_hp,best.max_hp)
			u.hp=u.max_hp
			u.converted=best.kind
	if talents[5]:
		for a in units:_heal(a,a.max_hp*0.25)

func _divine_power():
	divine_used=true
	wall=mini(wall_max,maxi(wall,ceili(0.2*wall_max)))
	# The missile loop releases incoming missiles safely even when an
	# impact itself caused the transformation. The field clears their trails.
	_emit("divine",HOME)
	for a in units:_heal(a,a.max_hp)
	for a in enemies:
		_damage(a,ceilf(a.hp*(0.18 if a.boss else 0.65)),"divine")

func _champion_skill(u:Dictionary,dt:float):
	u.special-=dt
	if u.special>0:return
	match u.elite:
		0:
			u.special=4.8
			for a in units:
				if _near(a.pos,u.pos,209):_heal(a,0.12*a.max_hp)
			_emit("heal",u.pos)
		1:
			u.special=6.9
			var target=null
			for a in enemies:
				if a.ranged and not a.air and not a.hidden and a.hp>0 and (target==null or a.pos.x>target.pos.x):target=a
			if target:
				_emit("portal",u.pos)
				u.pos=Vector2(clampf(target.pos.x+39,355,1521),target.pos.y)
				u.target=target.id
				u.think=0.94
				u.cd=0.0
				_emit("portal",u.pos)
		6:
			u.special=0.48
			if not _bones.is_empty() and u.casts<4 and units.size()<72:
				u.casts+=1
				u.special=6.2
				var v=_summon(7,_bones.pop_front(),1.0+0.018*u.veteran)
				_emit("revive",v.pos)
		8:
			u.special=5.1
			for a in enemies:
				if _near(a.pos,u.pos,240) and not a.air and not a.boss and not a.inside:
					a.target=u.id
					a.think=2.3
			_emit("horn",u.pos)
		9:
			u.special=5.4
			u.flank=2.4
			u.travel=225
			u.cd=0
		_:
			u.special=60.0

func _champion_hit(u:Dictionary,v:Dictionary,d:float)->bool:
	match u.elite:
		1:
			_damage(v,d*(1.92 if v.ranged else 1.15),"dagger")
		2:
			# At low health, cleave harder and swing more often.
			var fury=1.0-float(u.hp)/u.max_hp
			u.cd*=1.0-0.32*fury
			for a in enemies:
				if not a.air and _near(a.pos,v.pos,110):
					_damage(a,d*(1.0+fury)*(1.0 if a.id==v.id else 0.48),"melee")
		3:
			var boosted=v.kind in [9,15,20] or v.has("titan")
			_shoot(u.pos,v,"bolt" if v.air else "stone",d*(1.72 if boosted else 1.0),false)
		4:
			_shoot(u.pos-Vector2(0,102),v,"breath",d,false)
		5:
			_shoot(u.pos,v,"magic",d,false)
			var n=0
			for a in enemies:
				if n>=2:break
				if a.id!=v.id and a.hp>0 and _near(a.pos,v.pos,186):
					_shoot(v.pos,a,"magic",d*0.37,false,0.59+0.14*n)
					n+=1
		7:
			var charged=u.travel>=96
			u.travel=0.0
			for a in enemies:
				if a.air or not _near(v.pos,a.pos,147):continue
				if charged and not a.boss and gaze<=0 and last_stand<=0:
					a.pos.x=minf(a.pos.x+95.0,1555)
					a.stun=maxf(a.stun,1.52)
				_damage(a,d*(1.92 if charged else 1.0),"slam")
			_emit("horn",u.pos)
		_:
			return false
	if not u.ranged:_emit("slash",v.pos,{"enemy":false})
	return true


static func sanitize_fort(value)->Array:
	var result=FORT_DEFAULT.duplicate()
	if not (value is Array or value is PackedVector2Array):
		return result
	for j in mini(result.size(),value.size()):
		var p=value[j]
		if p is Array and p.size()==2 and (p[0] is int or p[0] is float) and (p[1] is int or p[1] is float):
			p=Vector2(p[0],p[1])
		if p is Vector2 and p.is_finite():
			result[j]=p.clamp(FORT_MIN[j],FORT_MAX[j])
	return result

func setup(cfg:Dictionary):
	phase = "prep"
	wave = maxi(1, int(cfg.get("wave",1)))
	sandbox = bool(cfg.get("sandbox",false))
	arena = int(cfg.get("arena",-1))
	if arena not in CHIEFS:
		arena = -1
	foe = int(cfg.get("foe",-1)) if sandbox and arena<0 else -1
	if foe<0 or foe>=FOE.size():
		foe = -1
	difficulty = clampi(int(cfg.get("difficulty",1)),0,2)
	prestige = clampi(int(cfg.get("prestige",0)),0,10)
	var active=cfg.get("relics",[])
	for j in 3:
		relics[j]=active is Array and active.size()>j and bool(active[j])
	fort = sanitize_fort(cfg.get("fort",[]))
	_custom_line = fort[5]!=FORT_DEFAULT[5]
	last_stand = 0.0
	theo_saved = false
	_fifth_setup(cfg)
	blood = titan<0 and arena<0 and foe<0 and wave % 7 == 0
	_rng.seed = 93256 + wave * 8783
	t = 0.0
	_next_id = 0
	gold = int(cfg.get("gold",350))
	kills = 0
	_build = cfg.get("build",[0,0,0,0,0,0,0,0,0])
	_tech = cfg.get("tech",[0,0,0,0,0,0])
	_tiers = cfg.get("tiers",[0,0,0,0,0,0,0])
	_study = cfg.get("research",[0,0,0,0,0,0,0,0,0])
	_skill = cfg.get("skill",[0,0,0])
	hero = int(cfg.get("hero",0))
	level = int(cfg.get("level",1))
	heroic = 1 + int(_study[8])
	_atk = float(cfg.get("atk",1.0))
	_magic = float(cfg.get("magic",1.0))
	_life = float(cfg.get("life",1.0))
	var bonus = 1.0+0.1*prestige
	_atk *= bonus
	_magic *= bonus
	_life *= bonus
	_spell = _magic*(1.0+0.12*_build[2]+0.12*_study[6])*(1.0+0.017*(level-1))
	wall_max = 1500 + int(_tech[0])*350
	wall = clampi(int(cfg.get("wall",wall_max)),0,wall_max)
	if sandbox and cfg.get("fragile",false):
		wall=1
	keep_max = 930 + int(_tech[0])*210
	keep = keep_max
	reserve = 2 + int(_build[0])
	max_units = 20+2*int(_build[0])
	theo = HOME
	sleeping = false
	gaze = 0.0
	cool = [0.0,0.0,0.0,0.0,0.0,0.0,0.0]
	focus = 0
	gate = false
	formation = 0
	burning = 0.0
	horn = 0.0
	_gate_timer = 0.0
	_space_timer = 0.0
	_fire_tick = 0.0
	_army = 0.0
	_march = 0.0
	_rush = false
	_idle = 0.0
	_siege = [0.4,0.9,1.5]
	units.clear()
	enemies.clear()
	coins.clear()
	events.clear()
	_index.clear()
	_queue.clear()
	_missiles.clear()
	_fallen.clear()
	_bones.clear()
	_six_setup(cfg)
	for m in [] if reverse6 else cfg.get("men",[[0,1.0],[0,1.0],[0,1.0],[1,1.0],[1,1.0],[3,1.0]]):
		var loc = Vector2.ZERO if m.size()<4 else Vector2(m[2],m[3])
		var u = _ally(int(m[0]),loc,false)
		u.hp = clampi(roundi(u.max_hp*float(m[1])),1,u.max_hp)
	_six_units(cfg)
	_six_army(cfg)

func roster()->Array:
	var out = []
	for u in units:
		if not u.temp and u.hp>0:
			out.append([u.kind,float(u.hp)/u.max_hp,roundi(u.home.x),roundi(u.home.y)])
	return out

func _emit(what:String,p:Vector2,extra:Dictionary = {}):
	extra.type = what
	extra.pos = p
	events.append(extra)

func _msg(p:Vector2,s:String):
	_emit("text",p,{"msg":s})

func _base(i:int,p:Vector2,enemy:bool)->Dictionary:
	_next_id += 1
	var d = FOE[i] if enemy else ALLY[i]
	var u = {
		"id":_next_id,"kind":i,"pos":p,"home":p,"enemy":enemy,"temp":false,
		"hp":d[0],"max_hp":d[0],"dmg":d[1],"rate":d[2],"speed":d[3],"reach":d[4],
		"air":enemy and i in [6,11,14],"boss":enemy and i in CHIEFS,"tier":0,
		"walk":false,"attack":0.0,"hit":0.0,"stun":0.0,"hidden":false,
		"cd":_rng.randf_range(0.0,0.4),"target":0,"think":0.0,"slow":0.0,
		"move":Vector2.ZERO,"travel":0.0,"flank":0.0,"special":4.0,"casts":0,
		"mutant":false,"stage":0,"pierced":false,"inside":false,"ladder":false,
		"ranged":(i in [2,4,8,11,14,18]) if enemy else (i in [3,4,5,8])}
	_index[u.id]=u
	return u

func _ally(i:int,p:Vector2,temp:bool,bonus:float=1.0)->Dictionary:
	var n=0
	for a in units:
		if a.kind==i:
			n+=1
	if i==3:
		p=Vector2(RANKS[i][n%4],309+20*(n%4))
	elif p==Vector2.ZERO:
		var j=n%3
		p=Vector2(RANKS[i][j]+floorf(n/3.0)*62,Y[j]+((i*3+n)%5-2)*10)
	var u=_base(i,p,false)
	var rank=int(_tiers[i]) if i<7 else 0
	u.temp=temp
	u.tier=rank
	u.air=i==2 and rank==2
	var factor = _atk*(1.0+0.10*_build[3])
	if i in [4,5,8]:
		factor = _magic*(1.0+0.12*_build[2]+0.12*_study[6])
	elif i==3:
		factor *= 1.0+0.15*_study[3]
	else:
		factor *= 1.0+0.07*_build[0]+0.12*_study[0]+(0.15*_build[1] if i==2 else 0.0)
	var armor = _life*(1.0+0.15*_study[1]+0.08*_skill[2])
	u.max_hp=maxi(1,roundi(u.hp*armor*bonus*(1.0+rank*0.33)))
	u.hp=u.max_hp
	u.dmg=roundi(u.dmg*factor*bonus*[1.0,1.56,2.32][rank]*(1.0+0.06*_skill[1]))
	if phase=="fight" and i<7 and i!=3 and not temp:
		u.pos=Vector2(LINE,580)
	elif _custom_line and not temp:
		u.pos=_post(u)
	units.append(u)
	return u

func _monster(i:int,p:Vector2,extra:bool=false)->Dictionary:
	var u=_base(i,p,true)
	var mutant=blood and not u.boss and i!=13 and _rng.randf()<0.31
	u.mutant=mutant
	u.max_hp=roundi(u.hp*_foe_hp*(1.24 if mutant else 1.0)*(1.0+0.012*_threat if u.boss else 1.0))
	if u.boss and arena>=0:
		u.max_hp=roundi(1.5*u.max_hp)
	u.hp=u.max_hp
	u.dmg=roundi(u.dmg*_foe_atk*(1.18 if mutant else 1.0))
	u.speed*=1.0+minf(0.39,wave*0.004)+(0.2 if mutant else 0.0)
	u.hidden = i in [16,19] and last_stand<=0
	if i==16:
		u.special=3.0
	if i==15:
		u.special=5.0
	enemies.append(u)
	if extra:
		total+=1
		remaining+=1
	if phase=="fight":
		_emit("portal",p)
	return u

func _plan():
	var w=_threat-1.0
	var beyond=maxf(w-98,0.0)
	_foe_hp=1.0+0.055*w+0.00039*w*w+0.003*beyond*beyond
	_foe_atk=1.0+0.04*w+0.00025*w*w+0.002*beyond*beyond
	_foe_hp*=1.0+0.25*prestige
	_foe_atk*=1.0+0.18*prestige
	if titan>=0:
		_titan_plan()
		return
	if arena>=0:
		_foe_hp*=[0.7,1.15,1.85][difficulty]
		_foe_atk*=[0.75,1.0,1.4][difficulty]
		_monster(arena,INTRO[3])
		for j in [2,4,7][difficulty]:
			_monster(ENTOURAGE[arena][j%3],INTRO[j if j<3 else j+1])
		total=enemies.size()
		remaining=total
		return
	var chief = -1
	if wave%5==0:
		chief = 21 if wave%20==0 else (12 if wave%10==0 else (14 if wave%15==0 else 5))
	var first=[0,1,10 if wave>=2 else 0,chief if chief>=0 else (20 if wave>=18 else 3),2 if wave>=2 else 0,7 if wave>=4 else 0,1,4]
	if wave>=3:
		first[6]=11 if wave>=8 else 6
	if wave%2==0 and wave>=6:
		first[5]=9 if wave%4 else 15
	if wave<3:
		first.pop_back()
	else:
		first[7]=[4,8,18,17,19,16][wave%mini(6,maxi(1,int(wave/3.0)))]
	if foe>=0:
		first.fill(foe)
	for j in first.size():
		_monster(first[j],INTRO[j])
	total = mini(180,12+int(1.13*wave)+int(sqrt(float(wave))*2.0))
	if blood:
		total+=mini(32,8+int(wave/3.0))
	remaining=total
	var deck=[0,0,0,1,1,1,3]
	var unlocks=[2,10,6,4,7,8,9,11,16,17,18,19,15,20]
	for j in mini(unlocks.size(),wave-1):
		deck.append(unlocks[j])
	# Scout the player's roster. Tunnel squads punish an archer line,
	# shamans accompany a melee-heavy invasion, rams attack fortified gates.
	if wave>=10:
		var counts=[0,0,0,0,0,0,0]
		for a in units:
			if a.kind<7:counts[a.kind]+=1
		if counts[3]+counts[4]>=6:
			deck.append_array([16,19,18])
		if counts[0]+counts[1]>=8:
			deck.append_array([4,11,18])
		if _tech[0]>=2:
			deck.append_array([9,15])
	var at=2.2
	var interval=minf(1.16,(11.0+minf(26,wave*0.27))/(total-first.size()))
	for j in range(first.size(),total):
		var i=deck[_rng.randi_range(0,deck.size()-1)]
		var p=Vector2(1540,_rng.randf_range(LOW,HIGH))
		if blood and j%11==0:
			i=19 if wave>=10 else 1
			p=Vector2(610 if j%2 else 880,HIGH if j%2 else LOW)
		_queue.append([at,foe if foe>=0 else i,p])
		at+=interval*(1.65 if j%5==0 else 0.84)

func start():
	if phase!="prep":
		return
	phase="fight"
	if _roll6:
		var team6={}
		for member in units:
			if member.has("veteran6"):team6[member.veteran6]=member
		for career in _roll6:
			var troop=team6.get(career.id)
			if !troop:continue
			troop.name6=IMPERIAL6.name_of(career)
			troop.rank6=career.rank
			troop.kit6=career.kit
			if team6.has(career.friend):troop.friend6=team6[career.friend].id
			if team6.has(career.rival):troop.rival6=team6[career.rival].id
	t=0.0
	sleeping=false
	if wall<=0 and not theo_saved:
		_last_stand()
	for u in enemies:
		if u.boss:
			_emit("boss",u.pos,{"kind":u.kind})
	if blood:
		_msg(Vector2(951,406),"Blutmond • Hinterhalt!")
	for foe6 in enemies:
		if foe6.has("nemesis6") and foe6.mark6:
			_msg(Vector2(1045,347),foe6.name6+" sucht "+foe6.mark6+"!")

func order(action:String,i:int=0,p:Vector2=Vector2.ZERO)->String:
	if phase!="prep" and phase!="fight":
		return "Diese Schlacht ist entschieden."
	if reverse6 or action in ["dog6","rally6","horde6"]:
		return _command6(action,i,p)
	match action:
		"avatar","divine","combo","armor":
			if phase!="fight":return "Im Kampf verfügbar"
			if action=="avatar":return _avatar_power(i,p)
			if action=="combo":return _combo_power(p)
			if action=="armor":
				if titan<0 or i not in [0,1] or plates[i]<=0 or not _index.has(_titan_id):
					return "Dieses Rüstungsteil ist schon zerstört."
				plate_target=i
				focus=_titan_id
				for a in units:a.think=0.0
				return ""
			if not divine:return "Theo entwickelt sich ab Stufe 100."
			if theo_saved:return "Theo hat diese Schlacht bereits gerettet."
			_last_stand()
		"buy":
			if i<0 or i>=7:
				return "Unbekannte Gattung"
			var all_count=0
			var n=0
			for a in units:
				if not a.temp and a.hp>0:
					all_count+=1
					n+=int(a.kind==i)
			if all_count>=max_units:
				return "Heer vollständig · %d Plätze"%max_units
			if n>=CAP[i]:
				return "Alle Mauerplätze belegt" if i==3 else "Einheitenlimit erreicht"
			if not sandbox and gold<COST[i]:
				return "Es fehlen %d Gold"%(COST[i]-gold)
			if not sandbox:
				gold-=COST[i]
			_ally(i,Vector2.ZERO,false)
		"move":
			var a=_index.get(i)
			if not a or a.enemy or a.hp<=0:
				return "Verbündeten wählen"
			if a.kind==3:
				return "Der Schütze bleibt auf der Mauer."
			var dest=Vector2(clampf(p.x,110 if not wall else 232,865 if phase=="prep" else 1400),clampf(p.y,LOW,HIGH))
			if phase=="prep":
				a.home=dest
				if _custom_line and formation==0:
					a.home=(dest-(fort[5]-FORT_DEFAULT[5])).clamp(Vector2.ZERO,Vector2(1600,900))
				a.pos=dest
			else:
				a.move=dest
		"focus":
			var target=_index.get(i)
			if target and target.hidden:
				return "Theo muss das Ziel erst aufspüren."
			focus=i if target and target.enemy and i!=focus else 0
			for a in units:
				a.think=0.0
		"form":
			formation=clampi(i,0,3)
			for a in units:
				a.move=Vector2.ZERO
				a.think=0.0
				if phase=="prep" and a.kind!=3:
					a.pos=_post(a)
		"reserve":
			if phase!="fight":
				return "Die Reserve wartet auf den Angriff."
			if reserve<=0:
				return "Die Reserve ist bereits im Feld."
			_open_gate()
			for j in reserve:
				_ally([0,1,2,4,0,1,5][j],Vector2(185+j*14,Y[j%3]),true)
			reserve=0
			_emit("horn",HOME)
		"gate":
			if wall<=0:
				return "Das Tor ist gefallen."
			if gate:
				gate=false
				_gate_timer=0.0
			else:
				_open_gate()
		"power":
			if phase!="fight":
				return "Im Kampf verfügbar"
			if i<0 or i>=cool.size():
				return "Unbekannte Fähigkeit"
			if cool[i]>=999:
				return "Bereits eingesetzt"
			if cool[i]>0.0001:
				return "Noch %d s"%ceili(cool[i])
			if i==0 and last_stand>0:
				return "Theo hält die Horde gerade auf."
			return _power(i,p)
		_:
			return "Unbekannter Befehl"
	return ""

func _open_gate():
	gate=true
	_gate_timer=6.0

func _post(u:Dictionary)->Vector2:
	if u.kind==3:
		return u.home
	# Keep saved home positions independent of the line to prevent drift on reload.
	var offset:Vector2=fort[5]-FORT_DEFAULT[5]
	if formation==0:
		if _custom_line and (not u.temp or u.has("elite")):
			return (u.home+offset).clamp(Vector2(232,LOW),Vector2(865,HIGH))
		return u.home
	var front:float=fort[5].x if formation!=3 else (305.0 if wall>0 else 173.0)
	var back=135.0 if formation!=3 else 78.0
	if u.kind in [4,5,8]:
		front-=back
	elif formation==1 and u.kind not in [0,9]:
		front-=62.0
	elif formation==2 and u.kind!=1:
		front-=49.0
	elif u.kind==2:
		front+=33.0
	return Vector2(front,clampf(u.home.y+offset.y,LOW,HIGH))

func _power(i:int,p:Vector2)->String:
	if p==Vector2.ZERO:
		var goal=_index.get(focus)
		if not goal:
			goal=_nearest(Vector2(650,563),enemies)
		p=goal.pos if goal else Vector2(1020,557)
	match i:
		0:
			gaze=7.0 if talents[0] else 5.0
			sleeping=false
			for u in enemies:
				u.walk=false
				u.hidden=false
				u.stun=maxf(u.stun,gaze)
			_emit("gaze",theo)
			_gift_of_theo()
		1:
			if not _hero_power(p):
				return "Noch kein Ziel"
			heroic-=1
			cool[i]=999.0 if heroic<=0 else 7.0
			_emit("hero",p,{"hero":hero})
			return ""
		2:
			for n in 7:
				var aim=p if n==0 else p+Vector2(112,60)*Vector2.from_angle(2.4*n)
				_missiles.append({"time":0.45+0.14*n,"pos":aim,"fx":"fire","target":0,"enemy":false,"dmg":(131 if n==0 else 39)*_spell,"main":n==0})
		3:
			_emit("ice",p)
			for a in enemies:
				if _near(p,a.pos,229):
					a.stun=maxf(a.stun,2.6 if a.boss else 4.0)
					_damage(a,45*_spell)
		4:
			var shooters=[]
			for a in units:
				if a.kind==3 and a.hp>0:
					shooters.append(a)
			if shooters.is_empty():
				return "Du brauchst mindestens einen Bogenschützen."
			var seen=false
			for a in enemies:
				if a.hp>0 and not a.hidden and _near(p,a.pos,223):
					for archer in shooters:
						_shoot(archer.pos,a,"arrow",archer.dmg*1.6,false,0.31)
					seen=true
			if not seen:
				return "Markiere einen sichtbaren Gegner."
		5:
			var riders=0
			for a in units:
				if a.kind==2 and a.hp>0:
					a.flank=3.0
					a.move=Vector2.ZERO
					a.travel=190
					a.cd=0.0
					a.think=0.0
					riders+=1
			if riders==0:
				return "Du brauchst mindestens einen Reiter."
			_open_gate()
			_emit("horn",HOME)
		6:
			horn=5.0
			_emit("horn",HOME)
	cool[i]=COOLDOWN[i]*(1.0-0.09*_study[7] if i in [2,3] else 1.0)
	return ""

func _summon(i:int,p:Vector2,b:float,label:String=""):
	var u=_ally(i,p,true,b)
	_emit("portal",p)
	if label!="":
		_msg(p-Vector2(0,104),label)
	return u

func _hero_power(p:Vector2)->bool:
	var power=1.0+0.15*_skill[0]
	var summon=power*(1.0+0.15*_build[7])*(1.0+0.012*(level-1))
	match hero:
		0:
			for j in 5:
				_summon(8 if j==4 else 7,Vector2(332 if j==4 else 536+j*35,Y[j%3]),summon,NAMES[j])
			if relics[0]:
				for j in [0,2]:
					_summon(9,Vector2(420,Y[j]),summon)
			if level>=50:
				# The massed ghoul ranks strike in successive fronts. The
				# vanguard and mounted flank also occupy physical positions.
				_army=8.0
				_march=0.0
				for j in 6:
					_summon(2 if j>=4 else 7,Vector2(231+j*45,Y[j%3]),summon)
				_emit("heerbann",HOME)
		1:
			var targets=[]
			if _index.has(focus):
				targets.append(_index[focus])
			for a in enemies:
				if a.hp>0 and a.id!=focus and targets.size()<12:
					targets.append(a)
			if targets.is_empty():
				return false
			targets.append(targets[0])
			for j in targets.size():
				_shoot(HOME,targets[j],"dagger",184*_spell*power,false,0.12+0.10*j)
				if relics[1]:
					_shoot(HOME,targets[j],"dagger",184*_spell*power,false,0.17+0.10*j)
		2:
			for u in enemies:
				if gaze<=0 and last_stand<=0:
					u.pos.x=minf(1555,u.pos.x+(47 if u.boss else 181))
				u.stun=maxf(u.stun,0.85 if u.boss else 2.4)
				if relics[2]:
					_shoot(HOME,u,"arrow",130*_spell*power,false,0.25)
				_damage(u,83*_spell*power)
			for u in units:
				_heal(u,u.max_hp*(0.7 if relics[2] else 0.4)*power)
		3:
			for j in 4:
				_summon([4,5,4,1][j],Vector2(252+57*j,Y[j%3]),summon)
			_emit("ice",p)
			for u in enemies:
				if _near(p,u.pos,260):
					u.stun=maxf(u.stun,3.0)
					_damage(u,98*_spell*power)
		4:
			var raised=0
			var counts=[0,0,0,0,0,0,0]
			var space=max_units
			for member in units:
				if not member.temp and member.hp>0:
					space-=1
					counts[member.kind]+=1
			while not _fallen.is_empty() and raised<mini(5,space):
				var gone=_fallen.pop_back()
				if counts[gone.kind]>=CAP[gone.kind]:
					continue
				counts[gone.kind]+=1
				var u=_ally(gone.kind,gone.home,false)
				u.pos=gone.pos
				u.hp=mini(u.max_hp,ceili(u.max_hp*0.70*power))
				_emit("revive",u.pos)
				raised+=1
			_summon(8,Vector2(364,537),summon,"Herr Oskar")
			if raised==0:
				for u in units:
					_heal(u,0.25*power*u.max_hp)
		5:
			for j in 4:
				_summon(7,Vector2(clampf(p.x+90-46*j,290,1430),Y[j%3]),summon*1.35,NAMES[j])
			for a in enemies:
				if _near(p,a.pos,215):
					_damage(a,143*_spell*power)
		6:
			for j in 3:
				var guard=_summon(9,Vector2(336,Y[j]),summon)
				guard.home=guard.pos
			wall=mini(wall_max,wall+roundi(340.0*power))
			keep=mini(keep_max,keep+roundi(180.0*power))
			_emit("heal",HOME)
	return true

func _near(a:Vector2,b:Vector2,radius:float)->bool:
	return absf(a.x-b.x)<=radius and (a-b).length_squared()<=radius*radius

func _nearest(p:Vector2,group:Array):
	var best=INF
	var found=null
	for a in group:
		if a.hp<=0 or a.hidden or (not a.enemy and a.kind==3):
			continue
		var d=p.distance_squared_to(a.pos)
		if d<best:
			found=a
			best=d
	return found

func _heal(u:Dictionary,amount:float):
	if u.hp>0 and u.hp<u.max_hp:
		u.hp=mini(u.max_hp,u.hp+ceili(amount))
		if u.has("titan"):titan_hp=u.hp
		_emit("heal",u.pos)

func _damage(u:Dictionary,amount:float,fx:String=""):
	if u.hp<=0:
		return
	if u.enemy:
		if _fury6>0:amount*=1.6
		if u.has("nemesis6") and fx=="arrow":amount*=0.42
	if not u.enemy:
		if last_stand>0 or safety>0 or u.kind==3:
			return
		if u.has("friend6"):
			var mate=_index.get(u.friend6)
			if mate and _near(u.pos,mate.pos,155):amount*=0.91
		if u.get("elite",-1)==8:
			amount*=0.67
		if u.kind==0 and fx=="arrow":
			amount*=0.60
		if formation==1 and u.kind in [0,1,6,9]:
			amount*=0.62 if u.kind==0 else 0.80
		if formation==2 and u.kind==1:
			amount*=0.83
	if climate in [1,4] and fx in ["fire","breath"]:amount*=0.65
	var d=maxi(1,roundi(amount))
	if u.has("titan"):
		d=_titan_armor(u,d)
		if d<=0:
			u.hit=0.13
			return
		# A single overwhelming attack can defeat a weakened giant, but
		# cannot skip both phase transitions in the same strike.
		if u.stage<2:
			var breakpoint_hp=floori(u.max_hp*(0.66 if u.stage==0 else 0.33))
			d=mini(d,maxi(1,u.hp-breakpoint_hp))
		titan_damage+=mini(u.hp,d)
		titan_hp=maxi(0,u.hp-d)
	u.hp=maxi(0,u.hp-d)
	u.hit=0.15
	_emit("hit",u.pos,{"d":d,"enemy":u.enemy,"fx":fx})
	if u.hp>0:
		if u.boss and u.stage<2 and u.hp<=u.max_hp*(0.66 if u.stage==0 else 0.33):
			u.stage+=1
			u.rate*=0.84
			u.dmg=roundi(u.dmg*1.14)
			u.special=0.3
			u.speed*=1.24
			_msg(u.pos-Vector2(0,170),"Zorn • Phase %d"%(u.stage+1))
		return
	_index.erase(u.id)
	if fx!="bribe":
		_emit("fall",u.pos,{"unit":u,"enemy":u.enemy})
	if u.enemy:
		kills+=1
		remaining-=1
		if focus==u.id:
			focus=0
		if fx!="bribe" and not u.boss and not u.air and u.kind not in [9,13,15]:
			_bones.append(u.pos)
		var loot=45 if u.boss else (8 if u.kind in [3,7,9,11,15,20] else 3)
		gold+=loot
		if u.boss or u.mutant or kills%3==0:
			coins.append(u.pos)
	elif not u.temp:
		_fallen.append(u)

func _last_stand():
	if theo_saved:
		return
	theo_saved=true
	last_stand=10.0
	burning=0.0
	gate=wall<=0
	theo=HOME
	sleeping=false
	for u in enemies:
		u.walk=false
		u.attack=0.0
		u.hidden=false
	_emit("last_stand",HOME)
	if divine:
		_divine_power()
		gate=false
		_gate_timer=0.0

func _fortress(amount:float,inside:bool,fx:String,target:Vector2):
	if last_stand>0 or wave6>0:
		return
	if climate in [1,4] and fx in ["fire","breath"]:amount*=0.65
	var d=maxi(1,roundi(amount*(1.0+maxf(0,t-65.0)*0.07)))
	var inner=inside or wall<=0
	if siege6:
		_take_line6(d,inner,fx,target)
		return
	if not inner:
		var old_wall=wall
		wall=maxi(0,wall-d)
		if _tech[1]>0 and old_wall>=wall_max*0.24 and wall<wall_max*0.24:
			_emit("tower_fall",fort[0],{"level":_tech[1]})
		if wall==0:
			gate=true
			_emit("breach",HOME)
			_last_stand()
	else:
		keep=maxi(0,keep-d)
	if fx=="breath" and last_stand<=0:
		burning=4.0
	_emit("wall",target,{"d":d,"keep":inner})

func _shoot(src:Vector2,v,fx:String,amount:float,enemy:bool,delay:float=0.0,goal:Vector2=Vector2.ZERO,inner:bool=false):
	var end:Vector2=goal if v==null else v.pos
	var id=0 if v==null else v.id
	var time=delay if delay>0 else clampf(src.distance_to(end)/816,0.12,1.08)
	_emit("shot",src,{"target":end,"fx":fx,"enemy":enemy,"duration":time})
	_missiles.append({"time":time,"pos":end,"fx":fx,"target":id,"enemy":enemy,"dmg":amount,"inner":inner})

func _impact(m:Dictionary):
	if m.enemy and (last_stand>0 or wave6>0):
		return
	var a=_index.get(m.target)
	var p:Vector2=a.pos if a else m.pos
	if m.fx=="fire":
		_emit("fire",p)
		for u in enemies:
			if _near(u.pos,p,197 if m.main else 115):
				_damage(u,m.dmg,m.fx)
		return
	if m.target==0:
		_fortress(m.dmg,m.inner,m.fx,p)
	if m.fx=="heal":
		if a:
			_heal(a,m.dmg)
		return
	if m.fx in ["magic","breath","stone"]:
		var size=166 if m.fx=="stone" else (87 if m.enemy else 127)
		for u in (units if m.enemy else enemies):
			if u.air and m.fx=="stone":
				continue
			if _near(u.pos,p,size):
				_damage(u,m.dmg*(1.0 if u.id==m.target or m.fx=="stone" else 0.63),m.fx)
	elif a:
		_damage(a,m.dmg,m.fx)

func _artillery(dt:float):
	for j in 3:
		var lv=_tech[j+1]
		if lv<=0 or (siege6 and layer6>=2+j):
			continue
		_siege[j]-=dt
		if _siege[j]>0:
			continue
		var best=INF
		var target=null
		var src:Vector2=fort[j]+MUZZLE[j]
		var reach:float=[1040+lv*68,1410,1500][j]+fort[j].x-FORT_DEFAULT[j].x
		if climate==3:
			reach=src.x+(reach-src.x)*0.68
		for a in enemies:
			if a.hidden or a.hp<=0 or (a.air and j==2) or a.pos.x>reach:
				continue
			var score=a.pos.x
			if j==1 and (a.air or a.boss):
				score-=682
			if a.id==focus:
				score-=1700
			if score<best:
				best=score
				target=a
		if target==null:
			_siege[j]=0.18
			continue
		var dmg=[23,109,128][j]*(1.0+0.1*prestige)*(1.0+0.57*(lv-1))*(1.0+0.25*_study[4])
		if talents[4]:dmg*=1.25
		_shoot(src,target,["arrow","bolt","stone"][j],dmg,false,[0.58,0.44,0.97][j])
		_siege[j]=[1.32,3.8,5.25][j]/(1.0+0.11*lv)

func _seek(u:Dictionary):
	var foe:bool=u.enemy
	var ranged:bool=u.ranged
	var p:Vector2=u.pos
	var best=INF
	var choice=null
	if foe and u.has("nemesis6") and !u.inside and !_rush:
		for soldier in units:
			if soldier.kind!=3 and soldier.hp>0 and soldier.get("name6","-")==u.mark6:return soldier
	if foe and (_rush or (u.kind in [9,15,16,17] and not u.has("titan")) or u.inside):
		return null
	if (not foe and u.kind==5) or (foe and u.kind==18):
		for a in (enemies if foe else units):
			if a.hp<=0 or a.hp>=a.max_hp or (not foe and a.kind==3):
				continue
			var score=float(a.hp)/a.max_hp+absf(a.pos.x-p.x)*0.0007
			if score<best:
				choice=a
				best=score
		if choice or not foe:
			return choice
	var flank=u.flank>0
	for a in (units if foe else enemies):
		if a.hp<=0 or a.hidden or (foe and a.kind==3):
			continue
		if not ranged and not u.air and a.air:
			continue
		var dx:float=a.pos.x-p.x
		var dy:float=a.pos.y-p.y
		var score=dx*dx+dy*dy*(0.05 if ranged else 1.65)
		if foe:
			if dx>45:
				score+=dx*480
			if a.kind==9 and absf(dx)<310:
				score*=0.17
		else:
			if a.id==focus and a.has("titan") and (ranged or absf(dx)<215):
				return a
			if ranged and a.id==focus and absf(dx)<u.reach:
				return a
			if a.air and ranged:
				score*=0.56
			if flank and a.ranged:
				score*=0.18
			if a.inside:
				score*=0.12
		if score<best:
			choice=a
			best=score
	return choice

func _strike(u:Dictionary,v,goal:Vector2):
	if u.enemy and last_stand>0:
		return
	var i:int=u.kind
	var foe:bool=u.enemy
	var d:float=u.dmg
	if u.has("rival6"):
		var rival=_index.get(u.rival6)
		if rival and rival.target==u.target:d*=1.08
	u.attack=0.39
	u.cd=u.rate*_rng.randf_range(0.94,1.06)
	if not foe and u.has("elite") and v and _champion_hit(u,v,d):
		return
	if foe and u.hidden:
		u.hidden=false
		_msg(u.pos-Vector2(0,95),"Schattenangriff!")
	if (not foe and i==5) or (foe and i==18 and v!=null and v.enemy):
		if v:
			_shoot(u.pos,v,"heal",d,foe)
			if not foe and u.tier==2:
				for a in units:
					if _near(v.pos,a.pos,147):
						_heal(a,d*0.42)
		return
	if u.ranged:
		var fx="arrow"
		if u.get("drake6",false):fx="magic"
		if foe and i in [11,14]:
			fx="breath"
			if u.pos.x<825:
				burning=maxf(burning,3.2)
		elif i in [4,8,18] or u.has("titan"):
			fx="magic"
		_shoot(u.pos,v,fx,d,foe,0,goal,u.inside)
		return
	_emit("slash",goal,{"enemy":foe})
	if v==null:
		if i==17 and not u.ladder and wall>0:
			u.ladder=true
			u.inside=true
			u.pos.x=LINE-26
			_msg(u.pos,"Leiter am Tor!")
			return
		_fortress(d,u.inside,"",goal)
		return
	if not foe:
		if i==1:
			if v.kind in [1,3,5,7,9,12,14,15,20,21]:
				d*=2
			if formation==2:
				d*=1.38
		if i==2 and u.travel>=111:
			d*=3+_study[2]
			if gaze<=0 and last_stand<=0 and not v.boss:
				v.pos.x=minf(1555,v.pos.x+63)
				v.stun=maxf(v.stun,0.74)
			u.flank=0.0
		u.travel=0.0
	elif i==10:
		v.slow=3.0
	_damage(v,d,"melee")
	if foe and (u.boss or i in [3,20]):
		for a in units:
			if a.id!=v.id and _near(v.pos,a.pos,115 if u.boss else 82):
				_damage(a,d*0.35,"slam")

func _move(u:Dictionary,to:Vector2,speed:float,dt:float):
	var old:Vector2=u.pos
	if old.distance_squared_to(to)<4.0:
		return
	var slow:float=(1.0-minf(0.7,_tech[4]*0.15)) if u.enemy else 0.46
	if climate==2 and not u.air:speed*=0.76
	if storm_t6>0 and hazard6==1 and !u.air:speed*=0.52
	if siege6 and season6==3 and u.enemy and !u.air and absf(old.x-fort[3].x)<118:speed*=1.18
	if siege6 and season6==0 and !u.enemy:speed*=1.04
	u.pos=old.move_toward(to,dt*speed*(slow if u.slow>0 else 1.0))
	u.walk=true
	u.travel+=old.distance_to(u.pos)

func _tricks(u:Dictionary,dt:float)->bool:
	var i:int=u.kind
	var x:float=u.pos.x
	u.special-=dt
	if x<=LINE+20 and (gate or wall<=0):
		u.inside=true
	if u.hidden and (x<=520 or theo.distance_to(u.pos)<(448 if talents[1] else 230) or (i==19 and u.special<=0)):
		u.hidden=false
		_msg(u.pos-Vector2(0,97),"Aufgespürt!")
	if i==16 and u.casts==0:
		if u.special<=0 or not u.hidden:
			u.casts=1
			if u.hidden:
				u.inside=true
				u.pos.x=181
				_msg(u.pos,"Unter der Mauer!")
				_emit("portal",u.pos)
			u.hidden=false
		else:
			_move(u,Vector2(235,u.home.y),u.speed,dt)
			return true
	if i==7 and u.hp<u.max_hp and not _rush:
		u.hp=minf(u.max_hp,u.hp+u.max_hp*dt*0.022)
	if not u.air and not u.inside:
		# The two diagonal strips follow the actual terrain art.
		var moat:Vector2=u.pos-fort[3]+Vector2(0,122)
		var stakes:Vector2=u.pos-fort[4]
		if _tech[4]>0 and !(siege6 and season6==3) and layer6<2 and absf(moat.y)<=123 and absf(moat.x+0.52*moat.y)<=95:
			u.slow=0.1
		if _tech[5]>0 and layer6<2 and not u.pierced and absf(stakes.y)<=111 and absf(stakes.x+0.62*stakes.y)<=48:
			u.pierced=true
			_damage(u,(93+4*wave)*_tech[5]*(1.25 if talents[4] else 1.0),"stakes")
			if u.hp<=0:
				return true
	if u.has("titan"):
		if u.special<=0:_titan_rite(u)
		return false
	if foe<0 and u.special<=0 and enemies.size()<55:
		if i in [8,12] and u.casts<(6 if u.boss else 3) and not _bones.is_empty():
			var p=_bones.pop_back()
			_monster(13,p,true)
			u.special=2.2 if u.boss else 4.2
			u.casts+=1
			_emit("revive",p)
		elif i==15 and u.casts<2:
			u.special=4.0
			u.casts+=1
			_monster(0,u.pos-Vector2(45,0),true)
		elif i==21 and u.casts<u.stage:
			u.casts+=1
			u.special=1.5
			for side in [-1,1]:
				_monster(19,Vector2(clampf(x+21,345,1500),clampf(u.pos.y+73*side,LOW,HIGH)),true)
			burning=4.6
	return false

func _act(u:Dictionary,dt:float):
	if u.hp<=0:
		return
	u.walk=false
	u.hit=maxf(0.0,u.hit-dt)
	u.attack=maxf(0.0,u.attack-dt)
	if u.stun>0:
		u.stun=maxf(0.0,u.stun-dt)
		if u.stun<0.000001:
			u.stun=0.0
		return
	var foe:bool=u.enemy
	var i:int=u.kind
	if foe and (gaze>0 or last_stand>0 or wave6>0):
		return
	u.slow=maxf(0.0,u.slow-dt)
	u.flank=maxf(0.0,u.flank-dt)
	if foe and _tricks(u,dt):
		return
	if not foe and u.has("elite"):
		_champion_skill(u,dt)
	if not foe and u.move!=Vector2.ZERO:
		_move(u,u.move,u.speed*1.52,dt)
		if u.pos.distance_squared_to(u.move)<21:
			u.move=Vector2.ZERO
		return
	u.think-=dt
	u.cd-=dt*(1.0 if foe else (1.48 if horn>0 else 1.05))
	var v=_index.get(u.target)
	if u.think<=0 or (not v and u.target!=0):
		v=_seek(u)
		u.target=v.id if v else 0
		u.think=_rng.randf_range(0.155,0.29)
	var speed:float=u.speed
	if foe:
		# Archers and shamans must enter defensive range before firing.
		if u.ranged and u.pos.x>1110:
			_move(u,Vector2(1096,u.home.y),speed,dt)
			return
		if u.kind==18 and u.pos.x<468 and v and v.enemy:
			v=null
		if u.inside or (v and not v.enemy and u.pos.x<LINE+u.reach*0.71 and v.pos.x>u.pos.x+50):
			v=null
	else:
		var post=_post(u)
		if u.flank>0.0 and v:
			var side=HIGH if u.id%2 else LOW
			if u.pos.x<v.pos.x-145:
				_move(u,Vector2(v.pos.x-100,side),speed*1.76,dt)
				return
		if i==5 and not v:
			if formation==0:
				var far:float=456
				for a in units:
					if a.kind not in [3,5]:
						far=maxf(far,a.pos.x)
				post.x=clampf(far-193,249,766)
			_move(u,post,speed,dt)
			return
		if not v:
			if i!=3:
				_move(u,post,speed,dt)
			return
		if i!=3 and (formation==3 or (formation>0 and i in [0,1,6,9])) and u.flank<=0:
			if u.pos.x>post.x+44 or (formation==3 and u.hp<u.max_hp*0.48 and u.pos.x>post.x+7):
				_move(u,post,speed*1.7,dt)
				return
	var target:Vector2=v.pos if v else Vector2(CITADEL if u.inside or wall<=0 else LINE,u.pos.y)
	if !v and foe and siege6 and !u.inside and !gate and layer6==0:target.x=420
	if !v and foe and siege6 and (u.inside or wall<=0) and layer6==2:target.x=152
	var dx:float=target.x-u.pos.x
	var reach:float=u.reach*(0.68 if climate==3 and u.ranged else 1.0)
	if storm_t6>0 and hazard6==4 and u.ranged:reach*=0.7
	if siege6 and season6==2 and foe and u.ranged:reach*=0.92
	if foe and not u.inside and gate and u.kind not in [9,15] and not v:
		reach=8.0
	if absf(dx)<=reach+3.0 and (u.ranged or absf(u.pos.y-target.y)<51.0):
		if u.cd<=0:
			_strike(u,v,target)
	elif foe or i!=3:
		var gx:float=u.pos.x if absf(dx)<=reach else target.x-signf(dx)*(reach-7.0)
		var gy:float=u.home.y if u.ranged else target.y
		if not foe:
			var limit:float=1189.0
			if u.kind==9:
				limit=426
			elif u.flank<=0 and (formation!=0 or (_custom_line and not u.temp)) and (u.kind!=2 or formation==3):
				limit=_post(u).x+24.0
			elif i in [4,5,8]:
				limit=728
			gx=clampf(gx,81,limit)
		else:
			gx=maxf(gx,CITADEL+24.0)
		_move(u,Vector2(gx,clampf(gy,LOW,HIGH)),speed,dt)

func _space(group:Array):
	# A small local neighbourhood, with a bounded cost even on blood moons.
	var cells={}
	for u in group:
		if u.hp<=0 or (not u.enemy and u.kind==3):
			continue
		var cell=Vector2i((u.pos.x+_rng.randf_range(0,19))/51.0,(u.pos.y+_rng.randf_range(0,18))/47.0)
		if cells.has(cell):
			var other=cells[cell]
			var dir:Vector2=u.pos-other.pos
			var d=dir.length()
			if d<54:
				var step=(dir/d if d>0.3 else Vector2(0.87,0.5))*(54-d)*0.33
				if u.stun<=0:
					u.pos=(u.pos+step).clamp(Vector2(68,LOW),Vector2(1560,HIGH))
				if other.stun<=0:
					other.pos=(other.pos-step).clamp(Vector2(68,LOW),Vector2(1560,HIGH))
		cells[cell]=u

func _fetch(dt:float):
	if coins.is_empty():
		var post=HOME
		var distance=INF
		for e in enemies:
			if e.hidden and e.pos.x<1260 and theo.distance_squared_to(e.pos)<distance:
				distance=theo.distance_squared_to(e.pos)
				post=e.pos
		theo=theo.move_toward(post,dt*(2760 if talents[6] else 276))
		return
	var best=INF
	var pick=0
	for j in coins.size():
		var d=theo.distance_squared_to(coins[j])
		if d<best:
			pick=j
			best=d
	theo=theo.move_toward(coins[pick],dt*(3660 if talents[6] else 366))
	if theo.distance_squared_to(coins[pick])<31*31:
		coins.remove_at(pick)
		_emit("coin",theo,{"msg":"+5" if talents[1] else "+2"})
		gold+=5 if talents[1] else 2

func step(dt:float):
	if dt<=0 or phase in ["loss","win"]:
		return
	if phase=="prep":
		_idle+=dt
		sleeping=fmod(_idle,17)>8
		return
	# Split slow frames, including the frame that ends the Dackelblick.
	while dt>0.0000001 and phase=="fight":
		var part=minf(1.0/30.0,dt)
		if gaze>0:
			part=minf(part,gaze)
		if last_stand>0:
			part=minf(part,last_stand)
		_tick(part)
		dt-=part

func _tick(dt:float):
	# A wall hit in this tick starts the full ten seconds at the hit time.
	var guarded_at_start=last_stand>0
	t+=dt
	avatar_cd=maxf(0,avatar_cd-dt)
	safety=maxf(0,safety-dt)
	_sky_tick(dt)
	if siege6 or dog6>=25 or roses6 or hazard6:_tick6(dt)
	# Siege fatigue. Break endless healing duels with a final assault.
	if t>65.0 and not _rush and _queue.is_empty():
		_rush=true
		_msg(Vector2(829,409),"Letzter Sturm auf das Tor!")
		for mob in enemies:
			mob.think=0.0
	horn=maxf(0,horn-dt)
	if gate and wall>0:
		_gate_timer-=dt
		if _gate_timer<=0:
			gate=false
	for i in cool.size():
		if cool[i]>0 and cool[i]<999:
			cool[i]=maxf(0.0,cool[i]-dt)
	while not _queue.is_empty() and _queue[0][0]<=t:
		var entry=_queue.pop_front()
		var a=_monster(entry[1],entry[2])
		if entry.size()>3:
			a.hp=maxi(1,roundi(a.hp*entry[3]))
			a.max_hp=a.hp
			a.dmg=maxi(1,roundi(a.dmg*0.49))
			a.brood=true
		if gaze>0:
			a.stun=gaze
			a.hidden=false
	if burning>0 and last_stand<=0:
		burning=maxf(0,burning-dt)
		_fire_tick-=dt
		if _fire_tick<=0:
			_fortress((21+mini(wave,180) if siege6 else 21+wave)*(1.28 if siege6 and season6==1 else 1.0),false,"fire",HOME)
			_fire_tick=0.82
	if sea6 and t>=_broadside6 and last_stand<=0 and wave6<=0:
		_broadside6=t+13.0
		var origin=Vector2(1350,382)
		_emit("pirate6",origin)
		for j in 3:
			var pirate_goal=_nearest(Vector2(640,Y[j]),units)
			_shoot(origin,pirate_goal,"stone",24+_threat*0.85,true,0.93+j*0.25,HOME)
		if t<38.0:
			for j in 3:_monster([0,2,17][j],Vector2(1190+j*110,Y[j]),true)
	if _army>0:
		_army-=dt
		_march-=dt
		if _march<=0:
			_march=0.75
			for a in enemies:
				_damage(a,31*_spell*(1+0.15*_skill[0]),"ghoul")
	_artillery(dt)
	for j in range(_missiles.size()-1,-1,-1):
		var m=_missiles[j]
		if divine_used and last_stand>0 and m.enemy:
			_missiles.remove_at(j)
			continue
		if (gaze>0 or last_stand>0 or wave6>0) and m.enemy:
			continue
		m.time-=dt
		if m.time<=0:
			_impact(m)
			_missiles.remove_at(j)
	for u in units:
		_act(u,dt)
	for j in enemies.size():
		_act(enemies[j],dt)
	for group in [units,enemies]:
		for j in range(group.size()-1,-1,-1):
			if group[j].hp<=0:
				group.remove_at(j)
	_space_timer-=dt
	if _space_timer<=0:
		_space_timer=0.12
		_space(units)
		if gaze<=0 and last_stand<=0:
			_space(enemies)
	gaze=maxf(0.0,gaze-dt)
	if gaze<0.000001:
		gaze=0.0
	if last_stand<=0 and wave6<=0 and away6<=0 and !reverse6:
		_fetch(dt)
	if guarded_at_start:
		last_stand=maxf(0.0,last_stand-dt)
		if last_stand<0.000001:
			last_stand=0.0
			if talents[7]:
				safety=maxf(safety,5.0)
				_emit("horn",HOME)
	if siege6:_sync_front6()
	if reverse6:
		if keep<=0:
			phase="win"
			_emit("win",HOME)
		elif t>=90.0:
			phase="loss"
			_emit("loss",HOME)
		return
	if keep<=0:
		phase="loss"
		_emit("loss",HOME)
	elif remaining<=0:
		gold+=(5 if talents[1] else 2)*coins.size()
		coins.clear()
		phase="win"
		_emit("win",HOME)


# Third, fourth and fifth lines share the citadel's budget, so a saved
# wall has the same value it had in older campaigns. All state below is
# battle-local. The campaign remembers the deepest line reached.
const LAYERS6 = ["Außenring","Stadtmauer","Straßenkampf","Königsburg","Gildenhaus"]
const SEASONS6 = ["Frühling","Sommer","Herbst","Winter"]
const STORMS6 = ["Ruhe","Hochwasser","Waldbrand","Erdbeben","Sonnenfinsternis","Dämonensturm"]
const POWERS6 = ["Frauchen hat gerufen","Staubsauger des Universums","Das verbotene Bett","Dackelblick der Apokalypse","Es hat geklingelt!","Wurst ist alle"]
const UNLOCK6 = [25,50,75,100,150,200]
const DOG_DELAY6 = [37,14,30,50,16,42]
const RALLIES6 = ["150 Reiter","100 Pipes & Drums","4.000 Dolchghule"]
const ROSE_REQ6 = [1,2,3]
const CHARGES6 = ["Wolfsrudel","Schattentrio","Rammbock","Feuerdrache"]
const COST6 = [15,21,32,40]
const HORDES6 = [[1,1,1,1],[19,19,19],[9],[11]]
const IMPERIAL6=preload("res://game/empire.gd")
var sea6 = false
var siege6 = false
var butcher6 = false
var reverse6 = false
var season6 = 0
var hazard6 = 0
var dog6 = 1
var roses6 = 0
var dog_cd6 = [0.0,0.0,0.0,0.0,0.0,0.0]
var rally_cd6 = [0.0,0.0,0.0]
var layer6 = 0
var front6 = 0
var front_max6 = 0
var storm_t6 = 0.0
var essence6 = 0.0
var nemesis6 = 0
var away6 = 0.0
var wave6 = 0.0
var _outer6 = 0
var _town6 = 0
var _wind6 = 0.0
var _fury6 = 0.0
var _cavalry6 = 0.0
var _roll6 = []
var _storm_at6 = 7.0
var _reserve6 = 18.0
var _broadside6 = 6.0

func _six_setup(cfg:Dictionary):
	reverse6=bool(cfg.get("reverse6",false))
	sea6=bool(cfg.get("sea6",false)) and !reverse6
	_roll6=cfg.get("empire",{}).get("line",[])
	butcher6=bool(cfg.get("butcher6",false)) and !reverse6
	siege6=reverse6 or butcher6 or bool(cfg.get("siege6",false))
	season6=clampi(int(cfg.get("season6",int((wave-1)/7.0)%4 if siege6 else 0)),0,3)
	var natural=5 if blood else (1+(wave*7+int(wave/3.0))%4 if wave>1 and wave%3==0 else 0)
	hazard6=clampi(int(cfg.get("hazard6",natural if siege6 else 0)),0,5)
	if siege6 and season6==3 and _cycle and climate==0:climate=2
	dog6=250 if butcher6 else clampi(int(cfg.get("dog6",1)),1,250)
	roses6=8 if butcher6 else clampi(int(cfg.get("roses6",0)),0,8)
	nemesis6=clampi(int(cfg.get("nemesis6",0)),0,10)
	dog_cd6.fill(0.0)
	rally_cd6.fill(0.0)
	storm_t6=0.0
	away6=0.0
	wave6=0.0
	_wind6=0.0
	_fury6=0.0
	_cavalry6=0.0
	_storm_at6=7.0
	_reserve6=18.0
	_broadside6=6.0
	essence6=55.0 if reverse6 else 0.0
	if reverse6:
		hero=6
		heroic=1
		titan=-1
		arena=-1
		blood=false
		foe=-1
		divine=false
		avatar_art=-1
		talents.fill(false)
		dog6=1
		roses6=0
		nemesis6=0
		hazard6=0
		season6=1
		climate=0
		_cycle=false
		_tech=[0,1,0,0,0,0]
		_study=[0,0,0,0,0,0,0,0,0]
		_tiers=[0,0,0,0,0,0,0]
		_build=[0,0,0,0,0,0,0,0,0]
		_skill=[0,0,0]
		_magic=1.0
		_atk=1.0
		_life=1.0
		_threat=1.0
		prestige=0
		wall_max=930
		wall=wall_max
		keep_max=650
		keep=keep_max
		fort=FORT_DEFAULT.duplicate()
		_custom_line=false
	elif butcher6:
		titan=6
		arena=-1
		foe=-1
		blood=false
		divine=true
		night=true
		if not cfg.has("hazard6"):hazard6=0
	_outer6=roundi(wall_max*0.2) if siege6 and wall>0 else 0
	_town6=roundi(wall_max*0.23) if siege6 else 0
	layer6=0 if _outer6>0 else 1
	_sync_front6()

func _six_units(cfg:Dictionary):
	if reverse6:
		for i in [0,0,1,3,4]:_ally(i,Vector2.ZERO,true)
		return
	_deploy_elite(cfg)
	if butcher6 and cfg.get("duel6",false):
		for j in 6:_ally([0,2,4,7,8,9][j],Vector2(350+j*34,Y[j%3]),true,1.42)
	# Select the species actually in the player's stable. Extra dragons
	# make up a flying squadron and remain independent targets.
	var pack=clampi(int(cfg.get("squad6",0)),0,3)
	var estate=cfg.get("empire",{})
	if estate.get("guest","") and !sandbox and cfg.get("squad6",-1)>=0:
		var visitor=_ally(0,Vector2(429,552),true,1.25+minf(1.0,estate.get("visit",1)/80.0))
		visitor.visitor6=estate.guest
		visitor.dmg+=12 if estate.get("deed",0)==1 else 4
		if estate.get("deed",0)==2:visitor.max_hp+=75;visitor.hp=visitor.max_hp
	var species=estate.get("beasts",[1,1,1])
	var genes=estate.get("genes",[0,0,0])
	for j in 3:
		if pack<=0:break
		if species[j]<=0:continue
		pack-=1
		var number=mini(3,species[j]) if j==2 else 1
		for k in number:
			var pet=_ally([2,0,4][j],Vector2(458-27*k,Y[(j+k)%3]),true,1.08+0.045*species[j])
			pet.converted=[1,7,11][j]
			pet.air=j==2
			pet.ranged=j==2
			pet.mutation6=genes[j]
			if genes[j]==1:pet.speed*=1.24
			if genes[j]==2:
				pet.max_hp=roundi(pet.max_hp*1.35)
				pet.hp=pet.max_hp
			if genes[j]==3:pet.dmg=roundi(pet.dmg*1.33)
			if j==2:
				pet.reach=360
				pet.drake6=true

func _six_army(cfg:Dictionary):
	if reverse6:
		_foe_hp=1.23
		_foe_atk=1.0
		_threat=1.0
		total=0
		remaining=0
		_monster(0,Vector2(1263,557),true)
		return
	_plan()
	if nemesis6>0 and titan<0 and arena<0 and !sandbox:
		var captain=_monster(20,Vector2(1400,566),true)
		captain.boss=true
		captain.nemesis6=nemesis6
		var state6=cfg.get("empire",{})
		captain.name6=IMPERIAL6.FOES[int(state6.get("speaker",0))%5]
		captain.mark6=state6.get("mark","")
		captain.max_hp=roundi(captain.max_hp*(1.34+0.18*nemesis6))
		captain.hp=captain.max_hp
		captain.dmg=roundi(captain.dmg*(1.08+0.12*nemesis6))
		for j in mini(4,nemesis6):
			var guard=_monster(19 if j%2 else 1,Vector2(1260+60*j,Y[j%3]),true)
			guard.escort6=true
			guard.speed*=1.08

func _sync_front6():
	var last=ceili(keep_max*0.3)
	if layer6==0 and _outer6<=0:layer6=1
	if layer6==1 and wall<=0:layer6=2
	if layer6==2 and _town6<=0:layer6=3
	if layer6==3 and keep<=last:layer6=4
	match layer6:
		0:
			front6=_outer6
			front_max6=roundi(wall_max*0.2)
		1:
			front6=wall
			front_max6=wall_max
		2:
			front6=_town6
			front_max6=roundi(wall_max*0.23)
		3:
			front6=maxi(0,keep-last)
			front_max6=keep_max-last
		4:
			front6=mini(keep,last)
			front_max6=last

func _collapse6(index:int):
	var at=[Vector2(481,566),HOME,Vector2(177,557),Vector2(92,592)][index]
	_emit("line6",at,{"index":index})
	var name6=["Tor gesprengt","Die Mauer fällt","Die Straßen brennen","Letzte Wacht"][index]
	if reverse6:name6=["Vorwall durchbrochen","Tor erobert","Stadt erobert","Zur Gildenhalle"][index]
	_msg(Vector2(507,354),name6)
	if index==0:return
	# Retreat into the next district. Re-form on the courtyard side,
	# clearing obsolete walk orders and tactical targets.
	for a in units:
		if a.kind!=3 and a.hp>0:
			a.move=Vector2(258+29*(a.id%4),Y[a.id%3])
			a.target=0
			a.think=0.0
	for a in enemies:
		if a.hp<=0:continue
		a.target=0
		a.think=0.0
		a.stun=maxf(a.stun,0.76)
		if a.pos.x<490:
			a.pos.x+=244
			a.inside=false
	_emit("breach",at)

func _take_line6(dmg6:int,inner:bool,fx6:String,place6:Vector2):
	var damage6=dmg6
	if _outer6>0 and !inner and wall>0:
		var taken6=mini(damage6,_outer6)
		_outer6-=taken6
		damage6-=taken6
		if _outer6==0:_collapse6(0)
	if wall>0 and !inner and damage6>0:
		var before6=wall
		wall=maxi(0,wall-damage6)
		if _tech[1]>0 and before6>=wall_max*0.24 and wall<wall_max*0.24:
			_emit("tower_fall",fort[0],{"level":_tech[1]})
		damage6=0
		if wall==0:
			gate=true
			if !reverse6:_last_stand()
			if wall==0:_collapse6(1)
	if damage6>0 and _town6>0:
		var blocked6=mini(_town6,damage6)
		_town6-=blocked6
		damage6-=blocked6
		if _town6==0:_collapse6(2)
	if damage6>0:
		var limit6=ceili(keep_max*0.3)
		var prev=keep
		keep=maxi(0,keep-damage6)
		if prev>limit6 and keep<=limit6:
			keep=limit6
			_collapse6(3)
	# Tunnels bypass the exterior. When the inner district is lost the
	# player must fall back, even with an intact gate behind the enemy.
	if _town6==0 and wall>0:
		_outer6=0
		wall=0
		gate=true
		if !reverse6 and !theo_saved:
			_last_stand()
			if wall>0:
				_town6=maxi(1,roundi(wall_max*0.12))
				layer6=1
	if fx6=="breath" and last_stand<=0:burning=4.0
	_sync_front6()
	_emit("wall",place6,{"d":dmg6,"keep":inner})

func _horde6(i:int,p:Vector2)->String:
	if !reverse6 or phase!="fight" or i<0 or i>3:return "Wähle eine Horde für diesen Angriff."
	if essence6<COST6[i]:return "Sammle mehr Essenz."
	if enemies.size()>46:return "Die Front ist voll."
	essence6-=COST6[i]
	var lane=clampf(p.y,LOW,HIGH) if p!=Vector2.ZERO else Y[total%3]
	for j in HORDES6[i].size():
		var at=Vector2(1377+j*43,clampf(lane+(j-1)*52,LOW,HIGH))
		var e=_monster(HORDES6[i][j],at,true)
		e.speed*=1.32
		if i==1:e.special=2.1
		if i==2:
			e.hp=roundi(e.hp*2.7)
			e.max_hp=e.hp
		if i==3:
			e.hp=roundi(e.hp*1.3)
			e.max_hp=e.hp
			e.dmg=roundi(e.dmg*1.32)
	_msg(Vector2(1340,431),CHARGES6[i])
	return ""

func _command6(op:String,idx:int,p:Vector2)->String:
	if phase!="fight":return "Erst im Gefecht verfügbar."
	if reverse6:return _horde6(idx,p) if op=="horde6" else "Du befehligst die Horde."
	if op=="rally6":
		if idx<0 or idx>2:return "Ungültiger Befehl."
		if roses6<ROSE_REQ6[idx]:return "Die schwarzen Rosen fehlen."
		if rally_cd6[idx]>0:return "Dieser Trupp sammelt sich noch."
		rally_cd6[idx]=[36.0,28.0,52.0][idx]
		_emit("rally6",Vector2(818,478),{"index":idx})
		match idx:
			0:
				_cavalry6=4.8
				for e in enemies:e.charge6=false
				for j in 3:
					var horse=_summon(2,Vector2(248,Y[j]),1+0.06*roses6)
					horse.flank=3.0
			1:
				horn=maxf(horn,9.0)
				safety=maxf(safety,2.0)
				for a in units:
					if a.hp>0:_heal(a,a.max_hp*0.26)
			2:
				_army=8.0
				_march=0.0
				_emit("heerbann",HOME)
				for j in 5:_summon(8 if j==4 else 7,Vector2(409+j*28,Y[j%3]),1.25,NAMES[j])
		return ""
	if op!="dog6" or idx<0 or idx>5:return "Unbekannte Kraft."
	if dog6<UNLOCK6[idx]:return "Theo braucht Stufe "+str(UNLOCK6[idx])+"."
	if dog_cd6[idx]>0:return "Theo muss kurz verschnaufen."
	if away6>0:return "Theo ist noch bei Frauchen."
	if wave6>0:return "Theo schläft gerade."
	dog_cd6[idx]=float(DOG_DELAY6[idx])
	_emit("imperial6",theo,{"index":idx})
	match idx:
		0:
			away6=2.4
			_emit("portal",theo)
		1:
			_wind6=9.0
			_sweep6()
		2:
			wave6=4.5
			sleeping=true
			for a in enemies:
				a.attack=0.0
				a.walk=false
		3:
			# Whole regular packs defect. Their leaders physically turn
			# and the rest of the company strengthens those representatives.
			var count=0
			var turncoats=[]
			for a in enemies:
				if a.hp<=0:continue
				if a.boss:
					a.stun=maxf(a.stun,2.2)
					continue
				if turncoats.size()<8:
					var rogue=_summon(7,a.pos,1.0)
					rogue.converted=a.kind
					rogue.dmg=maxi(rogue.dmg,a.dmg)
					rogue.max_hp=maxi(rogue.max_hp,a.max_hp)
					rogue.hp=rogue.max_hp
					rogue.air=a.air
					turncoats.append(rogue)
				else:
					var guard=turncoats[count%turncoats.size()]
					guard.dmg+=ceili(a.dmg*0.38)
					guard.max_hp+=ceili(a.max_hp*0.38)
					guard.hp=guard.max_hp
				count+=1
				_damage(a,a.max_hp*2.0,"bribe")
			_msg(Vector2(793,357),str(count)+" Überläufer")
		4:
			var dest=_nearest(Vector2(1410,561),enemies)
			if dest:
				_emit("rush6",theo,{"target":dest.pos})
				theo=dest.pos
			for e in enemies:
				e.hidden=false
				e.stun=maxf(e.stun,1.05)
				if !e.boss:e.pos.x=minf(1555,e.pos.x+175)
				_damage(e,104*_spell,"bell")
		5:
			horn=maxf(horn,8.0)
			_fury6=8.0
			_emit("fire",Vector2(1060,553))
			for e in enemies:_damage(e,e.max_hp*(0.12 if e.boss else 0.43),"wurst")
	return ""

func _sweep6():
	if coins.is_empty():return
	var prize=coins.size()*(5 if talents[1] else 2)
	coins.clear()
	gold+=prize
	_emit("coin",theo,{"msg":"+"+str(prize)})


func _metzger6(u:Dictionary,point:Vector2,power:float,stage:int):
	match stage:
		1:
			_emit("cleaver6",u.pos,{"target":point})
			_msg(u.pos-Vector2(0,156),"Hackebeil")
			_shoot(u.pos,null,"stone",power*0.58,true,0.68,point,false)
		2:
			_msg(u.pos-Vector2(0,156),"Rauchkammer")
			for lane in Y:
				var prey=_nearest(Vector2(u.pos.x,lane),units)
				_shoot(u.pos,prey,"breath",power*0.54,true,0.51,HOME,u.inside)
			burning=3.0
		3:
			_msg(u.pos-Vector2(0,156),"Die letzte Leberwurst!")
			_emit("fire",point)
			var drained6=0
			for member in units:
				if member.hp>0 and _near(member.pos,point,210):
					var before:int=member.hp
					_damage(member,power*0.59,"fire")
					drained6+=before-member.hp
			if !_rush and drained6>0:
				_heal(u,mini(ceili(titan_max*0.02),ceili(drained6*0.27)))
			for member in enemies:
				if !member.boss and member.hp>0:member.speed=minf(member.speed*1.14,210)

func _weather6():
	storm_t6=6.0
	_emit("hazard6",Vector2(801,512),{"index":hazard6})
	match hazard6:
		1:
			burning=0.0
			for mob in enemies:
				if !mob.air and !mob.boss and !mob.inside:
					mob.pos.x=minf(1530,mob.pos.x+175)
		2:
			burning=3.6
			for j in 3:
				var point=Vector2(785+174*j,Y[j])
				_emit("fire",point)
				for mob in enemies:
					if !mob.air and _near(mob.pos,point,161):
						_damage(mob,(84+1.15*_threat)*_spell,"fire")
		3:
			_fortress(wall_max*0.064,false,"quake",HOME)
			for mob in enemies:
				if !mob.air:mob.stun=maxf(mob.stun,2.1)
		4:
			_emit("portal",Vector2(1176,244))
		5:
			if enemies.size()<=52:
				for j in (5 if blood else 3):
					var spawn=Vector2(1111+j*98,Y[j%3])
					_monster([13,10,7,18,19][j],spawn,true)

func _tick6(dt:float):
	for j in 6:
		if dog_cd6[j]>0:dog_cd6[j]=maxf(0.0,dog_cd6[j]-dt)
	for j in 3:
		if rally_cd6[j]>0:rally_cd6[j]=maxf(0.0,rally_cd6[j]-dt)
	if reverse6:
		essence6=minf(100.0,essence6+1.8*dt)
		if t>=_reserve6 and units.size()<8:
			_reserve6=t+14.0
			_summon(1 if wall>0 else 0,Vector2(270,Y[int(t)%3]),1.0)
		return
	if away6>0:
		away6=maxf(away6-dt,0.0)
		if away6<=0:
			theo=HOME
			_emit("portal",HOME)
			_emit("gaze",HOME)
			for j in 3:
				_summon(9 if j!=1 else 4,Vector2(340,Y[j]),1.32)
	if wave6>0:
		wave6=maxf(wave6-dt,0.0)
		if wave6<=0:sleeping=false
	if _wind6>0:
		_wind6=maxf(0,_wind6-dt)
		_sweep6()
	_fury6=maxf(0,_fury6-dt)
	if _cavalry6>0:
		_cavalry6=maxf(0,_cavalry6-dt)
		var xx=69.0+(4.8-_cavalry6)*336.0
		for e in enemies:
			if e.hp>0 and e.pos.x<=xx and !e.get("charge6",false):
				e.charge6=true
				e.stun=maxf(e.stun,0.42 if e.boss else 1.65)
				_damage(e,(165+27*roses6)*_atk,"cavalry")
	if hazard6>0:
		storm_t6=maxf(0,storm_t6-dt)
		if t>=_storm_at6 and last_stand<=0 and wave6<=0:
			_storm_at6=t+(24.0 if hazard6!=5 else 99999.0)
			_weather6()

