extends "res://five.gd"
const E=preload("res://game/empire.gd")
const EX6=["butcher","demo","last","rogue","reverse","attack","recap","pirate","lab","guard"]
const MENUS6=["hub","palace","atlas","embassy","guardians","smith","garden","modes","house","pass","env","chronicles","district"]
const ARC6=["Theos Urteil","Wurstheim in Gefahr","Die gestohlene Leberwurst","Die Rückkehr des Kaisers"]
var nation6=0
var folk6=0
var book6=0
var ingot6=0
var rune6=0
var weapon6=0
var beast6=0
var theatre6=-1
var crisis6=-1
var company6=0
var steps6=0
var gifts6=[0,0,0]
var offers6=[]
var reply6=""
var movie6=0.0
var beat6=0
var hero6:LineEdit
var code6:LineEdit
var paid6=false
var loss6=false
var old6=""
var e6:
	get:return d.empire
func validate(x):
	var p=super.validate(x)
	if !p:return p
	p.empire=E.parse(x.get("empire",{}))
	E.reconcile(p)
	return p
func ensure6():
	if !d.has("empire"):d.empire=E.blank()
func config():
	ensure6()
	var c=super.config()
	var e=e6
	c.siege6=trial not in ["arena","sandbox","last","deep","worldboss"]
	c.dog6=r5.theo
	c.sea6=trial=="pirate"
	c.roses6=e.roses
	c.nemesis6=e.nemesis if e.revenge>0 and d.wave>=e.revenge and !trial else 0
	if trial=="sandbox":c.roses6=8
	if trial in ["demo","butcher"]:
		c.butcher6=true
		c.duel6=true
		c.threat=3
		c.difficulty=1
		c.talents.fill(true)
	if trial in ["attack","reverse"]:c.reverse6=true
	if trial in ["rogue","last"]:
		c.atk*=1.0+.35*gifts6[0]
		c.life*=1.0+.40*gifts6[1]
		c.magic*=1.0+.5*gifts6[2]
	if trial=="lab":
		c.sandbox=true
		c.dog6=250
		c.divine=true
		c.roses6=8
		c.foe=test_foe
		if theatre6>=0:c.season6=theatre6
		if crisis6>=0:c.hazard6=crisis6
	if trial=="pirate":c.hazard6=1
	if trial=="recap":c.hazard6=2
	if !trial and e.hard:
		c.build=c.build.duplicate()
		c.build[5]=0
	if trial not in ["reverse","attack","last","lab","demo","rogue"]:E.upgrades(c,e)
	if trial=="guard":c.hazard6=5
	return c
func reset_field():
	super.reset_field()
	loss6=false
	if !trial and !visiting:
		E.reconcile(d)
		bind6()
func bind6():
	var seen={}
	var e=e6
	for u in b.units:
		if u.temp or u.has("veteran6"):continue
		for a in e.line:
			if a.kind!=u.kind or seen.has(a.id):continue
			seen[a.id]=true
			u.veteran6=a.id
			var boost=1.0+.06*a.rank+.05*a.kit+.02*int(a.affinity in [0,3,5])
			u.dmg=roundi(u.dmg*boost)
			u.max_hp=roundi(u.max_hp*boost)
			u.hp=mini(u.max_hp,roundi(u.hp*boost))
			break
func save_now():
	ensure6()
	if !trial and !visiting and b.phase=="prep" and !d.complete:
		d.men=b.roster()
		E.reconcile(d)
	super.save_now()
func start_battle():
	if b.phase=="prep" and !trial and e6.hard and !visiting and page!="six_confirm":
		show_page("six_confirm")
		return
	if page=="six_confirm":page=""
	if !trial and !visiting:b._roll6=e6.line
	super.start_battle()
	if trial=="attack":b.essence6+=minf(43.0,R.owned(r5)*.8)
func issue(op,i=0,p=Vector2.ZERO):
	var was_buy=op=="buy" and !visiting and !trial
	var initial=b.units.size()
	super.issue(op,i,p)
	if was_buy and b.units.size()>initial:
		var newbie=b.units.back()
		if b.phase=="fight":
			e6.line.append(E.fighter(e6.next,newbie.kind))
			e6.next+=1
		if e6.line:newbie.veteran6=e6.line.back().id
func _ready():
	super._ready()
	hero6=line6(733,294,665,66,23)
	hero6.placeholder_text="Name deiner Waffe"
	code6=line6(229,567,1131,68,1400)
	code6.placeholder_text="HEIM6-Code aus Heimweg einfügen"
func line6(x,y,w,h,limit):
	var f=LineEdit.new()
	add_child(f)
	f.position=Vector2(x,y)
	f.size=Vector2(w,h)
	f.max_length=limit
	f.add_theme_font_override("font",SANS)
	f.add_theme_font_size_override("font_size",25)
	f.visible=false
	f.alignment=HORIZONTAL_ALIGNMENT_CENTER
	return f
func _input(event):
	for box in [hero6,code6]:
		if box and box.visible:
			if event is InputEventMouseButton and box.get_rect().has_point(event.position):return
			if event is InputEventKey and box.has_focus() and event.keycode!=KEY_ESCAPE:return
	super._input(event)
func _process(real):
	super._process(real)
	if !is_up:return
	if hero6:hero6.visible=page=="six_smith"
	if code6:code6.visible=page=="six_pass"
	if page=="six_scene":
		movie6+=minf(real,.16)
		if movie6>=3.8 and beat6==0:
			beat6=1
			sound.say(0,"Theo, hör mir zu. Wir können das diplomatisch lösen.")
		if movie6>=7.0 and beat6==1:
			beat6=2
			sound.play("bark")
		if movie6>=8.6 and beat6==2:
			beat6=3
			sound.play("bossintro")
		if movie6>=12.0:finish6()
	if b.phase=="loss" and !loss6 and !visiting and !trial and e6.hard:
		loss6=true
		for a in e6.line:E.honor(e6,a)
		e6.line=[]
		d.men=[]
		d.gold=maxi(180,d.gold)
		d.wall=1500+350*d.tech[0]
		save_now()
func close_page():
	if page=="six_scene":finish6();return
	if !page.begins_with("six_"):
		super.close_page()
		return
	hero6.release_focus()
	code6.release_focus()
	if page in ["six_hub","six_orders","six_confirm"]:page=""
	elif page=="six_env":page="six_modes"
	elif page=="six_embassy":page="six_atlas"
	elif page=="six_palace" and old6=="direct":page="";old6=""
	else:page="six_hub"
	hold=""
func finish6():
	sound._stop_tts()
	page=""
	hold=""
	start_battle()
func save6(msg="",recalc=true):
	commit5(msg,recalc)
func begin6(kind):
	if trial or visiting or coop.role!="" or b.phase!="prep":
		toast("Hierfür brauchst du eine Einzelpartie in der Vorbereitung.")
		return
	save_now()
	original=d.duplicate(true)
	trial=kind
	d.endless=true
	d.complete=false
	d.map=2 if kind in ["butcher","demo","recap"] else 5
	d.wall=1500+350*d.tech[0]
	d.wave=mini(250,1+int(d.wave*.4))
	steps6=1
	paid6=false
	gifts6=[0,0,0]
	match kind:
		"butcher","demo":
			d.wave=6
			r5.theo=250
			d.men=blank_profile().men
			d.gold=1000
			r5.talents.fill(1)
			r5.bonds.fill(1)
			r5.pair=5
		"reverse","attack":d.wave=1
		"last","rogue":
			d=blank_profile()
			ensure6()
			ensure5()
			ensure4(d)
			d.endless=true
			d.gold=180 if kind=="last" else 350
		"lab":
			d.wave=test_wave
			d.gold=999999
			d.gems=999999
			r5.theo=250
			if company6==1:d.men=[]
			if company6==2:r5.crew.fill(1)
			if company6==3:
				d.men=blank_profile().men
				r5.crew.fill(0)
				for k in [4,4,5,3,3,2,1,1]:d.men.append([k,1.0,0,0])
		"recap":d.wave=1+book6*3
		"guard","pirate":
			d.wave=2+nation6
			if kind=="pirate":d.map=5
			if company6>0:
				for j in 3:d.men.append([3,1.0,0,0])
	fresh()
	if kind in ["butcher","demo"]:
		page="six_scene"
		movie6=0.0
		beat6=0
		sound.play("portal")
		sound.say(0,"Der Metzger der Verdammnis hat die letzte Leberwurst gestohlen.")
	elif kind in ["reverse","attack"]:start_battle()
func leave_trial():
	if trial not in EX6:
		super.leave_trial()
		return
	var before=trial
	trial=""
	d=original
	original={}
	fresh()
	page="six_"+("palace" if before in ["demo","butcher"] else "district" if before=="recap" else "embassy" if before in ["pirate","guard"] else "modes")
func reward():
	if trial not in EX6:
		if !trial:
			var live={}
			for unit in b.units:
				if unit.hp>0:live[unit.get("veteran6",0)]=true
			var ok=[]
			for a in e6.line:
				if live.has(a.id):ok.append(a)
				else:E.honor(e6,a)
			e6.line=ok
			if e6.hard:initial_men=[]
			var coins=d.gold
			E.aftermath(d,b)
			b.gold+=d.gold-coins
			if e6.hard:e6.record[6]+=1
		super.reward()
		if !trial:
			E.reconcile(d)
			save_now()
		return
	if paid6:return
	paid6=true
	var e=original.empire
	reply6="Übung beendet. Dein Feldzug bleibt erhalten."
	match trial:
		"last","rogue":
			var id6=3 if trial=="last" else 5
			e.record[id6]=maxi(steps6,e.record[id6])
			reply6="Etappe "+num(steps6)+" gewonnen."
			if steps6==(5 if trial=="last" else 7):
				e.taler+=40
				reply6="Serie geschafft! Du bekommst 40 Leberwursttaler."
			else:
				var all6=range(6)
				all6.shuffle()
				offers6=all6.slice(0,3)
		"reverse","attack":
			var mode6=4 if trial=="reverse" else 7
			e.record[mode6]+=1
			e.taler+=15
			reply6="Die Bastion ist gefallen. Du erhältst 15 Leberwursttaler."
		"butcher":
			e.taler+=100 if !e.metzger else 20
			e.chap=3
			e.metzger+=1
			original.realm.theo=mini(250,original.realm.theo+15)
			reply6="Die Leberwurst ist zurück! Theo erhält 15 Stufen. Siege über den Metzger · "+num(e.metzger)
		"demo":reply6="Theo hat die Leberwurst gerettet. Im Hofstaat wartet die echte Jagd auf dich."
		"recap":
			e.layers[book6]=0
			reply6=E.KING[book6]+" zurückerobert. Die Bewohner kehren zurück."
		"pirate","guard":
			if trial=="pirate":
				var profit=180+(150 if company6==0 else 0)
				if e.roses>=6:profit*=2
				original.gold+=profit
				e.trades+=1
				e.sea+=1
				reply6="Die Piraten ziehen ab. Deine Karawane bringt "+num(profit)+" Gold."
			else:
				e.raid=-1
				e.enmity=maxi(0,e.enmity-3)
				e.deals[nation6]=3
				e.orders+=1
				original.realm.hold[R.district_start(nation6)*10]=1
				reply6=R.LANDS[nation6]+" schwört dir Lehnstreue."
	if trial not in ["demo","lab"]:
		if write_disk(slpath(slot),original):slot_data[slot-1]=original.duplicate(true)
		else:status_save="Der Sieg konnte nicht gesichert werden."
func onward6(idx):
	d.men=b.roster()
	d.gold=0 if trial=="last" else b.gold+70
	d.wall=maxi(1,b.wall)
	d.wave+=1
	steps6+=1
	paid6=false
	if idx>=0:
		match idx:
			0,1,2:gifts6[idx]+=1
			3:
				for i in 2:d.men.append([4,1.0,0,0])
			4:d.wall=1500
			5:d.gold+=350
	fresh()
func action(id):
	if !id.begins_with("six:"):
		if trial=="last" and b.phase=="fight" and id.begins_with("buy:"):return
		if trial in ["demo","butcher","reverse","attack"] and id in ["retryask","retry"]:leave_trial();return
		if trial in ["rogue","last"] and id in ["retryask","page:recruit"] and b.phase=="fight":return
		super.action(id)
		return
	var cmd=id.get_slice(":",1)
	var j=int(id.get_slice(":",2))
	sound.play("click")
	match cmd:
		"endfilm":finish6()
		"return":leave_trial()
		"orders":show_page("six_orders")
		"dog6","rally6","horde6":
			page=""
			issue(cmd,j)
		"next":onward6(j)
		"go":start_battle()
		_:
			if visiting or trial or b.phase!="prep":return
			prepare6(cmd,j)
func prepare6(cmd,j):
	var e=e6
	if cmd in MENUS6:
		old6="direct" if !page and cmd=="palace" else ""
		if cmd=="pass":code6.text=""
		if cmd=="guardians":folk6=0
		if cmd=="env":test_wave=clampi(d.wave,1,1000)
		show_page("six_"+cmd)
		return
	match cmd:
		"play":begin6(["demo","butcher","last","rogue","reverse","attack","lab","recap","pirate","guard"][j])
		"arc":
			if e.chap==0:
				e.chap=1
				e.taler+=15
				save6("Der Außenminister gibt dir 15 Taler für die Suche.")
			elif e.chap==1:
				if e.taler<25:toast("Dir fehlen Leberwursttaler.");return
				e.taler-=25
				e.chap=2
				save6("Die Spur führt zum schwarzen Schlachthof.")
			else:begin6("butcher")
		"feed":
			if e.taler<10 or r5.theo>=250:toast("Du brauchst 10 Taler und Theo unter Stufe 250.");return
			e.taler-=10
			r5.theo=mini(250,r5.theo+5)
			save6("Theo hat seine Portion verdrückt.")
		"levy":
			if !pay5(200):return
			e.taler+=10
			save6("10 Leberwursttaler geprägt.")
		"realm":
			nation6=j
			page="six_embassy"
		"province":
			kingdom=R.district_start(nation6)+j
			site5=kingdom*10
			page="five_lands"
		"treat":
			if nation6==29:
				page="six_palace"
				return
			if e.deals[nation6]==1:toast("Das Bündnis steht.");return
			if !pay5(75+e.enmity*10):return
			e.deals[nation6]=1
			if e.raid==nation6:e.raid=-1
			e.enmity=maxi(0,e.enmity-2)
			save6("Bündnis geschlossen · +2,5 % Angriff")
		"war":
			if e.deals[nation6]!=2:e.deals[nation6]=2;e.enmity=mini(30,e.enmity+2)
			save6("Der Krieg beginnt.")
			begin6("guard")
		"assign":
			if e.deals[nation6]!=3:toast("Nur in einem Vasallenstaat möglich.");return
			e.ruler[nation6]=(e.ruler[nation6]+1)%4
			save6()
		"convoy":
			company6=j
			begin6("pirate")
		"folk":folk6=posmod(folk6+j,maxi(1,e.line.size()))
		"medal":
			if folk6>=e.line.size():return
			var f=e.line[folk6]
			if f.rank>=4 or f.xp<E.XP[f.rank+1]:toast("Noch zu wenig Einsätze.");return
			f.rank+=1
			save6(E.name_of(f)+" · "+E.LEVELS[f.rank])
		"kit":
			if folk6>=e.line.size() or e.line[folk6].kit>=4 or !pay5(85):return
			e.line[folk6].kit+=1
			save6("Neue Rüstung angelegt")
		"metal":ingot6=j
		"essence":rune6=j
		"forge":
			if e.crafted.size()>=16 or e.steel[ingot6]<1:toast("Lager voll oder Material fehlt.");return
			if !pay5(60,2):return
			var name6=hero6.text.strip_edges().left(23)
			if !name6:name6=E.ESSENCE[rune6]+"klinge"
			e.steel[ingot6]-=1
			e.crafted.append({"name":name6,"mat":ingot6,"rune":rune6,"quality":mini(4,ingot6+int(ingot6==rune6)),"level":0})
			weapon6=e.crafted.size()-1
			e.equipped=weapon6
			hero6.text=""
			save6(name6+" geschmiedet und angelegt")
		"select":weapon6=posmod(weapon6+j,maxi(1,e.crafted.size()))
		"equip","melt","enchant":
			if weapon6>=e.crafted.size():return
			var w=e.crafted[weapon6]
			if cmd=="melt":
				e.steel[w.mat]+=1
				e.crafted.remove_at(weapon6)
				if e.equipped==weapon6:e.equipped=-1
				elif e.equipped>weapon6:e.equipped-=1
				weapon6=0
			if cmd=="equip":e.equipped=weapon6
			if cmd=="enchant":
				if w.level>=6 or !pay5(0,0,2):return
				w.level+=1
			save6()
		"potion":
			if e.potion or !pay5(55,3):return
			e.potion=1
			save6("Vitaltrank · +35 % Leben im nächsten Gefecht")
		"pet":beast6=j
		"tame":
			if e.captures<1 or e.beasts[beast6]>=10:toast("Gewinne einen Kampf für neue Fangspuren.");return
			if !pay5(65+45*beast6):return
			e.captures-=1
			e.beasts[beast6]+=1
			e.wing=mini(3,e.beasts[2])
			save6("Dein Rudel wächst.")
		"fuse":
			if e.beasts.count(0)>1:toast("Zähme erst zwei verschiedene Arten.");return
			if !pay5(70,0,2):return
			var breed6=E.breed(e)
			e.wing=mini(3,e.beasts[2])
			save6(breed6)
		"rose":
			if e.roses>=8 or !pay5(100+e.roses*40,5):return
			e.roses+=1
			save6("Ausbau · "+E.ROSE[e.roses-1])
		"dist":book6=j
		"rebuild":
			if !e.layers[book6]:toast("Dieses Viertel ist sicher.");return
			begin6("recap")
		"season":theatre6=posmod(theatre6+2,5)-1
		"storm":crisis6=posmod(crisis6+2,7)-1
		"party":company6=(company6+1)%4
		"wave":test_wave=clampi(test_wave+j,1,1000)
		"enemy":test_foe=posmod(test_foe+1+j,FOES.size()+1)-1
		"profile":
			opts.detail=j
			Engine.max_fps=[30,50,60][j]
			save_opts()
			toast("Grafikprofil aktiv")
		"mode":
			match j:
				0:
					if d.endless:toast("Wähle für die Kampagne einen freien Platz.");show_page("profile")
					else:page=""
				1:
					if d.endless:page=""
					else:show_page("profile");toast("Freien Platz wählen und Endlos starten.")
				2:page="six_atlas"
				3:begin6("last")
				4:begin6("reverse")
				5:begin6("rogue")
				6:e.hard=1-e.hard;save6("Hardcore aktiv" if e.hard else "Hardcore beendet")
				7:begin6("attack")
				8:prepare6("env",0)
				9:
					if OS.has_feature("web"):toast("LAN-Koop erfordert die installierte Version.");return
					show_page("coop")
		"copy":
			code6.text=E.passport(d)
			code6.grab_focus()
			code6.select_all()
			if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):DisplayServer.clipboard_set(code6.text)
			toast("Reisepass markiert · In Heimweg einfügen")
		"read":
			if E.visit(e,code6.text.strip_edges()):save6("Die Rosen begrüßen "+e.guest)
			else:toast("Ein gültiger HEIM6-Reisepass wird benötigt.")

