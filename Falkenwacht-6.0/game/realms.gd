extends RefCounted
# Optional v5 campaign state. No credentials or platform-specific paths.
const LANDS=["Rosenmark","Weißgrat","Gluthafen","Nachtwald","Dünenmeer","Silberhain","Nebelbruch","Sturmküste","Kronenfels","Mondsee","Winterwall","Schattenreich","Dornhain", "Eisenfjord", "Krähenfels", "Sonnenwacht", "Wolfsmark", "Sternenbruch", "Grauhafen", "Himmelsmoor", "Eichental", "Aschengrund", "Königswald", "Salzklippen", "Nachtstrom", "Drachenfall", "Falkenau", "Heimdal", "Rosenkaiserreich", "Wurstheim"]
const SITES=["Grenzdorf","Goldmine","Steinbruch","Wolfswald","Bergdorf","Kristallhöhle","Getreidehof","Monsterlager","Handelspass","Zitadelle"]
const LAND_BONUS=["8 Gold","20 Gold","3 Stein","1 % Angriff","1 Stein + 6 Gold","1 Kristall","2 % Leben","1 % Magie","12 Gold","1 % auf alles"]
const BUILD=["Taverne","Akademie","Drachenhort","Marktplatz","Gildenhaus","Nekropole","Hundehütte","Hafen"]
const BENEFITS=["Söldner kosten 8 % weniger pro Stufe. Die Taverne öffnet die Elitekaserne.","Erweitert deine Zauberauswahl und erhöht die Magie um 6 % pro Stufe.","Ab Stufe 1 kannst du einen Drachen ausbrüten. Jede Stufe gibt 4 % Angriff.","Kaufe Stein und Kristalle. Jede Stufe senkt die Preise.","Alle Siege bringen 20 % mehr Ansehen pro Stufe. Steige freiwillig im Rang auf.","Die Armee erhält 4 % mehr Leben pro Stufe. Nekromanten kosten weniger Gold.","Theo bekommt zusätzliche Erfahrung. Hier lernst du seine acht Talente.","Schicke ein Handelsschiff auf Reisen. Es kehrt auch bei geschlossenem Spiel zurück."]
const NAMES=["Schildwache","Assassine","Berserker","Ingenieur","Drachenritter","Kampfmagier","Nekromant","Bestienmeister","Runenkrieger","Greifenreiter","Paladin","Waldläufer","Klingenmeister","Alchemist","Sturmrufer","Eishexer","Priester","Druide","Beschwörer","Schattenläufer"]
const SPECS=[["Bollwerk","Bannerträger","Schildmeister"],["Giftklinge","Phantom","Meuchler"],["Blutwolf","Eisenfaust","Rasender"],["Artillerist","Fallensteller","Uhrmacher"],["Flammenreiter","Himmelsgarde","Schuppenlord"],["Arkanist","Zauberfechter","Elementarist"],["Knochenfürst","Seelenweber","Grabwächter"],["Bärenhüter","Rudelrufer","Wildherz"],["Runenschmied","Steinwache","Siegelbrecher"],["Windreiter","Adlerauge","Luftwaffe"],["Lichtbringer","Kreuzritter","Templer"],["Spurenleser","Scharfschütze","Pfadfinder"],["Duellant","Schwerttänzer","Ronin"],["Trankmeister","Feuerwerker","Transmutator"],["Donnerfürst","Blitzjäger","Wetterweber"],["Reifwache","Gletscherseele","Schneesturm"],["Sonnenhüter","Heiliger","Exorzist"],["Wurzelhüter","Mondwandler","Waldgeist"],["Portalmeister","Geisterrufer","Paktmagier"],["Nachtpirscher","Rosenklinge","Nebelwache"]]
const AFFINITY=[1,0,0,2,2,3,5,5,1,3,4,3,0,2,2,3,4,4,5,0]
const MOVES=["Klingensturm","Schildwall","Flammenstoß","Eislanze","Heilkreis","Beschwörung"]
const TALENTS=["Dackelblick","Spürnase","Größenwahn","Wurstverhandlung","Revierverteidigung","Sofabesetzer","Frauchen ruft","Herrchen in Gefahr"]
const THEO_DESC=["Der Blick stoppt die Horde sieben Sekunden.","Theo findet mehr Gold und öfter Schätze.","Bosse erstarren vier Sekunden länger.","Theo gewinnt einen Gegner für deine Seite.","Geschütze und Fallen verursachen 25 % mehr Schaden.","Der Blick heilt 25 % der Lebenspunkte deines Heers.","Theo sammelt Beute zehnmal so schnell ein.","Nach Theos Rettung folgen fünf Sekunden Unverwundbarkeit."]
const UNLOCK=[2,4,8,14,22,32,50,75]
const RANKS=["F","E","D","C","B","A","S","SS","SSS"]
const REP=[0,50,130,260,480,750,1200,2200,4000]
const PARTNERS=["Asgard und Yuna","Asgard und Liora","Yuna und Liora","Tavia und Asgard","Herr Oskar und die Dolchghule","Der gesamte Orden"]
const LINES=[
 ["Yuna balanciert ein Messer auf der Fingerkuppe. „Wer mich deckt, sollte meinem Schatten trauen. Zeig mir, dass du es kannst.“","Asgard öffnet ein Portal unter ihren Füßen. Die Klinge trifft ihr Ziel, noch ehe der Schatten sich bewegt."],
 ["Liora steckt einen Pfeil ins Tor. „Hol mir eine Rose von jenseits der Mauer. Dann zeige ich dir, wie man sie fliegen lässt.“","„Die Dornen gehören dir“, sagt sie zu Asgard. Über dem Feld öffnen sich hundert schwarze Knospen."],
 ["„Eine Klinge für jede Mondphase“, murmelt Yuna. Liora lacht. „Und einen Pfeil für den Blutmond.“","Liora schießt. In der roten Spur ihres Pfeils blitzen zwei Messer auf."],
 ["Tavia hält die Karten verkehrt herum. „Die Akademie hat ein Tor im Keller. Hilfst du mir, es zu öffnen?“","Eisblumen wandern über die Treppe. „Das ist kein Keller“, sagt Asgard. „Das ist ein Winter, der nie zu Ende geht.“"],
 ["Herr Oskar zählt die Stühle. „Kuno, Mats, Hannes, Birk. Wer von euch hat den Platz für unseren Gast vergessen?“","Birk rückt einen fünften Stuhl an den Tisch. „Der Gast hat sich eben noch gewehrt, Herr Oskar.“"],
 ["Asgard rollt das schwarze Banner aus. „Wenn die zwölf Reiche uns hören, soll jedes wissen, für wen wir hier stehen.“","Eine einzelne Trommel schlägt. Hundert antworten. Yuna hebt ihre Dolche und der ganze Orden setzt sich in Bewegung."]]
const JOBS=["Gewinne drei Gefechte","Befreie zwei Gebiete","Überstehe Welle 7","Baue die Akademie und beende einen Dungeon","Besiege einen Weltboss","Schließe alle fünf Geschichten ab"]
const GEAR=[["Dornenklinge","Rosenschild","Rubin des Eids"],["Eisgrat","Frostpanzer","Stern des Nordens"],["Nachtzahn","Mantel der Asche","Seelenstein"]]
const RUNES=["Glut","Granit","Mondlicht"]
const PETS=["Theo","Silberwolf","Waldgeist","Feuerdrache"]
const RIDES=["Zu Fuß","Streitross","Greif","Drache"]
const REGIMENT=["Ada","Lyn","Ulf","Brum","Yrsa","Niva","Mort","Kaya","Ferrum","Falk"]
const SCENES=["wood","snow","ash","zone3","zone1","zone2","zone3","snow","fortress","zone2","snow","zone0"]
const TASKS=["Siege","Besiegte Gegner","Befreite Gebiete","Weltbosse","Theo-Stufe","Abgeschlossene Dungeons","Gildenpunkte","Einsätze deiner Fähigkeit","Überlebende Eliteeinsätze","Ausgebaute Stadtstufen"]
const GOALS=[[1,3,7,10,20,50,100,200,350,500],[5,30,100,200,500,1000,2500,5000,10000,30000],[1,3,5,10,20,30,50,80,100,120],[1,2,3,5,6,9,12,16,20,30],[2,5,10,15,20,30,40,60,80,100],[1,2,3,4,5,8,10,15,20,30],[10,25,50,100,200,400,800,1200,2000,4000],[1,3,6,12,25,50,75,100,200,500],[1,2,5,10,20,40,75,150,300,600],[1,2,3,5,8,12,16,20,30,40]]
static func arr(n,value=0):
	var a=[]
	a.resize(n)
	a.fill(value)
	return a
static func today():
	return int(Time.get_unix_time_from_system()/86400.0)
static func week():
	return int((today()+3)/7.0)
static func blank(best=0):
	return {"nick":"Wanderer","job":0,"spec":0,"move":0,"xp":min(best,1000)*32,"training":arr(6),"theo":min(250,1+best),"talents":arr(8),"hold":arr(500),"raider":-1,"city":arr(8),"stone":65,"guild":0,"rep":min(4000,best*4),"wins":mini(best,1000),"trophies":arr(6),"bonds":arr(6),"pair":-1,"crew":arr(10),"vets":arr(10),"pets":[1,0,0,0],"pet":0,"mount":0,"parts":arr(9),"set_id":0,"sockets":[-1,-1,-1],"runes":arr(3),"dungeons":0,"badges":arr(100),"day":today(),"week":week(),"daily":arr(4),"weekly":arr(4),"stamp":int(Time.get_unix_time_from_system()),"return_at":0,"route":0,"voyages":0,"egg":0,"capital":arr(8,-1),"climate":-1,"cycle":0}
static func parse(raw,best):
	var res=blank(best)
	if !(raw is Dictionary):return res
	var limits={"job":19,"spec":2,"move":5,"theo":250,"pair":5,"guild":8,"raider":499,"mount":3,"pet":3,"set_id":2,"climate":4,"cycle":2,"route":2,"crew":2,"city":5,"sockets":2,"capital":9,"stamp":4102444800,"return_at":4102444800,"egg":4102444800,"xp":9999999}
	for k in res:
		if !raw.has(k):continue
		var v=raw[k]
		var mx=limits.get(k,1 if k in ["talents","hold","bonds","pets","parts","badges"] else 99999999)
		if k=="nick":
			if v is String and v.strip_edges().length()>0:res.nick=v.replace("\n"," ").left(16)
		elif res[k] is Array:
			if !(v is Array) or (res[k].size()!=v.size() and !(k=="hold" and v.size()==120)):continue
			for i in v.size():
				if (v[i] is int or v[i] is float) and is_finite(v[i]):res[k][i]=clampi(int(v[i]),-1 if k in ["sockets","capital"] else 0,mx)
		elif (v is int or v is float) and is_finite(v):res[k]=clampi(int(v),-1 if k in ["pair","raider","climate"] else 0,mx)
	res.theo=maxi(1,res.theo)
	if res.pair>=0 and !res.bonds[res.pair]:res.pair=-1
	return res
static func level(r):
	return mini(999,1+int(r.xp/60.0))
static func path(r):
	return (r.job+r.spec)%3
static func owned(r):
	return r.hold.count(1)
static func income(r):
	var counts=arr(10)
	for i in 500:counts[i%10]+=r.hold[i]
	return [8*counts[0]+20*counts[1]+6*counts[4]+12*counts[8],3*counts[2]+counts[4]+1,counts[5],counts[3]+counts[9],2*counts[6]+counts[9],counts[7]+counts[9]]
static func reset_jobs(r):
	if r.day!=today():
		r.daily=arr(4)
		r.day=today()
	if r.week!=week():
		r.weekly=arr(4)
		r.week=week()
static func totals(p):
	var r=p.realm
	var sumv=0
	var sumc=0
	var sums=0
	for v in r.vets:sumv+=v
	for v in r.city:sumc+=v
	for v in r.training:sums+=v
	return [r.wins,p.kills,owned(r),r.trophies.reduce(func(a,c):return a+c,0),r.theo,r.dungeons,r.rep,sums,sumv,sumc]
static func available(p,i):
	var r=p.realm
	return [r.wins>=3,owned(r)>=2,p.best>=7,r.city[1]>0 and r.dungeons>0,r.trophies.max()>0,r.bonds.slice(0,5).count(1)==5][i]
static func leader(r,i):
	return "Kommandant "+REGIMENT[i] if r.vets[i]>=10 else "Veteran "+REGIMENT[i] if r.vets[i]>=3 else REGIMENT[i]
static func price(r,i):
	return maxi(20,int((85+i*14)*(1.0-.08*r.city[0]-(.08*r.city[5] if i==6 else 0))))
static func detail(n):
	return "%02d:%02d:%02d"%[int(n/3600.0),int(n/60.0)%60,int(n)%60]
static func now():
	return int(Time.get_unix_time_from_system())
static func land_name(i):
	return province(int(i/10.0))+" · "+SITES[i%10]
static func tier(r):
	return r.parts.slice(r.set_id*3,r.set_id*3+3).count(1)
static func mods(r):
	var v=income(r)
	var m=[v[3]+r.city[2]*4,v[4]+r.city[5]*4,v[5]+r.city[1]*6]
	m[path(r)]+=12
	m[r.job%3]+=5
	if r.mount:m[r.mount-1]+=12
	if r.pet:m[r.pet-1]+=10
	for k in 3:
		if r.parts[r.set_id*3+k]:m[k]+=8
		if r.sockets[k]>=0:m[r.sockets[k]]+=9
		m[k]+=int(r.guild*3+min(145,level(r)*0.46))+r.vets.filter(func(x):return x>=10).size()*2
	if tier(r)==3:m[r.set_id]+=24
	return m

static func country(district):
	return district if district<12 else 12+int((district-12)/2.0) if district<44 else 28+int((district-44)/3.0)
static func district_start(n):
	return n if n<12 else 12+(n-12)*2 if n<28 else 44+(n-28)*3
static func province(n):
	var realm_index=country(n)
	return LANDS[realm_index]+("" if n<12 else " · "+["West","Ost","Krone"][n-district_start(realm_index)])
