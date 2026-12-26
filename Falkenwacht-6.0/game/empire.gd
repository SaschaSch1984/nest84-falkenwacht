extends RefCounted
const R=preload("res://game/realms.gd")
const DOG=["Kleiner Sofabesetzer","Ritter der Fleischwurst","Fürst der kurzen Beine","Bezwinger der Drachen","Göttlicher Weltenverschlinger","Imperator der sieben Sofas","Herrscher über Raum und Wurst","Der Anfang und das Ende aller Leberwurst"]
const STAGE=[1,25,50,75,100,150,200,250]
const RULERS=["Anja","Titus","Meira","Falk","Nero","Lovis","Sina","Ayra","Alrik","Kara","Severin","Zora","Wilhelm","Ivo","Ronja","Runa","Merlin","Olav","Leona","Fenja","Kris","Ayla","Vito","Kaya","Dorian","Hilda","Nyx","Thor","Isabel","Theo"]
const STATUS=["Neutral","Verbündet","Im Krieg","Vasall"]
const ROSE=["Hof der schwarzen Rosen","Hundert Pfeifer und Trommler","Nekropole des Herrn Oskar","Wächterhalle","Wirtschaftshof","Asgards Fahrzeuge","Tavias Forschungsflügel","Die schwarze Rose"]
const GIFT=["150 Reiter brechen durch die feindliche Linie.","Rufe die Kapelle zum gemeinsamen Marsch.","Vier Dolchghule führen Asgards Horde an.","Wächterrüstungen geben dem Heer 15 % mehr Leben.","Erhalte 45 Gold extra pro Sieg.","Gepanzerte Wagen verdoppeln die Handelsbeute.","Tavias Portal verstärkt deine Magie um 20 %.","Der Eid vereint alle Banner. Deine Truppen richten 20 % mehr Schaden an."]
const NAMES=["Ida","Kian","Sven","Alva","Gero","Mila","Hagen","Tora","Amara","Nils","Bram","Nora","Sora","Karel","Tami","Jaro","Lea","Signe","Ruby","Arno","Frey","Juri","Iris","Bran","Aiko","Talia","Riko","Kira","Sol","Mara","Lin","Ares","Zeph","Alma"]
const SUR=["vom Fluss","aus Dorn","Winter","Nacht","Sturm","Fuchs","Eisen","der Rose","Wolff","Glut"]
const TEMPER=["Kühn","Besonnen","Stur","Treffsicher","Wachsam","Tapfer"]
const LEVELS=["Rekrut","Gefreiter","Feldwebel","Hauptmann","General"]
const XP=[0,2,6,12,25]
const METAL=["Eisen","Mithril","Drachenstahl","Göttererz"]
const ESSENCE=["Glut","Frost","Schatten","Sonnenlicht"]
const RARITY=["Gewöhnlich","Selten","Episch","Legendär","Göttlich"]
const BEAST=["Schattenwolf","Panzeroger","Feuerdrache"]
const MUTATIONS=["Wildform","Silberpelz","Runenhaut","Goldschwinge"]
const MODES=["Kampagne","Endlos","Königsmacher","Letzte Hoffnung","Monsterkönig","Roguelike","Hardcore","Belagerung","Sandbox XXL","LAN-Koop"]
const RULES=["Verteidige alle 1.000 Wellen und rette deine Viertel.","Beginne auf einem freien Platz und kämpfe ohne Obergrenze.","Sichere die 30 Hauptstädte und alle 500 Orte.","Überlebe fünf Wellen mit 180 Gold, einer Mauer und ohne Nachschub.","Führe deine Horde an. Zerstöre die Festung in 90 Sekunden.","Überlebe sieben Wellen. Wähle nach jedem Sieg einen zufälligen Segen.","Keine Wiederbelebung. Verlierst du die Schlacht, bleibt deine Wache gefallen. Bestätige den Beginn des nächsten Einsatzes.","Breche mit deinen Monstern durch die feindliche Bastion. Deine eroberten Orte verstärken den Angriff.","Wähle Gegner, Welle, Jahreszeit, Katastrophe und Testarmee.","Ein Gastgeber und sieben Gäste verteidigen dieselbe Burg im Heimnetz."]
const BOONS=["Sonnenklinge","Eiserne Haut","Runenfeuer","Wachtrupp","Steinwall","Zeitkristall"]
const AMOUNT=["+35 % Angriff","+40 % Leben","+50 % Magie","+2 Magier","Mauer vollständig heilen","+350 Gold"]
const KING=["Haupttor","Schützenviertel","Hafen","Zitadelle"]
const FOES=["Krell der Einäugige","Admiralin Vey","Skarn von der Asche","Dorn der Unbeugsame","Ravik der Kalte"]
static func arr(n,v=0):return R.arr(n,v)
static func title(lv):
	var i=0
	for k in STAGE.size():
		if lv>=STAGE[k]:i=k
	return DOG[i]
static func fighter(n,k):
	return {"id":n,"kind":k,"rank":0,"xp":0,"scar":0,"kit":0,"affinity":n%6,"friend":0,"rival":0}
static func name_of(a):
	return NAMES[(a.id-1)%NAMES.size()]+" "+SUR[int((a.id-1)/float(NAMES.size()))%SUR.size()]
static func blank():
	return {"taler":25,"chap":0,"metzger":0,"roses":0,"deals":arr(30),"ruler":arr(30),"enmity":0,"line":[],"dead":[],"next":1,"nemesis":0,"revenge":0,"mark":"","raid":-1,"hard":0,"orders":0,"layers":arr(4),"steel":[12,5,1,0],"brew":0,"potion":0,"crafted":[],"equipped":-1,"beasts":arr(3),"genes":arr(3),"captures":3,"breeds":0,"wing":0,"newblood":0,"trades":0,"rumor":"","speaker":0,"guest":"","gear":"","visit":0,"deed":0,"record":arr(10),"sea":0,"choice":0}
static func clean(v):
	if v is float or v is int:
		if is_finite(v):return clampi(int(v),0,10000000)
	return 0
static func parse(raw):
	var e=blank()
	if !(raw is Dictionary):return e
	for k in e:
		if !raw.has(k):continue
		var v=raw[k]
		if e[k] is int:
			e[k]=clean(v)
			if k in ["raid","equipped"] and (v is float or v is int) and v<0:e[k]=-1
		elif e[k] is String and v is String:e[k]=v.strip_edges().left(160 if k=="rumor" else 32)
		elif e[k] is Array and v is Array:
			if k in ["line","dead"]:
				for f in v.slice(0,40 if k=="line" else 80):
					if !(f is Dictionary):continue
					var a=fighter(1,0)
					for key in a:a[key]=clean(f.get(key,0))
					a.kind=mini(6,a.kind)
					a.id=maxi(1,a.id)
					a.rank=mini(4,a.rank)
					a.affinity%=6
					e[k].append(a)
			elif k=="crafted":
				for item in v.slice(0,16):
					if item is Dictionary and item.get("name") is String:
						e[k].append({"name":item.name.left(26),"mat":clean(item.get("mat"))%4,"rune":clean(item.get("rune"))%4,"quality":mini(4,clean(item.get("quality"))),"level":mini(6,clean(item.get("level")))})
			elif e[k].size()==v.size():
				for i in v.size():
					e[k][i]=mini(clean(v[i]),{"deals":3,"ruler":4,"beasts":10,"genes":3,"layers":1}.get(k,1000000))
	e.equipped=mini(e.equipped,e.crafted.size()-1)
	e.raid=mini(e.raid,29)
	e.chap=mini(3,e.chap)
	e.roses=mini(8,e.roses)
	e.next=maxi(1,e.next)
	e.nemesis=mini(10,e.nemesis)
	e.wing=mini(3,e.wing)
	e.hard=mini(e.hard,1)
	return e
static func honor(e,a):
	if e.dead.size()>=80:e.dead.pop_front()
	e.dead.append(a)
static func reconcile(p,casualty=false):
	var e=p.empire
	var reserve=e.line.duplicate()
	var out=[]
	for m in p.men:
		var j=reserve.find_custom(func(a):return a.kind==int(m[0]))
		if j>=0:out.append(reserve.pop_at(j))
		else:
			out.append(fighter(e.next,int(m[0])))
			e.next+=1
	if casualty:
		for a in reserve:honor(e,a)
	e.line=out
	for a in out:
		var i=out.find(a)
		if out.size()>=2:a.friend=out[(i+1)%out.size()].id
		if out.size()>=3:a.rival=out[(i+out.size()-1)%out.size()].id
static func upgrades(c,e):
	var kit=0
	for f in e.line:
		kit+=f.kit+f.rank
	c.atk*=1.0+mini(kit,65)*.008+(.20 if e.roses>=8 else 0)+(.1 if e.guest else 0)
	c.life*=1.0+(.15 if e.roses>=4 else 0.0)+.025*e.ruler.count(2)
	c.magic*=1.0+(.2 if e.roses>=7 else 0.0)+e.wing*.05
	if e.equipped>=0:
		var w=e.crafted[e.equipped]
		var boost=(6+4*w.quality+w.level*3)*.01
		c.atk*=1+boost
		if w.rune in [0,2]:c.magic*=1+boost
		else:c.life*=1+boost
	if e.potion:c.life*=1.35
	c.atk*=1+e.deals.count(1)*.025
	c.atk*=1+e.ruler.count(3)*.02
	c.life*=1-.04*e.layers.count(1)
	c.threat*=1+minf(.30,e.enmity*.01)
	c.squad6=mini(3,e.beasts.reduce(func(v,n):return v+int(n>0),0))
	c.magic*=1.0+.01*e.beasts.reduce(func(v,n):return v+n,0)+.02*e.genes.max()
static func aftermath(p,sim):
	var e=p.empire
	var w=sim.wave
	e.taler+=2+int(w%7==0)*10
	e.steel[0]+=2
	e.steel[1]+=int(w%2==0)
	e.steel[2]+=int(w%5==0)
	e.steel[3]+=int(w%10==0)
	e.captures+=int(sim.kills>0)
	e.potion=0
	p.gold+=e.deals.count(3)*25+e.ruler.count(1)*15+(45 if e.roses>=5 else 0)
	for i in mini(4,sim.layer6):
		e.layers[i]=1
	if e.revenge>0 and w>=e.revenge:
		e.rumor=FOES[e.speaker%5]+" kehrte zurück. Die Wache hielt stand."
		e.speaker+=1
		e.revenge=0
		e.nemesis=0
		e.taler+=30
	elif !e.revenge and w%5==0:
		e.revenge=w+20
		e.nemesis=mini(10,1+int(w/50.0))
		e.mark=name_of(e.line[w%e.line.size()]) if e.line else "die Wache"
		e.rumor=FOES[e.speaker%5]+" entkam. Er sucht "+e.mark+" in Welle "+str(e.revenge)+"."
	if w%4==0:
		var target=(int(w/4.0)+e.orders)%30
		if e.deals[target] in [0,2]:
			e.raid=target
			e.enmity=mini(30,e.enmity+1+int(R.owned(p.realm)/80.0))
			var kind=["Spione aus ","Eine Piratenflotte aus ","Ein Kreuzzug aus ","Assassinen aus "][int(w/4.0)%4]
			e.rumor=kind+R.LANDS[target]+" bedrohen die Grenze."
			if e.enmity>=8:e.deals[target]=2
			var start=R.district_start(target)*10
			for i in range(start,R.district_start(target+1)*10):
				if p.realm.hold[i] and p.realm.raider<0:
					p.realm.raider=i
					break
	for a in e.line:
		a.xp+=1
		if (w+a.id)%9==0:a.scar+=1
		if a.xp>=3 and a.affinity==outlook(a):a.xp+=1
static func outlook(a):return a.kind%6
static func breed(e):
	e.breeds+=1
	var i=e.breeds%3
	e.genes[i]=(e.breeds+1)%4
	if e.breeds%4==0:e.genes[i]=3
	e.beasts[i]=mini(10,e.beasts[i]+1)
	return MUTATIONS[e.genes[i]]+" · "+BEAST[i]
static func item_power6(w):return 6+w.quality*4+w.level*3
static func passport(p):
	var e=p.empire
	return "ROSE6-"+Marshalls.raw_to_base64(JSON.stringify({"name":p.realm.nick,"lv":R.level(p.realm),"wall":p.wall,"places":R.owned(p.realm),"weapon":e.crafted[e.equipped].name if e.equipped>=0 else "Wachschwert","theo":e.metzger,"roses":e.roses,"deed":e.deed}).to_utf8_buffer())
static func visit(e,s):
	if !s.begins_with("HEIM6-") or s.length()>1400:return false
	var a=JSON.parse_string(Marshalls.base64_to_raw(s.substr(6)).get_string_from_utf8())
	if !(a is Dictionary) or !(a.get("name") is String) or !a.has("lv") or !(a.get("weapon") is String):return false
	e.guest=a.name.strip_edges().left(20)
	e.gear=a.weapon.strip_edges().left(24)
	e.visit=clampi(clean(a.lv),1,999)
	e.deed=mini(2,clean(a.get("deed")))
	return true
