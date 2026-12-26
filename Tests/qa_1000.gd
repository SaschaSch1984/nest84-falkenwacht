extends SceneTree
## 6.0 balance estimate. Run from v6 using godot --headless --path game --script "$PWD/qa_1000.gd".
## All persistence is redirected to an in-memory archive. No player saves.
## Optional -- --tail starts with exactly the same 125 opening waves, then
## skips to wave 751 with no extra XP, gear or resources between the runs.
## The default always simulates all 1,000 waves sequentially.

class Sandbox extends "res://game/order.gd":
	const Realm=preload("res://game/realms.gd")
	var archive = {}
	var volunteer=Realm.blank(0)
	var skills_in_wave=0
	func config():
		var c=super.config()
		var done=d.wave-1
		c.siege6=true
		c.threat=mini(d.wave,100)+maxi(mini(500,d.wave)-100,0)*0.13+maxi(0,d.wave-500)*0.045
		# A conservative run. No territorial or guild bonuses, no runes,
		# no extra gear sets, and no XP for side battles. Five normal
		# companies and the unlocked talents are assumed after wave 100.
		volunteer.city[2]=mini(5,int(done/20.0))
		var growth=Realm.mods(volunteer)
		c.atk*=1.0+growth[0]*0.01
		c.life*=1.0+growth[1]*0.01
		c.magic*=1.0+growth[2]*0.01
		c.climate=-1
		c.night=d.wave%4==0
		if done>=100:
			# One each of paladin, cannon, mage, necromancer, griffin rider.
			c.elite=[1,0,0,1,0,1,1,0,0,1]
			c.combo=5
			c.talents=[true,true,true,true,true,true,true,true]
			c.divine=true
			c.aptitude=1.0+minf(2.0,Realm.level(volunteer)*.011)+minf(2.0,volunteer.training[2]*.035)
			c.avatar_art=0
		return c
	func reward():
		volunteer.xp+=35+mini(300,b.kills)+15*skills_in_wave
		volunteer.training[2]+=skills_in_wave
		skills_in_wave=0
		super.reward()
	func write_disk(path,data):
		archive[path]=JSON.stringify(data)
		return true
	func disk(path):
		return JSON.parse_string(archive[path]) if archive.has(path) else {}

var game=Sandbox.new()
var used_theo=0
var assisted=false

func fail(reason):
	printerr("Campaign check failed: ",reason)
	game.free()
	quit(1)

func train():
	var d=game.d
	for i in 3:
		if d.quest[i]>=game.GOALS[i]:
			game.purchase("quest",i)
	for k in [1,2,0]:
		if game.points(0)>0 and d.skill[0][k]<5:
			game.purchase("talent",k)
	for i in [6,7,8,6,6,3,3,3,1,1,1,0,0,0,4,5,4,4,2,7,7]:
		if d.research[i]<(1 if i%3==2 else 3) and (i%3==0 or d.research[i-1]>0):
			if d.gems<game.study_price(i):
				break
			game.purchase("study",i)
	if d.blueprints and d.wave>20 and d.gold>950 and d.bag.size()<18:
		game.purchase("plan",0)
	while d.bag.size():
		var a=d.bag[0]
		var prev=d.gear[0][a[0]]
		game.purchase("equip" if game.item_power(a)>game.item_power(prev) else "sell",0)
	if d.wave>21:
		for i in 3:
			if d.gear[0][i]:
				if d.gear[0][i][5]<5 and d.gold>930:
					game.purchase("enchant",i)
				if d.gear[0][i][4]<5 and d.gems>8:
					game.purchase("socket",i)
	for i in [4,4,3,5,4,3,4,3]:
		game.b.order("buy",i)
	game.save_now()
	for i in [4,3,4,3,2,2,5,1,0,1,0,5,6,6]:
		if d.tiers[i]<2 and d.gold>=game.tier_price(i):
			game.purchase("promote",i)
	for level in 5:
		for i in [2,4,7,5,6,8,0,1,3]:
			if d.build[i]<=level and d.gold>=game.city_price(i):
				game.purchase("build",i)
		for i in [0,2,1,3,5,4]:
			if d.tech[i]<=level and d.gold>=game.tech_price(i):
				game.purchase("tech",i)
	if d.wall<game.b.wall_max-500:
		game.purchase("repair",0)
	for i in [2,5,2,1,0,5,2,2,2,0,0,0,0,5,1,1,1,6]:
		game.b.order("buy",i)
	game.save_now()
	game.reset_field()

func play():
	var b=game.b
	b.start()
	for j in 3300:
		if j%15==0:
			for e in b.enemies:
				if e.boss or e.inside:
					b.order("focus",0)
					b.order("focus",e.id)
					break
			if j>=198 and b.combo>=0 and not b.combo_used:b.order("combo")
			if j>=50 and b.avatar_art>=0 and b.avatar_cd<=0.01:
				if b.order("avatar",2)=="":game.skills_in_wave+=1
			if j>=50:
				for i in [1,2,3,4]:
					if b.cool[i]==0:
						b.order("power",i)
			if j>=159 and b.cool[0]==0:
				if b.order("power",0)=="":
					game.wave_gaze=true
					used_theo+=1
			if j>=132 and b.cool[6]==0:
				b.order("power",6)
			if b.wall<b.wall_max*0.7 and b.reserve>0:
				b.order("reserve")
		for e in b.events:
			if e.type=="heerbann":
				assisted=true
		b.events.clear()
		b.step(1.0/30)
		if b.phase!="fight":
			break
	return b.phase=="win" and b.kills==b.total

func gaze_check():
	var b=game.Sim.new()
	for w in [1,5,7,10,15,20,35,70,98,100]:
		b.setup({"wave":w,"men":[]})
		var first=b.enemies[0]
		b.start()
		var p={}
		if b.order("power",0)!="" or b.gaze!=5 or b.order("power",0)=="":
			return false
		for u in b.enemies:
			p[u.id]=u.pos
		for i in 150:
			b.step(1.0/30)
			for u in b.enemies:
				if not p.has(u.id): p[u.id]=u.pos
				if p[u.id]!=u.pos:
					return false
		if b.gaze!=0 or b.remaining!=b.total or b.wall!=1500 or b.keep!=930:
			return false
		b.step(1.0/30)
		if first.pos==p[first.id]:
			return false
	return true

func _initialize():
	if not gaze_check():
		fail("Theo")
		return
	game.randomizer.seed=538321
	game.d=game.blank_profile()
	game.reset_field()
	var last_only=OS.get_cmdline_user_args().has("--tail")
	var count=0
	for w in range(1,1001):
		if last_only and w in range(126,751):continue
		if last_only and w==751:
			game.d.wave=w
			game.reset_field()
			print("Partial run · skipped waves 126 through 750")
		count+=1
		train()
		var troops=game.b.roster().size()
		if not play():
			fail("wave %d · %d/%d enemies · %s"%[w,game.b.kills,game.b.total,game.b.phase])
			return
		game.reward()
		var saved=game.validate(game.disk(game.slpath(1)))
		if saved.is_empty() or saved.wave!=w+1 or saved.best!=w:
			fail("save on wave %d"%w)
			return
		print("Wave %d · %d kills · %d/%d troops · %d gold · %.1f s"%[w,game.b.kills,game.b.roster().size(),troops,saved.gold,game.b.t])
		game.d=saved
		game.reset_field()
	if not game.d.complete or used_theo!=count or not assisted:
		fail("missing victory, Dackelblick or Heerbann")
		return
	print("OK · %d waves · %d saves · %d kills · Theo × %d · Heerbann"%[count,count,game.d.kills,used_theo])
	game.free()
	quit(0)

