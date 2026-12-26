extends "res://four.gd"
const R=preload("res://game/realms.gd")
const JOURNEYS=["front","deep","worldboss"]
const FIVEMENU=["lands","capital","avatar","elite","titan","bonds","dog","dungeon","forge","stable","guild","quests"]
var kingdom=0
var site5=0
var tower5=0
var story5=0
var titan5=0
var tome5=0
var roster5=0
var medal5=0
var rune5=0
var view5=0
var mapmode5=false
var movie5=-1.0
var movie_cue=0
var notice5=""
var after5=""
var previous5=""
var expedition5=""
var local_wins=0
var roll5=0
var training5=0
var alias_box:LineEdit
var scenario5=""
var report5=""
var wander5=0.0
var r5:
	get:return d.realm
func validate(x):
	var p=super.validate(x)
	if p.is_empty():return p
	p.realm=R.parse(x.get("realm",{}),p.best)
	if p.complete and p.wave<=1000:
		p.complete=false
		p.endless=false
		p.prestige_ready=true
	return p
func ensure5():
	if !d.has("realm"):d.realm=R.blank(d.best)
func choose_slot(i):
	super.choose_slot(i)
	harvest5()
func harvest5():
	var r=r5
	var before=R.now()
	var ticks=clampi(int((before-r.stamp)/300.0),0,96)
	if ticks>0:
		var goods=R.income(r)
		var gold5=ticks*(2+int(goods[0]/4.0))
		var gems5=int(ticks*goods[2]/12.0)
		b.gold=mini(99999999,b.gold+gold5)
		d.gold=b.gold
		d.gems=mini(99999999,d.gems+gems5)
		r.stone+=ticks*goods[1]
		r.stamp=before
		notice5="Vorräte aus der Nacht · %d Gold, %d Stein, %d Kristalle"%[gold5,ticks*goods[1],gems5]
	R.reset_jobs(r)
	save_now()
func _ready():
	super._ready()
	alias_box=LineEdit.new()
	add_child(alias_box)
	alias_box.visible=false
	alias_box.max_length=16
	alias_box.alignment=HORIZONTAL_ALIGNMENT_CENTER
	alias_box.add_theme_font_override("font",SANS)
	alias_box.add_theme_font_size_override("font_size",27)
	alias_box.position=Vector2(161,167)
	alias_box.size=Vector2(330,68)
	alias_box.text_submitted.connect(func(_value):action("new:name"))
	if notice5:toast(notice5,4.7)
func config():
	ensure5()
	var c=super.config()
	var r=r5
	var power=R.mods(r)
	c.threat=mini(d.wave,100)+maxi(mini(500,d.wave)-100,0)*0.13+maxi(0,d.wave-500)*0.045
	c.atk*=1.0+power[0]*0.01
	c.life*=1.0+power[1]*0.01
	c.magic*=1.0+power[2]*0.01
	c.talents=r.talents.map(func(a):return a>0)
	c.divine=r.theo>=100 or trial=="sandbox"
	c.elite=r.crew.duplicate()
	c.veterans=r.vets.duplicate()
	c.titan=titan5 if trial=="worldboss" else -1
	c.combo=r.pair
	c.climate=r.climate if trial=="sandbox" else (-1 if trial!="deep" else roll5%5)
	c.night=(r.cycle==2 if r.cycle else d.wave%4==0) if trial=="sandbox" else (d.wave%4==0 or trial=="deep")
	c.aptitude=minf(6.0,1.0+minf(2.0,R.level(r)*.011)+minf(2.0,r.training[r.move]*.035)+.08*r.city[1]+.2*r.spec+(.3 if R.AFFINITY[r.job]==r.move else 0.0))
	c.avatar_art=r.job%10
	return c
func reset_field():
	training5=0
	super.reset_field()
func save_now():
	ensure5()
	super.save_now()
func begin_trial(which):
	if which in ["arena","sandbox"]:
		super.begin_trial(which)
		if trial=="sandbox":
			r5.theo=250
			r5.city.fill(5)
			r5.pets.fill(1)
			r5.wins=maxi(r5.wins,10)
			r5.dungeons=maxi(r5.dungeons,2)
			r5.talents.fill(1)
			r5.pair=5
			r5.bonds.fill(1)
			reset_field()
		return
	if trial or visiting or coop.role!="" or b.phase!="prep":
		toast("Beende vor einem Ausfall die gemeinsame Wacht.")
		return
	save_now()
	original=d.duplicate(true)
	trial=which
	d.complete=false
	d.endless=true
	d.wall=1500+350*d.tech[0]
	match which:
		"front":
			d.wave=1+int(site5*.84)+(4 if site5%10==9 else 0)
			d.map=[0,1,2,3,4,5,6,0,1,5,1,3][kingdom%12]
			scenario5=R.land_name(site5)
		"deep":
			roll5=randomizer.randi_range(0,59999)
			d.wave=mini(1000,1+r5.dungeons*2+roll5%4)
			d.map=int(roll5/5.0)%7
			scenario5=["Die versunkene Halle","Das Grab des Königs","Der gläserne Schlund","Der Brunnen der Toten","Die Kristallgruft","Der vergessene Pfad"][roll5%6]+" · Ebene "+num(r5.dungeons+1)
		"worldboss":
			d.wave=[5,14,24,41,66,100][titan5]
			d.map=[2,6,0,5,1,3][titan5]
			scenario5=Sim.TITANS[titan5]
	fresh()
	report5=""
	toast(scenario5,3.8)
func leave_trial():
	if trial not in JOURNEYS:
		super.leave_trial()
		return
	var before=trial
	trial=""
	d=original
	original={}
	fresh()
	show_page("five_"+{"front":"lands","deep":"dungeon","worldboss":"titan"}[before])
func resolve5(p):
	var r=p.realm
	R.reset_jobs(r)
	r.wins+=1
	r.xp+=35+mini(300,b.kills)+15*training5
	r.training[r.move]+=training5
	r.theo=mini(250,r.theo+1+int(r.city[6]/3.0))
	r.rep+=(5+r.city[4])*(2 if trial!="" else 1)
	for tt in [r.daily,r.weekly]:
		tt[0]+=1
		tt[1]+=b.kills
	var living=b.elite_survivors()
	for j in 10:
		if living[j]>0:r.vets[j]+=1
	if r.egg>0 and R.now()>=r.egg:
		r.egg=0
		r.pets[3]=1
	var income5=R.income(r)
	p.gold+=income5[0]
	p.gems+=income5[2]
	r.stone+=income5[1]+3
	if r.wins%4==0:r.runes[r.wins%3]+=1
	if r.wins%5==0 and 1 in r.hold and r.raider<0:
		var start=(r.wins*11)%500
		for j in 500:
			var dest=(start+j)%500
			if r.hold[dest]:
				r.raider=dest
				break
	p.gold=mini(99000000,p.gold)
	p.gems=mini(99000000,p.gems)
func reward():
	if trial in ["arena","sandbox"]:
		super.reward()
		return
	if trial in JOURNEYS:
		dig=""
		var p=original
		var r=p.realm
		match trial:
			"front":
				var defending=r.hold[site5]
				r.hold[site5]=1
				if r.raider==site5:r.raider=-1
				p.gold+=60 if defending else 130
				r.stone+=12
				report5=("Angriff zurückgeschlagen · 60 Gold" if defending else "Gebiet befreit · 130 Gold")+" und 12 Stein"
			"deep":
				r.dungeons+=1
				var part=roll5%9
				if 0 in r.parts and r.parts[part]:part=r.parts.find(0)
				var gem=roll5%3
				r.runes[gem]+=1
				if r.parts[part]:
					p.gems+=6
					report5="Doppelter Fund · 6 Kristalle"
				else:
					r.parts[part]=1
					report5=R.GEAR[int(part/3.0)][part%3]
				report5+=" und Rune · "+R.RUNES[gem]
			"worldboss":
				var prize=18+5*titan5 if !r.trophies[titan5] else 4
				r.trophies[titan5]+=1
				p.gems+=prize
				r.runes[titan5%3]+=2
				report5=num(prize)+" Kristalle und zwei Runen"
		p.kills+=b.kills
		resolve5(p)
		if write_disk(slpath(slot),p):slot_data[slot-1]=p.duplicate(true)
		else:status_save="Der Ausfall konnte nicht gespeichert werden."
		return
	var raid=r5.raider
	# Progress is granted once alongside the campaign reward.
	resolve5(d)
	if raid>=0:
		r5.hold[raid]=0
		r5.raider=-1
	b.gold+=R.income(r5)[0]
	super.reward()
	after5="Stufe %d  ·  Theo %d  ·  %d Stein  ·  Rang %s"%[R.level(r5),r5.theo,r5.stone,R.RANKS[r5.guild]]
	if raid>=0:after5="Verloren · "+R.land_name(raid)+"   ·   Du kannst es zurückerobern."
	elif r5.raider>=0:after5="Angriff auf "+R.land_name(r5.raider)+" · Verteidige es vor dem nächsten Sieg!"
	if OS.has_feature("web"):
		var bridge=JavaScriptBridge.get_interface("RosenOnline")
		if bridge:bridge.wave(b.wave,b.kills,"godot",slot,JSON.stringify(d))
func handle_fx(events):
	super.handle_fx(events)
	for e in events:
		match e.type:
			"divine":
				if !visiting:
					movie5=0
					movie_cue=0
					show_page("five_movie")
					sound.play("portal")
					sound.play("bossintro")
					sound.say(0,"Seit Anbeginn der Zeit fürchteten selbst die Götter seine Rückkehr.")
			"avatar":training5+=1
			"combo":
				if b.combo>=0:
					toast(Sim.PAIRS[b.combo],2.7)
					sound.play("heerbann" if b.combo==5 else "portal")
			"plate":sound.play("impact")
func _process(real):
	super._process(real)
	if !is_up:return
	if is_instance_valid(alias_box):alias_box.visible=page=="five_avatar"
	if page=="five_movie":
		movie5+=minf(real,.16)
		if movie5>=3.9 and movie_cue==0:
			movie_cue=1
			sound.play("impact")
			sound.say(0,"Den Bezwinger der Drachen. Den Vernichter der Welten.")
		if movie5>=7.4 and movie_cue==1:
			movie_cue=2
			sound.play("horn")
			sound.play("puppy")
			sound.say(0,"Theo! Der göttliche Weltenverschlinger.")
		if movie5>=10.3 and movie_cue==2:
			movie_cue=3
			sound.play("bark")
		if movie5>=13.3:finish_movie()
	wander5+=real
	if wander5>=1.0 and b.phase=="prep" and !trial and !visiting:
		wander5=0
		if R.now()-r5.stamp>=300:harvest5()
		if (r5.return_at>0 and R.now()>=r5.return_at) or (r5.egg>0 and R.now()>=r5.egg):
			collect5()
func collect5():
	var r=r5
	var msg=""
	if r.return_at>0 and R.now()>=r.return_at:
		var pay=(1+r.route)*(100+r.city[7]*35)
		r.voyages+=1
		b.gold+=pay
		d.gems+=2+r.route*2
		r.runes[r.route]+=1
		r.return_at=0
		msg="Handelsschiff zurück · %d Gold, %d Kristalle und eine Rune"%[pay,2+r.route*2]
	if r.egg>0 and R.now()>=r.egg:
		r.pets[3]=1
		r.egg=0
		msg+="  Dein Drache ist geschlüpft!"
	if msg:
		save_now()
		toast(msg,4.5)
func finish_movie():
	movie5=-1
	page=""
	hold=""
	target=-1
	sound._stop_tts()
func _input(e):
	if is_instance_valid(alias_box) and alias_box.visible:
		if e is InputEventMouseButton and alias_box.get_rect().has_point(e.position):return
		if e is InputEventKey and alias_box.has_focus() and e.keycode!=KEY_ESCAPE:return
	super._input(e)
func close_page():
	if page=="five_movie":finish_movie()
	elif page=="five_combat" or page=="five_realm":page=""
	elif page.begins_with("five_"):
		if is_instance_valid(alias_box):alias_box.release_focus()
		page="five_realm"
		hold=""
	else:super.close_page()
func commit5(text5="",reset=true):
	d.gold=b.gold
	if reset:reset_field()
	save_now()
	if text5:toast(text5)
func pay5(price,stone=0,gems=0):
	if b.gold<price or d.gems<gems or r5.stone<stone:
		toast("Dir fehlen "+("Gold" if b.gold<price else "Stein" if r5.stone<stone else "Kristalle")+".")
		return false
	b.gold-=price
	d.gold=b.gold
	d.gems-=gems
	r5.stone-=stone
	return true
func begin_show5():
	if trial or visiting or coop.role!="":
		toast("Starte das Finale in einer Einzelpartie.")
		return
	test_wave=5
	test_foe=-1
	test_wall=false
	begin_trial("sandbox")
	if trial!="sandbox":return
	start_battle()
	notice_t=0
	issue("divine")
func action(id):
	if !id.begins_with("new:"):
		super.action(id)
		return
	if visiting:return
	var cmd=id.get_slice(":",1)
	var j=int(id.get_slice(":",2))
	var r=r5
	if page=="five_movie" and cmd!="skip":return
	sound.play("click")
	match cmd:
		"skip":finish_movie()
		"combat":show_page("five_combat")
		"cast":
			if b.phase!="fight":return
			page=""
			issue("avatar",r.move)
		"pair","god","plate":
			if b.phase!="fight":return
			page=""
			issue({"pair":"combo","god":"divine","plate":"armor"}[cmd],j)
		"exit":leave_trial()
		"moviedemo":begin_show5()
		_:
			if b.phase!="prep":return
			if trial and cmd not in ["move","combos","hire","elite","bonds","realm","job","special","name","avatar","stable","weather","cycle","pet","mount","dog","ability"]:return
			orders5(cmd,j,r)
func orders5(cmd,j,r):
	if cmd=="realm" or cmd in FIVEMENU:
		if cmd=="avatar":alias_box.text=r.nick
		if cmd=="lands" and r.raider>=0:
			site5=r.raider
			kingdom=int(site5/10.0)
		if cmd in ["quests","guild"]:R.reset_jobs(r)
		show_page("five_"+cmd)
		return
	match cmd:
		"name":
			r.nick=alias_box.text.strip_edges().left(16)
			if !r.nick:r.nick="Wanderer"
			alias_box.text=r.nick
			alias_box.release_focus()
			commit5("Willkommen, "+r.nick+"!",false)
		"job":
			r.job=j
			r.spec=0
			commit5()
		"special":
			r.spec=j
			commit5()
		"move":
			if j>=2 and !r.city[1] and !trial:toast("Errichte eine Akademie in deiner Hauptstadt.");return
			r.move=j
			commit5()
		"land":
			kingdom=posmod(kingdom+j,50)
			site5=kingdom*10
		"position":site5=kingdom*10+j
		"march":
			if r.hold[site5] and r.raider!=site5:toast("Dieses Gebiet gehört bereits zum Orden.");return
			if site5%10>0 and !r.hold[site5-1] and r.raider!=site5:toast("Sichere zuerst den vorherigen Ort im Reich.");return
			begin_trial("front")
		"tower":tower5=j
		"plot":
			var prev=r.capital[tower5]
			var other=r.capital.find(j)
			if other>=0:r.capital[other]=prev
			r.capital[tower5]=j
			commit5("Bauplatz gewählt",false)
		"build":
			var n=r.city[tower5]
			if n>=5:toast("Voll ausgebaut");return
			if !pay5(70+65*n,10+8*n):return
			if r.capital[tower5]<0:
				for k in 10:
					if !r.capital.has(k):
						r.capital[tower5]=k
						break
			r.city[tower5]+=1
			sound.play("coin")
			commit5(R.BUILD[tower5]+" · Stufe "+num(n+1))
		"swap":
			if !r.city[3]:toast("Baue zunächst den Marktplatz.");return
			if !pay5([110,160][j]-10*r.city[3]):return
			if j==0:r.stone+=15
			else:d.gems+=2
			commit5("Handel abgeschlossen",false)
		"voyage":
			if !r.city[7] or r.return_at>0:return
			if !pay5(35,4):return
			r.route=j
			r.return_at=R.now()+[60,600,3600][j]
			commit5("Das Handelsschiff legt ab.",false)
		"hatch":
			if !r.city[2] or r.pets[3] or r.egg:return
			if !pay5(90,5,3):return
			r.egg=R.now()+60
			commit5("Das Drachenei wird gewärmt.",false)
		"pet":
			if !r.pets[j] and j==3:toast("Brüte zuerst im Drachenhort ein Ei aus.");return
			if !r.pets[j] and !pay5(110,0,2):return
			r.pets[j]=1
			r.pet=j
			commit5("Begleiter · "+R.PETS[j])
		"mount":
			if (j==1 and r.wins<3) or (j==2 and r.dungeons<2) or (j==3 and !r.pets[3]):
				toast("Dieses Reittier ist noch gesperrt.");return
			r.mount=j
			commit5()
		"weather":
			r.climate=posmod(r.climate+2,6)-1
			commit5()
		"cycle":
			r.cycle=(r.cycle+1)%3
			commit5()
		"hire":
			if !r.city[0] and !trial:toast("Errichte zuerst eine Taverne in der Hauptstadt.");return
			if r.crew[j]>=2:toast("Beide Plätze belegt.");return
			if !trial and !pay5(R.price(r,j)):return
			r.crew[j]+=1
			commit5(Sim.ELITE[j]+" · "+R.REGIMENT[j]+" tritt an.")
		"giant":titan5=j
		"challenge":begin_trial("worldboss")
		"descent":begin_trial("deep")
		"story":story5=j
		"combos":
			if !R.available(d,j) and !trial and !r.bonds[j]:toast(R.JOBS[j]);return
			r.bonds[j]=1
			r.pair=j
			commit5("Gemeinsamer Angriff · "+Sim.PAIRS[j])
		"ability":
			if r.theo<R.UNLOCK[j]:toast("Theo benötigt Stufe "+num(R.UNLOCK[j]));return
			r.talents[j]=1-r.talents[j]
			commit5()
		"stock":r.set_id=j;commit5()
		"gem":rune5=j
		"socket":
			if r.sockets[j]>=0:
				r.runes[r.sockets[j]]+=1
				r.sockets[j]=-1
			elif r.runes[rune5]>0:
				r.runes[rune5]-=1
				r.sockets[j]=rune5
			else:toast("Runen findest du in Dungeons und auf Seereisen.");return
			commit5()
		"rank":
			if r.guild>=8:return
			if r.rep<R.REP[r.guild+1] or !r.city[4]:toast("Du brauchst das Gildenhaus und genügend Ansehen.");return
			r.guild+=1
			commit5("Willkommen im Rang "+R.RANKS[r.guild]+"!")
		"badgepage":medal5=posmod(medal5+j,10)
		"badge":
			if r.badges[j] or R.totals(d)[medal5]<R.GOALS[medal5][j%10]:return
			r.badges[j]=1
			d.gems+=2
			commit5("+2 Kristalle",false)
		"errand":
			R.reset_jobs(r)
			var period=r.daily if j<2 else r.weekly
			var goal5=[1,30,8,300][j]
			if period[2+j%2] or period[j%2]<goal5:return
			period[2+j%2]=1
			var bonus=3 if j<2 else 12
			d.gems+=bonus
			r.rep+=bonus*3
			commit5("+%d Kristalle · +%d Ansehen"%[bonus,bonus*3],false)
