extends "res://crown.gd"
const ART6=["wurstheim","world","ruin6","cavalry6","e5_3","ash","fortress","city","imp6","zone2","chihuahua","portal"]
const PAGES6=["palace","atlas","modes","guardians","smith","garden","house","district","chronicles","env","embassy","pass"]
const TITLES6=["Heiliges Dackelimperium","Königsmacher","Spielmodi","Die Wache","Meisterschmiede","Monsterzucht","Die schwarzen Rosen","Stadtviertel","Kriegsrat","Sandbox XXL","Diplomatie","Heimweg"]
const DETAILS6=["Wurstheim und der Metzger","30 Reiche · 500 Orte","Zehn Wege in die Schlacht","Befördern und ausrüsten","Waffen und Alchemie","Fangen, kreuzen, aufziehen","Anwesen des Ordens","Verlorenes zurückerobern","Feinde mit Gedächtnis","Wetter und Grafikprofile","Hofstaat und Seehandel","Reisepass austauschen"]
func key6(x,y,w,h,cmd,label,mode=0,art="",fs=22):
	button(Rect2(x,y,w,h),"six:"+cmd,label,mode,art,fs)
func tag6(s,x,y,w,font=25,tint=LINEN):
	txt(s,x,y,font,tint,true,w,true)
func copy6(s,x,y,w,h,font=23,ink6=LINEN):
	self.wrap(s,Rect2(x,y,w,h),font,ink6,true)
func art6(key,x,y,w,h):
	var a=Rect2(x,y,w,h)
	cover(key,a)
	fade(Rect2(x,y+h*.38,w,h*.62),Color("#080712fa"),true)
	draw_rect(a,LINE,false,2)
func tile6(i,a):
	var over=hit(a,"six:"+PAGES6[i])
	cover(ART6[i],a)
	if i in [4,5]:stamp(["e5_3","t5_1"][i-4],a.get_center()+Vector2(0,66),146)
	fade(a,Color("#090918ff"),true)
	var x=a.position.x+14
	draw_rect(Rect2(a.position.x,a.end.y-64,a.size.x,64),Color("#100d1cbd"))
	draw_rect(a,LINEN if over else GOLD if i==0 else LINE,false,2)
	txt(TITLES6[i],x,a.end.y-37,25,LINEN,false,a.size.x-26,true)
	txt(DETAILS6[i],x,a.end.y-12,19,GOLD,false,a.size.x-26)
func hud():
	if trial in ["reverse","attack"]:
		fade(Rect2(0,0,1600,152),Color("#060811e2"))
		tag6("MONSTERKÖNIG" if trial=="reverse" else "BELAGERUNG",800,62,650,40,GOLD)
		key6(33,28,246,61,"return","Rückzug",2,"flag")
		button(Rect2(1310,28,250,61),"tactical","Fortsetzen" if paused else "Taktikpause",2)
		frame(Rect2(57,748,1486,125),INK,LINE)
		tag6("Essenz · "+num(int(b.essence6)),213,809,229,26,PURPLE)
		tag6(num(maxi(0,90-int(b.t)))+" Sekunden",213,842,238,21)
		for j in 4:
			key6(343+296*j,766,281,86,"horde6:"+num(j),Sim.CHARGES6[j]+" · "+num(Sim.COST6[j]),1 if b.essence6>=Sim.COST6[j] else 3,"m"+num([1,4,7,11][j]),22)
		return
	super.hud()
	if b.phase=="prep" and !trial and !visiting and !coop.role:
		key6(813,128,222,58,"hub","Imperium",1,"rose",24)
		key6(26,268 if r5.raider>=0 else 202,255,60,"palace","Wurstheim",2,"theo",24)
	if trial in EX6:
		key6(292,128,220,58,"return","Zurück",2,"flag")
		if b.phase=="prep":tag6("Ausfall · "+num(steps6),802,169,508,27,GOLD)
	if b.phase=="fight":
		key6(26,450 if b.sandbox and !b.theo_saved else 384,253,59,"orders","Theo & Orden",1,"rose",22)
func overlay():
	if !page.begins_with("six_"):
		super.overlay()
		return
	clickareas.clear()
	match page:
		"six_hub":
			chapter("Das Zeitalter der schwarzen Rosen")
			for i in 12:tile6(i,Rect2(131+i%4*339,149+int(i/4.0)*219,323,203))
			tag6("Die Wache zählt "+num(e6.line.size())+" Namen    ·    "+num(e6.taler)+" Leberwursttaler    ·    "+num(R.owned(r5))+" Orte",800,835,1246,22,GOLD)
		"six_palace":palace6()
		"six_scene":scene6()
		"six_orders":orders_page6()
		"six_atlas":atlas6()
		"six_embassy":embassy6()
		"six_house":house6()
		"six_guardians":guardians6()
		"six_smith":smith6()
		"six_garden":garden6()
		"six_modi","six_modes":modes6()
		"six_env":env6()
		"six_district":district6()
		"six_chronicles":memories6()
		"six_pass":pass6()
		"six_confirm":
			screen("Eine Wache für immer")
			art6("ruin6",183,161,1234,355)
			tag6("Hardcore ist aktiv.",800,568,780,35,GOLD)
			copy6("Gefallene bleiben auf der Ehrentafel. Verlierst du die Schlacht, geht deine gesamte Wache verloren. Du kannst Hardcore unter Imperium → Spielmodi ausschalten.",250,593,1100,111)
			key6(435,717,730,81,"go","Mit diesem Risiko in die Schlacht",1,"swords",25)
func outcome():
	if trial not in EX6:
		super.outcome()
		return
	var won6=page=="victory"
	var e=original.empire
	screen("Die Wacht hat gesiegt" if won6 else "Rückzug nach Falkenwacht",false,false)
	art6("wurst" if trial in ["demo","butcher"] and won6 else "ruin6" if !won6 or trial in ["reverse","attack"] else "cavalry6",132,165,607,603)
	tag6("Wurstheim jubelt!" if won6 and trial in ["demo","butcher"] else "Gefechtsbericht",1103,242,680,39,GOLD)
	copy6(reply6 if won6 else "Die Festung hielt stand. Tippe beim nächsten Angriff früh auf die Einsatzkarten." if b.reverse6 else "Die Truppen kehren zurück. Versuche es mit anderen Fähigkeiten oder einer neuen Aufstellung.",775,285,655,139,25)
	if won6 and trial in ["rogue","last"] and steps6<(7 if trial=="rogue" else 5):
		if trial=="last":key6(783,532,637,74,"next:-1","Weiter zur Welle "+num(steps6+1),1,"flag")
		else:
			tag6("Wähle einen Segen für die nächste Welle",1102,441,617,23,GOLD)
			for i in 3:
				var k=offers6[i]
				key6(780,464+70*i,641,58,"next:"+num(k),E.BOONS[k]+" · "+E.AMOUNT[k],2)
	else:tag6("Schatzkammer · "+num(e.taler)+" Leberwursttaler",1102,530,600,26,GOLD)
	key6(780,698,641,74,"return","Zurück ins Imperium",2,"rose",26)
func palace6():
	var e=e6
	screen("Das heilige Dackelimperium")
	tag6(num(e.taler)+" Leberwursttaler",1199,92,360,24,GOLD)
	art6("imp6" if e.chap!=1 else "chihuahua",132,158,729,442)
	tag6("WURSTHEIM    ·    THEO  "+num(r5.theo)+" / 250",497,528,640,22,GOLD)
	tag6(E.title(r5.theo),497,570,691,28)
	bar(Rect2(150,618,691,13),r5.theo/250.0,GOLD)
	key6(132,657,354,73,"feed","+5 Stufen · 10 Taler",2,"theo")
	key6(497,657,364,73,"levy","10 Taler · 200 Gold",0,"coin")
	key6(132,749,729,67,"play:0","Sofort gegen den Metzger · Probeschlacht",1,"swords",23)
	art6("wurstheim",884,158,577,273)
	if e.chap in [1,2]:stamp("butcher",Vector2(1178,413),234)
	tag6(ARC6[e.chap],1171,473,562,30,GOLD)
	copy6(["Der Hof ist in Aufruhr. Aus der Schatzkammer fehlt die letzte Leberwurst des Universums. Nur der Außenminister kennt den Dieb.","„Der Metzger der Verdammnis! Für 25 Taler zeige ich euch den Geheimgang.“ Der Chihuahua stampft empört auf den Vertrag.","Der Durchgang ist offen. An deiner Seite kämpfen die schwarzen Rosen und Theo mit allen sechs göttlichen Kräften.","Die Wurst ist sicher. Der Metzger fordert eine Revanche. Ein weiterer Sieg bringt 20 Taler."][e.chap],898,499,548,198,24)
	key6(890,706,568,85,"arc",["Außenminister anhören","Geheimgang öffnen · 25 Taler","Den Metzger stellen","Revanche"][e.chap],2,"rose",24)
func scene6():
	var a=Rect2(0,0,1600,900)
	var t=movie6
	cover(["ruin6","wurstheim","imp6","ruin6"][beat6],a)
	if beat6 in [0,3]:
		glow(Vector2(809,419),425,Color("#ee471048"))
		stamp("butcher",Vector2(806,661),560+9*sin(t*3))
	if beat6==1:stamp("asgard",Vector2(806,731),572)
	for i in 54:
		var q=Vector2(fmod(i*141.0+sin(t+i)*29+80,1600),850-fmod(t*(47+i%20)+i*63,827))
		diamond(q,1.3+i%3,Color("#ffcb7392"))
	fade(Rect2(0,438,1600,462),Color("#05040aff"),true)
	tag6(["DER DIEB DER LETZTEN LEBERWURST","ASGARD   ·   DIE SCHWARZEN ROSEN","SEINE KAISERLICHE HOHEIT","DIPLOMATISCHE VERHANDLUNGEN GESCHEITERT"][beat6],800,696,1455,26,GOLD)
	tag6(["Der Metzger der Verdammnis","„Theo, hör mir zu. Wir können das diplomatisch lösen.“","„Wuff.“","Die Götter verlassen vorsorglich die Dimension."][beat6],800,777,1480,51)
	bar(Rect2(98,849,1404,7),t/12.0,GOLD)
	key6(1295,49,248,60,"endfilm","Zum Gefecht",0,"swords")
func orders_page6():
	screen("Theo und die schwarzen Rosen")
	art6("imp6",132,163,638,226)
	art6("cavalry6",800,163,651,226)
	tag6(E.title(b.dog6),451,357,607,25,GOLD)
	tag6("Heerbann der Rosen",1126,357,600,25,GOLD)
	for i in 6:
		var ok=b.dog6>=Sim.UNLOCK6[i]
		var msg=(" · "+num(ceili(b.dog_cd6[i]))+" s" if b.dog_cd6[i]>0 else "") if ok else " · Stufe "+num(Sim.UNLOCK6[i])
		key6(132,412+i*67,638,59,"dog6:"+num(i),Sim.POWERS6[i]+msg,2 if ok and b.dog_cd6[i]<=0 else 3,"theo",21)
	for i in 3:
		var ok=b.roses6>=i+1
		var msg=(" · "+num(ceili(b.rally_cd6[i]))+" s" if b.rally_cd6[i]>0 else "") if ok else " · Hof "+num(i+1)
		key6(800,412+i*78,651,68,"rally6:"+num(i),Sim.RALLIES6[i]+msg,1 if ok and b.rally_cd6[i]<=0 else 3,"rose",24)
	copy6("Baue das Anwesen unter Imperium aus. Im Kampf gegen den Metzger stehen dir sofort alle neun Befehle zur Verfügung.",820,679,619,120,23,MUTE)
func atlas6():
	screen("Königsmacher   ·   Die 30 Reiche")
	tag6(num(R.owned(r5))+" / 500",1199,95,303,25,GOLD)
	for i in 30:
		var a=Rect2(133+i%5*268,154+int(i/5.0)*104,256,95)
		var total=(R.district_start(i+1)-R.district_start(i))*10
		var ours=r5.hold.slice(R.district_start(i)*10,R.district_start(i+1)*10).count(1)
		var on=hit(a,"six:realm:"+num(i))
		cover(R.SCENES[i%12] if i!=29 else "wurstheim",a,Color.WHITE if on else Color("#bcafa8"))
		draw_rect(a,Color("#0c0b17a9"))
		draw_rect(a,GOLD if on or ours else LINE,false,2)
		tag6(R.LANDS[i],a.get_center().x,a.position.y+36,235,22)
		tag6(num(ours)+"/"+num(total)+" · "+E.STATUS[e6.deals[i]],a.get_center().x,a.position.y+69,230,18,GREEN if ours==total else GOLD)
	tag6("Krone des Kontinents errungen" if R.owned(r5)==500 else "Wähle ein Reich und dann einen Landesteil für deinen Feldzug.",800,822,1190,23,GOLD)
func embassy6():
	var n=nation6
	var e=e6
	chapter(R.LANDS[n]+"   ·   "+E.RULERS[n])
	art6("chihuahua" if n==29 else R.SCENES[n%12],133,154,623,386)
	tag6("Außenminister von Wurstheim" if n==29 else "Hof von "+R.LANDS[n],444,505,600,28,GOLD)
	tag6("Feldzug   ·   Wähle eine Provinz",445,591,617,23)
	var from6=R.district_start(n)
	for k in R.district_start(n+1)-from6:key6(133,611+68*k,623,57,"province:"+num(k),R.province(from6+k),2,"flag",21)
	tag6(E.STATUS[e.deals[n]]+"    ·    Bedrohung "+num(e.enmity),1112,200,622,29,GOLD)
	key6(792,235,659,73,"treat","Zum Kaiser" if n==29 else "Bündnis · "+num(75+e.enmity*10)+" Gold",2,"rose")
	key6(792,325,659,73,"war","Krieg erklären und unterwerfen",1,"swords")
	key6(792,416,659,73,"assign","Gouverneur · "+["Keiner","Händler","Wächter","Stratege"][e.ruler[n]],0,"flag")
	tag6("Handelsrouten und Piraten",1120,554,641,26,GOLD)
	copy6("Eine Eskorte bringt drei Schützen mit. Ohne Begleitschutz steigt der Gewinn von 180 auf 330 Gold.",802,577,627,117,22)
	key6(792,711,318,73,"convoy:1","Mit Eskorte",2,"p3")
	key6(1122,711,329,73,"convoy:0","Allein segeln",0,"coin")
func house6():
	var e=e6
	chapter("Das Anwesen der schwarzen Rosen")
	art6("cavalry6",130,156,642,441)
	tag6("Asgard · Yuna · Liora · Tavia",450,554,581,27,GOLD)
	copy6("Herr Oskar und die vier Dolchghule bewachen die Tore. In der Schlacht rufst du das Heer unter Theo & Orden.",145,623,606,127,23)
	button(Rect2(133,754,637,65),"new:bonds","Sechs Bündnisse der schwarzen Rosen",2,"rose",23)
	for i in 8:
		var y=149+i*73
		frame(Rect2(806,y,645,66),INK,GOLD if i==e.roses else LINE)
		txt(E.ROSE[i],822,y+27,21,GREEN if i<e.roses else GOLD,false,600,true)
		txt(E.GIFT[i],822,y+53,18,LINEN,false,610)
	key6(806,752,645,70,"rose","Voll ausgebaut" if e.roses>=8 else "Ausbauen · "+num(100+40*e.roses)+" Gold und 5 Stein",1 if e.roses<8 else 4,"rose",23)
func who6(idx):
	for man in e6.line:
		if man.id==idx:return E.name_of(man)
	return "—"
func guardians6():
	var e=e6
	screen("Die Wache   ·   "+num(e.line.size())+" Soldaten")
	tag6(num(b.gold)+" Gold",1172,95,321,24,GOLD)
	if !e.line:tag6("Wirb zuerst an der Mauer Truppen an.",800,360,1200,29,GOLD)
	else:
		folk6=clampi(folk6,0,e.line.size()-1)
		var f=e.line[folk6]
		art6("cavalry6",135,155,580,481)
		stamp(PORTRAIT[f.kind],Vector2(423,555),345)
		tag6(E.name_of(f),423,598,535,32,GOLD)
		key6(135,655,188,65,"folk:-1","Vorige")
		key6(525,655,191,65,"folk:1","Nächste")
		tag6(num(folk6+1)+" / "+num(e.line.size()),424,698,197,23)
		tag6(E.LEVELS[f.rank]+" · "+RANKS[f.kind][d.tiers[f.kind]],1097,207,642,32,GOLD)
		var details=[num(18+f.id*7%26)+" Jahre   ·   "+E.TEMPER[f.affinity],num(f.xp)+" Erfahrung    ·    "+num(f.scar)+" Narben","Freundschaft mit "+who6(f.friend),"Rivalität mit "+who6(f.rival),"Rüstung "+num(f.kit)+" von 4   ·   Dienstnummer "+num(f.id)]
		for i in details.size():tag6(details[i],1098,276+i*53,657,23)
		key6(766,548,683,69,"medal","Höchster Rang" if f.rank==4 else "Befördern ab "+num(E.XP[f.rank+1])+" Erfahrung",2,"flag")
		key6(766,640,683,69,"kit","Rüstung verstärken · 85 Gold",0,"shield")
	key6(136,752,1310,69,"chronicles","Ehrentafel und Feinde · "+num(e.dead.size())+" Gefallene",0,"book")
func smith6():
	var e=e6
	chapter("Meisterschmiede")
	art6("ash",132,155,551,312)
	stamp("e5_3",Vector2(403,420),240)
	tag6("Werkbank",411,436,471,26,GOLD)
	for i in 4:
		key6(712+i*187,155,177,52,"metal:"+num(i),E.METAL[i]+" · "+num(e.steel[i]),2 if i==ingot6 else 0,"",20)
		key6(712+i*187,219,177,52,"essence:"+num(i),E.ESSENCE[i],4 if i==rune6 else 0,"",20)
	key6(713,385,737,70,"forge","Schmieden · 60 Gold und 2 Stein",1,"swords")
	key6(132,495,100,63,"select:-1","‹",0,"",30)
	key6(584,495,100,63,"select:1","›",0,"",30)
	tag6("Waffenkammer · "+num(e.crafted.size())+" / 16",407,536,325,24,GOLD)
	if e.crafted:
		weapon6=mini(weapon6,e.crafted.size()-1)
		var w=e.crafted[weapon6]
		tag6(w.name,412,606,543,29)
		tag6(E.RARITY[w.quality]+"   ·   "+E.ESSENCE[w.rune]+" +"+num(w.level),412,656,540,23,GOLD)
		tag6("Stärke +"+num(E.item_power6(w))+" %",412,705,546,23,GREEN)
		key6(711,493,235,77,"equip","Angelegt" if e.equipped==weapon6 else "Ausrüsten",2)
		key6(958,493,267,77,"enchant","Zauber · 2 Kristalle",0)
		key6(1237,493,215,77,"melt","Zerlegen",0)
	copy6("Gleiche Stufen von Material und Essenz erhöhen die Seltenheit. Gewinne jede zehnte Welle für ein Stück Göttererz.",729,605,685,113,22,MUTE)
	key6(132,742,1321,71,"potion","Vitaltrank aktiv" if e.potion else "Alchemie · Vitaltrank für 55 Gold und 3 Stein · +35 % Leben",2,"h0")

func garden6():
	var e=e6
	chapter("Drachenhort und Monsterzucht")
	for i in 3:
		var x=132+449*i
		art6(["wood","snow","ash"][i],x,155,423,376)
		stamp(["m1","m7","m11"][i],Vector2(x+213,450),255)
		tag6(E.BEAST[i]+" · Stufe "+num(e.beasts[i]),x+211,491,396,24,GOLD)
		key6(x,555,423,66,"pet:"+num(i),E.MUTATIONS[e.genes[i]],2 if i==beast6 else 0)
	tag6("Fangspuren · "+num(e.captures)+"      Kreuzungen · "+num(e.breeds)+"      Flugstaffel · "+num(e.wing)+" / 3",800,681,1107,23)
	key6(136,719,642,76,"tame","Zähmen · "+num(65+45*beast6)+" Gold",1,"coin")
	key6(801,719,646,76,"fuse","Kreuzen · 70 Gold und 2 Kristalle",2,"gem")
	tag6("Jede gezähmte Art verstärkt das Heer. Gewinne Kämpfe für weitere Fangspuren.",800,832,1206,20,MUTE)
func modes6():
	screen("Spielmodi")
	for j in 10:
		var x=133+(j%2)*671
		var y=149+int(j/2.0)*132
		var a=Rect2(x,y,650,119)
		var on=hit(a,"six:mode:"+num(j))
		panel(a,j==6 and e6.hard,on)
		cover(ART6[[1,7,10,2,5,11,3,6,0,9][j]],Rect2(x+6,y+6,133,107))
		txt(E.MODES[j]+(" · aktiv" if j==6 and e6.hard else ""),x+153,y+34,25,GOLD,false,486,true)
		self.wrap(E.RULES[j],Rect2(x+153,y+42,480,73),18,LINEN)
	tag6("Rekorde    ·    Hoffnung "+num(e6.record[3])+" / 5    ·    Roguelike "+num(e6.record[5])+" / 7    ·    Monsterkönig "+num(e6.record[4])+" Siege",800,831,1242,21,GOLD)
func env6():
	screen("Sandbox XXL")
	art6(["wood","field","ruin6","snow"][maxi(0,theatre6)],132,155,577,400)
	var foe6=test_foe
	if foe6>=0:stamp("m"+num(11 if foe6==14 else foe6),Vector2(420,486),204)
	tag6("Welle "+num(test_wave),419,523,546,28,GOLD)
	for i in 6:
		var delta6=[-100,-10,-1,1,10,100][i]
		key6(131+97*i,572,89,61,"wave:"+num(delta6),("+" if delta6>0 else "")+num(delta6))
	key6(737,155,718,69,"season","Jahreszeit · "+("Auto" if theatre6<0 else Sim.SEASONS6[theatre6]),2)
	key6(737,244,718,69,"storm","Ereignis · "+("Auto" if crisis6<0 else Sim.STORMS6[crisis6]),2)
	key6(737,333,718,69,"party","Wache · "+["Eigenes Heer","Ohne reguläre Truppen","Elitegarde","Musterheer"][company6],2)
	key6(737,422,100,69,"enemy:-1","‹",0,"",26)
	key6(847,422,608,69,"enemy:1","Monster · "+("Gemischt" if foe6<0 else FOES[foe6]),2)
	key6(737,543,718,89,"play:6","Aufstellung testen",1,"swords",25)
	tag6("Grafikprofil · gilt für alle Spielmodi",800,691,819,24,GOLD)
	for i in 3:key6(133+i*445,720,426,73,"profile:"+num(i),["Mobil · 30 FPS","HEIMDALL · 50 FPS","Legion · 60 FPS"][i],4 if opts.detail==i else 0)
func district6():
	chapter("Verteidigung der Stadt")
	art6("ruin6" if e6.layers[book6] else "city",133,157,795,498)
	tag6(E.KING[book6],527,611,686,32,GOLD)
	for i in 4:key6(954,164+i*123,497,99,"dist:"+num(i),E.KING[i]+(" · besetzt" if e6.layers[i] else " · sicher"),1 if e6.layers[i] else 2 if book6==i else 0,"flag")
	copy6("Wenn deine Linien fallen, besetzen die Angreifer Viertel. Jedes besetzte Viertel kostet dein Heer 4 % Leben.",156,706,699,118,23)
	key6(907,713,544,79,"rebuild","Viertel zurückerobern",1 if e6.layers[book6] else 3,"swords")
func memories6():
	var e=e6
	screen("Kriegsrat und Ehrentafel")
	art6("ruin6",135,155,582,410)
	stamp("t5_"+num(e.speaker%5),Vector2(424,494),305)
	tag6(E.FOES[e.speaker%5],428,531,535,28,GOLD)
	copy6(e.rumor if e.rumor else "Nach der fünften Welle kann ein gegnerischer Anführer entkommen. Er kehrt mit seiner Leibwache zurück.",145,599,567,142,24)
	tag6("Bedrohung · "+num(e.enmity)+" / 30",436,782,496,24,GOLD)
	tag6("Gefallen im Dienst der Rosen",1100,209,643,30,GOLD)
	if !e.dead:tag6("Alle sind heimgekehrt.",1100,378,553,25)
	for i in mini(9,e.dead.size()):
		var f=e.dead[e.dead.size()-1-i]
		txt(E.name_of(f),786,269+50*i,22,LINEN,false,345,true)
		txt(E.LEVELS[f.rank]+" · "+num(f.xp)+" EP",1142,269+50*i,21,MUTE,false,286)
	if e.raid>=0:key6(772,727,639,73,"realm:"+num(e.raid),"Alarm · "+R.LANDS[e.raid],1,"swords")
	else:key6(772,727,639,73,"atlas","Zur Weltkarte",2,"flag")
func pass6():
	screen("Das Tor nach Heimweg")
	art6("portal",138,154,1316,268)
	tag6("Reisepass der schwarzen Rosen",795,375,1037,35,GOLD)
	copy6("Markiere den ROSE6-Pass und trage ihn in der Heimweg-Ausgabe mit Rosentor ein. Den dort ausgestellten HEIM6-Pass kannst du hier laden. Die beiden Spielstände bleiben unabhängig.",247,446,1115,108,23)
	key6(227,658,541,69,"copy","Pass ausstellen",2,"rose")
	key6(795,658,564,69,"read","Gast aufnehmen",1,"flag")
	tag6(["Gast der Wache","Das Tor wurde verteidigt","Die Familien sind in Sicherheit"][e6.deed],800,756,1102,19,GREEN)
	tag6("Besuch · "+e6.guest+" / Stufe "+num(e6.visit)+" / "+e6.gear+"   ·   +10 % Angriff" if e6.guest else "Der erste Gast verstärkt die Wache mit 10 % Angriff.",800,791,1271,23,GOLD)

