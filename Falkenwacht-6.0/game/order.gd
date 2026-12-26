extends Node2D
const Sim=preload("res://game/battle.gd")
const NAMES=["Asgard","Yuna","Liora","Tavia","Herr Oskar","Dolchghule","Wächter"]
const HERO_ART=["asgard","yuna","liora","tavia","oskar","ghoul","guardian"]
const SKILL=["Ruf der Toten","Dolchtanz","Rosenwind","Frostzirkel","Zweites Leben","Schattenstoß","Eiserne Wacht"]
const VOICES=["Kuno, Mats, Hannes, Birk! Herr Oskar, es ist Zeit!","Zwei Klingen. Zwölf Ziele.","Der Wind trägt uns!","Kommt zu mir, meine Freunde!","Ihr dürft euch später ausruhen.","Birk, du nimmst den Großen!","Wir halten das Tor!"]
const LORE=["Kuno, Mats, Hannes, Birk und der Lich Herr Oskar treten durch schwarze Portale. Ab Stufe 50 folgt der Schwarze Heerbann.","Zwei Klingen treffen bis zu zwölf Feinde. Yuna trifft das markierte Ziel zweimal.","Rosenwind stößt die Horde zurück, unterbricht Angriffe und heilt das Heer um 40 %.","Tavia ruft Magier, Heiler und Lanze. Ein Frostkreis lähmt die Gegner am Ziel.","Der Lich ruft bis zu fünf Gefallene zurück. Ist niemand gefallen, heilt er das Heer.","Kuno, Mats, Hannes und Birk fallen dem Gegner in den Rücken. Ein Dolchhagel trifft die Umgebung.","Drei beseelte Rüstungen halten die Linie. Die Wache repariert Mauer und Bergfried."]
const UNLOCK=[0,2,4,7,10,14,20]
const TROOPS=["Schwert","Lanze","Reiter","Bogen","Magie","Heiler","Bauer"]
const RANKS=[["Schwertkämpfer","Ritter","Paladin"],["Lanzenträger","Pikenier","Königsgarde"],["Reiter","Kavallerist","Drachenreiter"],["Bogenschütze","Armbrustschütze","Eliteschütze"],["Magier","Erzmagier","Elementarmeister"],["Heiler","Priester","Hohepriester"],["Bauer","Miliz","Veteran"]]
const PORTRAIT=["p0","p1","p2","p3","p4","heal","farm"]
const ROLES=["Schützt die Front mit dem Schild","Stoppt Anstürme auf Distanz","Flanke und Sturmangriff","Beschuss vom Wehrgang","Flächenschaden, trifft Flieger","Heilt verwundete Truppen","Verdient Gold nach dem Sieg"]
const FOES=["Ork","Höllenwolf","Knochenjäger","Oger","Schattenhexer","Höllenfürst","Gargoyle","Moostroll","Nekromant","Rammbock","Riesenspinne","Feuerdrache","Knochenkönig","Knochenwache","Glutkönigin","Belagerungsturm","Tunnelgräber","Leiterträger","Schamane","Schattendämon","Steingolem","Dämonenfürst"]
const BUILDINGS=["Kaserne","Stallungen","Magierturm","Schmiede","Bauernhof","Lazarett","Gildenhaus","Friedhof","Schatzkammer"]
const BENEFIT=["+2 Truppenplätze, +1 Reserve und 7 % mehr Nahkampfschaden.","+15 % Schaden für deine Reiter und Drachenreiter.","+12 % Magie und Heilung. Verstärkt auch deine Zauber.","+10 % Waffenschaden und bessere Funde beim Schmieden.","+20 Gold nach jeder gewonnenen Welle.","+10 % Erholung nach dem Kampf. Rettet einen Teil deiner Gefallenen.","Höhere Prämien für Aufträge und mehr Gold für die Gilde.","+15 % Stärke für beschworene Verbündete.","+5 % Zinsen auf deine Goldreserve, bis zu 50 Gold pro Stufe."]
const TECH=["Mauer","Wachturm","Balliste","Katapult","Burggraben","Pfahlfalle"]
const TECH_ICON=["tower","watch","ballista","catapult","moat","stakes"]
const DESC=["Palisade, Stein, Festung. +350 Mauer und +210 Bergfried.","Trifft Boden- und Luftziele automatisch.","Schwere Bolzen gegen Flieger und Bosse.","Steinsalven gegen dichte Gruppen.","Bremst Bodentruppen vor dem Tor.","Verletzt Eindringlinge am Graben."]
const SCIENCE=["Klingen","Plattenpanzer","Greifenorden","Bogensehnen","Mechanik","Baumeister","Runenschrift","Zeitkristall","Schwarze Rose"]
const SCI_DESC=["Nahkampf +12 %","Leben +15 %","Vierfacher Ansturm","Bogenschaden +15 %","Geschütze +25 %","+200 Mauer je Sieg","Magie +12 %","Zauberzeit −9 %","Zweite Heldenkraft"]
const ZONES=["Rosental","Eislande","Aschenfurt","Dämonenreich","Verlorene Wüste","Elfenwald","Reich der Toten"]
const TERRAIN=["wood","snow","ash","zone0","zone1","zone2","zone3"]
const STORY=[
["Birk hält die Klinke fest, bis die letzte Familie im Hof ist. Dann schiebt Asgard mit ihm den Riegel vor.","Theo kratzt an einer Falltür. Unter den Bohlen liegt die Karte eines Passes, den es seit hundert Jahren nicht mehr gibt.","Ein Pfeil landet vor Yunas Stiefeln. Um den Schaft wickelt sich ein Band mit dem Siegel der Eislande."],
["Im Schnee enden die Spuren vor einer leeren Rüstung. Eine Hand hebt sich zum Gruß.","Tavia lauscht am Eis. Von unten antwortet ein ganzer Chor. Die Melodie kennt Asgard aus seiner Kindheit.","Hinter dem Pass glüht ein Fluss aus Asche. Die Rüstung dreht den Helm. Sie hat ihren Auftrag noch nicht vergessen."],
["Die Glutkönigin bewacht die letzte Brücke. Liora zieht mit dem Wind eine Schneise durch den Rauch.","Herr Oskar liest die Namen auf den Pfeilern. Es sind die Namen der Menschen im Burghof.","Die Brücke führt zum versiegelten Tor. Im Metall fehlt ein Stück in Form einer Rose."],
["Kuno lacht. Eine Rose könne er sicher besorgen. Birk hält ihm bereits die richtige hin.","Hinter dem Tor stehen schwarze Banner. Kein Wind bewegt sie. Dann hört Asgard die erste Trommel.","Die Trommler marschieren zur Wüste. Unter ihren Stiefeln blüht das Land für einen Augenblick auf."],
["Die Sonne brennt auf leere Zisternen. Theo gräbt im Sand und legt eine versiegelte Quelle frei.","Die Quelle zeigt Liora einen Wald aus Glas. Zwischen den Stämmen läuft ein Kind mit einer Nachricht.","Die Nachricht ist nur ein Wort. Heimkehr. Tavia zeichnet es mit der Fingerspitze ins Wasser."],
["Jeder Baum trägt einen Namen der Gefallenen. Zum ersten Mal schweigt Herr Oskar.","Die Wurzeln umschließen das gebrochene Siegel. Mats und Hannes heben es gemeinsam an.","Die Wächter stimmen den alten Eid an. Ihre Stimmen öffnen ein Tor zu den Toten."],
["Aus dem Nebel tritt der Fürst. Er bietet Asgard seine Armee an und verlangt im Gegenzug das Rosental.","Yuna zieht die Messer. Liora greift nach Asgards Hand. Hinter ihnen treten die Gefallenen aus dem Nebel.","Der Fürst kniet vor dem letzten Tor. Theo stellt sich breitbeinig davor. Diesmal bleibt kein einziger Freund zurück."]]
const QUALITY=["Gewöhnlich","Fein","Selten","Episch","Legendär","Mythisch"]
const SETS=["Greif","Dorn","Mond"]
const ITEMS=[["Wachklinge","Stahlpanzer","Bernstein"],["Eisbeißer","Kettenhemd","Sonnenstein"],["Sturmruf","Rosenharnisch","Wolfsauge"],["Nachtschatten","Sternenstahl","Mondträne"],["Yunas Zorn","Aegis der Wacht","Herz des Waldes"],["Ewige Rose","Asgards Mantel","Seele der Nacht"]]
const QUESTS=["Besiege 40 Gegner","Rufe dreimal Theo","Siege in drei Schlachten"]
const GOALS=[40,3,3]
const MEDALS=["Feuertaufe","Dackelblick","Festungsbauer","Blutmond","Ordensmeister","Legende","Heerbann","Retter des Tals","Unbeugsam"]
const BADGES=["Eine Welle halten","Theo dreimal rufen","Mauer auf Stufe 2","7. Nacht bestehen","7 Helden freischalten","Legendären Fund tragen","Asgard auf Stufe 50","Die Kampagne gewinnen","125 Wellen überleben"]
var b=Sim.new()
var d={}
var slot=1
var opts={"music":true,"voice":true,"fx":true,"gore":false,"detail":2,"host":"","user":"","slot":1}
var result={}
var slot_data=[{}, {}, {}]
var status_save=""
var randomizer=RandomNumberGenerator.new()
var wave_gaze=false
var initial_men=[]
func blank_profile(endless=false):
	var v={"v":3,"wave":1,"endless":endless,"complete":false,"gold":350,"wall":1500,"build":[0,0,0,0,0,0,0,0,0],"tech":[0,0,0,0,0,0],"tiers":[0,0,0,0,0,0,0],"research":[0,0,0,0,0,0,0,0,0],"hero":0,"gems":5,"level":[1,1,1,1,1,1,1],"skill":[],"gear":[],"bag":[],"tokens":0,"fortune":0,"men":[[0,1.0,0,0],[0,1.0,0,0],[0,1.0,0,0],[1,1.0,0,0],[1,1.0,0,0],[3,1.0,0,0]],"quest":[0,0,0],"gazes":0,"kills":0,"best":0,"earned":[],"blueprints":0,"map":-1,"form":0}
	for i in 7:
		v.skill.append([0,0,0])
		v.gear.append([[],[],[]])
	return v
func num(n):
	return str(int(n))
func zone():
	if d.endless and d.map>=0:return d.map
	return mini(6,int(((d.wave-1)%100)/15.0))
func story_for(i):
	var n=((d.wave-1)%100)-i*15
	return STORY[i][clampi(int(n/(4 if i==6 else 5)),0,2)]
func stringify(o):
	return JSON.stringify(o)
func slpath(i):
	return "user://rose%d.json"%i
func disk(path):
	if FileAccess.file_exists(path):
		var raw=FileAccess.get_file_as_string(path)
		if raw.length()>0 and raw.length()<180000:
			var j=JSON.parse_string(raw)
			if typeof(j)==TYPE_DICTIONARY:return j
	return {}
func write_disk(path,data):
	var f=FileAccess.open(path+".new",FileAccess.WRITE)
	if not f:return false
	f.store_string(stringify(data))
	f.flush()
	f.close()
	var folder=DirAccess.open("user://")
	if FileAccess.file_exists(path):
		if folder.rename(path,path+".bak")!=OK:return false
	if folder.rename(path+".new",path)==OK:return true
	if FileAccess.file_exists(path+".bak"):folder.rename(path+".bak",path)
	return false
func checked(v,pattern,depth=0):
	if depth>7:return false
	if typeof(pattern)==TYPE_INT:return (typeof(v)==TYPE_FLOAT or typeof(v)==TYPE_INT) and is_finite(v) and v>=-1 and v<=100000000 and int(v)==v
	if typeof(pattern)==TYPE_BOOL:return typeof(v)==TYPE_BOOL
	if typeof(pattern)==TYPE_ARRAY:
		if typeof(v)!=TYPE_ARRAY or v.size()!=pattern.size():return false
		for i in pattern.size():
			if !checked(v[i],pattern[i],depth+1):return false
	return true
func item_ok(a):
	if !checked(a,[0,0,0,0,0,0]):return false
	return a.min()>=0 and a[0]<3 and a[1]<6 and a[2]<3 and a[3]<=5000 and a[4]<=5 and a[5]<=5
func ints(a):
	for i in a.size():
		if a[i] is Array:ints(a[i])
		elif typeof(a[i])==TYPE_FLOAT:a[i]=int(a[i])
func validate(x):
	if typeof(x)!=TYPE_DICTIONARY:return {}
	var f=blank_profile()
	for k in f:
		if !x.has(k):return {}
		if k in ["men","bag","earned","gear"]:continue
		if !checked(x[k],f[k]):return {}
		if x[k] is Array:
			if k!="skill" and x[k].min()<0:return {}
			ints(x[k])
		elif typeof(f[k])==TYPE_INT:x[k]=int(x[k])
		f[k]=x[k]
	if f.map< -1 or f.best<0 or f.gems<0 or f.gold<0 or f.wall<0 or f.blueprints<0:return {}
	if f.v!=3 or f.hero<0 or f.hero>6 or f.wave<1 or f.wave>50000 or f.map>6 or f.form<0 or f.form>3:return {}
	if f.build.max()>5 or f.tech.max()>5 or f.level.max()>99 or f.level.min()<1 or f.tiers.max()>2 or f.research.max()>3:return {}
	for k in ["men","bag","earned","gear"]:
		if !(x[k] is Array) or x[k].size()>45:return {}
		f[k]=x[k]
	if f.gear.size()!=7 or f.bag.size()>18:return {}
	for i in 7:
		if f.skill[i].max()>5 or f.skill[i].min()<0:return {}
		if !(f.gear[i] is Array) or f.gear[i].size()!=3:return {}
		for j in 3:
			var a=f.gear[i][j]
			if !(a is Array) or (!a.is_empty() and (!item_ok(a) or a[0]!=j)):return {}
	for a in f.bag:
		if !item_ok(a):return {}
	for m in f.men:
		if !(m is Array) or m.size()!=4 or !checked([m[0],m[2],m[3]],[0,0,0]) or m[0]<0 or m[0]>6:return {}
		if !(typeof(m[1]) in [TYPE_FLOAT,TYPE_INT]) or m[1]<0 or m[1]>1 or m[2]>1600 or m[3]>900:return {}
		m[0]=int(m[0])
	for a in f.earned:
		if !checked(a,0) or a<0 or a>=MEDALS.size():return {}
	ints(f.gear)
	ints(f.bag)
	ints(f.earned)
	return f
func init_game():
	var cfg=disk("user://prefs.json")
	for key in opts:
		if cfg.has(key):
			if typeof(opts[key])==TYPE_INT and checked(cfg[key],0):opts[key]=int(cfg[key])
			elif typeof(opts[key])==typeof(cfg[key]):opts[key]=cfg[key]
	opts.detail=clampi(opts.detail,0,2)
	slot=clampi(opts.slot,1,3)
	for j in 3:
		var r=validate(disk(slpath(j+1)))
		if r.is_empty():r=validate(disk(slpath(j+1)+".bak"))
		slot_data[j]=r
	choose_slot(slot)
func choose_slot(i):
	slot=i
	d=slot_data[i-1].duplicate(true)
	if d.is_empty():d=blank_profile()
	opts.slot=slot
	save_opts()
	reset_field()
	save_now()
func save_opts():
	write_disk("user://prefs.json",opts)
func save_now():
	if b.phase=="prep" and !d.complete:
		d.gold=b.gold
		d.men=b.roster()
		d.wall=b.wall
		d.form=b.formation
	slot_data[slot-1]=d.duplicate(true)
	if !write_disk(slpath(slot),d):status_save="Lokales Speichern fehlgeschlagen"
func item_power(it):
	return 0 if it.is_empty() else it[3]+it[4]*4+it[5]*5
func set_bonus():
	var count=[0,0,0]
	for it in d.gear[d.hero]:
		if !it.is_empty():count[it[2]]+=1
	return 12 if 3 in count else 5 if 2 in count else 0
func config():
	var c=d.duplicate(true)
	var h=d.hero
	c.level=d.level[h]
	c.skill=d.skill[h]
	for j in 3:c[["atk","life","magic"][j]]=1.0+(item_power(d.gear[h][j])+set_bonus())/100.0
	return c
func reset_field():
	wave_gaze=false
	b=Sim.new()
	b.setup(config())
	if d.form:b.order("form",d.form)
	initial_men=b.roster()
func tech_price(i):
	return [95,120,165,190,85,90][i]+d.tech[i]*[65,85,85,95,60,65][i]
func city_price(i):return [130,125,155,140,100,125,135,125,145][i]+d.build[i]*70
func tier_price(i):return int(65+Sim.COST[i]*0.7)*(1+d.tiers[i])
func study_price(i):return [3,5,8,3,5,8,3,5,10][i]+2*d.research[i]
func points(i):
	return mini(15,1+int(d.level[i]/3.0))-d.skill[i][0]-d.skill[i][1]-d.skill[i][2]
func medallions():
	var list=[d.best>=1,d.gazes>=3,d.tech[0]>=2,d.best>=7,d.best>=20,false,d.level[0]>=50,d.best>=100,d.best>=125]
	for it in d.gear:
		for a in it:
			if !a.is_empty() and a[1]>=4:list[5]=true
	var title=""
	for i in list.size():
		if list[i] and !i in d.earned:
			d.earned.append(i)
			d.gems+=2
			title=MEDALS[i]
	return title
func forge(min_rank=0):
	var r=randomizer.randf()+d.build[3]*0.018
	var rank=maxi(min_rank,5 if r>1.07 else 4 if r>0.97 else 3 if r>0.86 else 2 if r>0.64 else 1 if r>0.36 else 0)
	var it=[randomizer.randi_range(0,2),rank,randomizer.randi_range(0,2),4+rank*6+randomizer.randi_range(0,5)+int(d.wave/5.0),0,0]
	var nm=ITEMS[rank][it[0]]
	if d.bag.size()>=18:
		d.gold+=sell_value(it)
		return nm+" verkauft · Lager voll"
	d.bag.push_front(it)
	return nm+" · "+QUALITY[rank]
func sell_value(it):return 35+it[1]*18+it[4]*10+it[5]*15
func purchase(what,i):
	var price=0
	var gems=0
	var report=""
	var h=d.hero
	match what:
		"build":
			if d.build[i]>=5:return "Höchste Stufe erreicht"
			price=city_price(i)
		"tech":
			if d.tech[i]>=5:return "Höchste Stufe erreicht"
			price=tech_price(i)
		"repair":
			if d.wall>=b.wall_max:return "Die Mauer ist intakt"
			price=55
		"promote":
			if d.tiers[i]>=2:return "Höchster Rang erreicht"
			price=tier_price(i)
		"study":
			if i%3>0 and !d.research[i-1]:return "Erforsche zuerst den linken Knoten"
			if d.research[i]>=(1 if i%3==2 else 3):return "Erforscht"
			gems=study_price(i)
		"leader":
			if d.best<UNLOCK[i]:return "Ab Welle "+num(UNLOCK[i]+1)
		"talent":
			if !points(h) or d.skill[h][i]>=5:return "Kein freier Punkt oder Talent bereits voll"
		"craft","plan":
			if d.bag.size()>=18:return "Lager voll · Verkaufe ein Fundstück"
			if what=="plan" and d.blueprints<1:return "Baupläne findest du bei Blutmond und Bossen"
			price=90 if what=="craft" else 140
		"equip","sell":
			if i<0 or i>=d.bag.size():return "Wähle einen Gegenstand im Lager"
		"socket","enchant","remove":
			if d.gear[h][i].is_empty():return "Lege zuerst Ausrüstung an"
			if what=="remove" and d.bag.size()>=18:return "Lager voll"
			if what!="remove":
				if d.gear[h][i][4 if what=="socket" else 5]>=5:return "Höchste Stufe erreicht"
				if what=="socket":gems=2
				else:price=85+25*d.gear[h][i][5]
		"trade":gems=2
		"buygem":price=180
		"quest":
			if d.quest[i]<GOALS[i]:return "Auftrag läuft noch"
		_:return ""
	if price>d.gold:return "Es fehlen %d Gold"%(price-d.gold)
	if gems>d.gems:return "Es fehlen %d Kristalle"%(gems-d.gems)
	d.gold-=price
	d.gems-=gems
	match what:
		"build":d.build[i]+=1
		"tech":
			d.tech[i]+=1
			if i==0:d.wall+=350
		"promote":d.tiers[i]+=1
		"repair":d.wall=mini(b.wall_max,d.wall+550)
		"study":d.research[i]+=1
		"leader":d.hero=i
		"talent":d.skill[h][i]+=1
		"craft":report=forge()
		"plan":
			d.blueprints-=1
			report=forge(4)
		"equip":
			var v=d.bag.pop_at(i)
			var old=d.gear[h][v[0]]
			if old:d.bag.append(old)
			d.gear[h][v[0]]=v
			report=ITEMS[v[1]][v[0]]+" angelegt"
		"remove":
			d.bag.push_front(d.gear[h][i])
			d.gear[h][i]=[]
		"sell":d.gold+=sell_value(d.bag.pop_at(i))
		"socket":d.gear[h][i][4]+=1
		"enchant":d.gear[h][i][5]+=1
		"trade":d.gold+=145
		"buygem":d.gems+=1
		"quest":
			d.quest[i]-=GOALS[i]
			d.gold+=65+20*d.build[6]
			d.gems+=1+int(d.build[6]/2.0)
	var badge=medallions()
	reset_field()
	save_now()
	return report if report else "Erfolg · "+badge if badge else "Gespeichert"
func reward():
	var w=d.wave
	var boss=w%5==0
	var income=80+w+20*d.build[4]+min(50,int(b.gold*0.05))*d.build[8]
	var gems=(5 if boss else 1)+(3 if b.blood else 0)
	d.men=b.roster()
	var kinds=[]
	for m in d.men:
		if m[0]==6:income+=10+5*d.tiers[6]
		m[1]=minf(1.0,m[1]+0.50+d.build[5]*0.10)
		kinds.append(m[0])
	var beds=d.build[5]
	for m in initial_men:
		if m[0] in kinds:kinds.erase(m[0])
		elif beds>0 and d.men.size()<b.max_units:
			var cc=0
			for mm in d.men:
				if mm[0]==m[0]:cc+=1
			if cc<Sim.CAP[m[0]]:
				d.men.append([m[0],0.65,m[2],m[3]])
				beds-=1
	d.wall=mini(b.wall_max,maxi(320,b.wall)+d.research[5]*200)
	d.gold=b.gold+income
	d.gems+=gems
	d.kills+=b.kills
	d.best=maxi(d.best,w)
	d.gazes+=int(wave_gaze)
	d.quest[0]+=b.kills
	d.quest[1]+=int(wave_gaze)
	d.quest[2]+=1
	for j in 7:
		if j==d.hero or w%2==0:d.level[j]=mini(99,d.level[j]+1)
	var found=""
	if boss or b.blood:
		found=forge(3 if b.blood else 2)
		if b.blood or w%10==0:d.blueprints+=1
	elif w%3==0:found=forge()
	var anecdote=story_for(zone())
	var epilogues=["Die letzte Fackel brennt noch. Theo rollt sich vor dem Tor zusammen. Birk übernimmt seine Wache.","Yuna zählt die Pfeile im Tor. Für jeden einzelnen legt sie einen neuen auf die Brüstung.","Tavia pustet den Staub von ihrer Karte. Hinter dem nächsten Hügel ist ein neuer Pfad eingezeichnet.","Mats und Hannes streiten sich um die Beute. Theo trägt den Lederbeutel schon zur Schatzkammer.","Herr Oskar hebt ein verbogenes Schwert auf. Morgen soll die Schmiede es für einen neuen Rekruten richten.","Liora streicht mit der Hand über die Mauer. Zwischen den Steinen wachsen schwarze Rosen.","Kuno zieht die letzte Leiter vom Wehrgang. Unten sitzen schon drei Ghule und warten aufs Abendessen."]
	if w%7==0:anecdote="Der rote Mond versinkt. Zwischen den Klauen der letzten Bestie findet Theo eine versiegelte Bauzeichnung für die Schmiede."
	elif w%5!=1 and w%5!=0:
		anecdote=epilogues[(w+zone()*2)%epilogues.size()]
	if !d.endless and w%15==0 and w<100:anecdote=STORY[zone()][2]+" Morgen beginnt die Reise ins nächste Gebiet."
	result={"story":anecdote,"region":zone(),"wave":w,"gold":income,"gems":gems,"loot":found,"medal":medallions(),"kills":b.kills}
	d.wave+=1
	d.complete=w==1000 and !d.endless
	save_now()

