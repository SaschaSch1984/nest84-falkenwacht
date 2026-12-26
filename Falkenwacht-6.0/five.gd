extends "res://chronicle.gd"

const HOUSE_ART=["gold","book","m11","coin","rose","skull","theo","flag"]
const ROSTER_DESC=["Heilendes Bollwerk","Schlag aus dem Schatten","Wut im Nahkampf","Explosive Geschosse","Feuer aus der Luft","Magische Salven","Beschwört Untote","Trampelschaden","Schwere Panzerung","Sturzflug"]
const HERO_PAIR=[[0,1],[0,2],[1,2],[3,0],[4,5],[0,6]]
const BOOST=["Angriff","Leben","Magie"]
const SPOTS=[Vector2(.14,.66),Vector2(.14,.32),Vector2(.34,.18),Vector2(.33,.51),Vector2(.38,.83),Vector2(.55,.65),Vector2(.54,.32),Vector2(.76,.19),Vector2(.84,.51),Vector2(.75,.82)]
func hud():
	super.hud()
	if b.phase=="prep" and !visiting:
		if !trial:
			button(Rect2(792 if coop.role else 557,128,244,58),"new:realm","Königreich",1,"flag",24)
			if !coop.role:button(Rect2(1050,100,286,58),"new:moviedemo","Theos Finale",2,"theo",24)
			if r5.raider>=0:button(Rect2(26,202,331,57),"new:lands","Überfall · Verteidigen!",1,"shield",22)
		elif trial in JOURNEYS:
			button(Rect2(26,128,255,58),"new:exit","Zurück ins Reich",2,"flag",22)
			button(Rect2(1350,99,229,59),"v4:fort","Bauplan",2,"tower",23)
			frame(Rect2(438,132,724,60),Color("#151623dc"),GOLD)
			txt(scenario5,800,172,26,LINEN,true,675,true)
		elif trial=="sandbox":
			button(Rect2(516,128,262,58),"new:realm","Reich testen",2,"flag",24)
		txt((("Nacht" if b.night else "Tag")+"  ·  "+Sim.SKY[b.climate]),1172,195,21,LINEN,true,290)
	if b.phase=="fight" and !visiting:
		var wait=ceili(b.avatar_cd)
		var xx=26
		var yy=276 if b.sandbox and !b.theo_saved else 199
		button(Rect2(xx,yy,253,56),"new:cast",R.MOVES[r5.move]+("  "+num(wait)+" s" if wait>0 else ""),0 if wait>0 else 4,"e5_"+num(r5.job%10),21)
		button(Rect2(xx,yy+63,253,56),"new:combat","Taktiken",2,"flag",22)
		txt(Sim.SKY[b.climate]+(" · Nacht" if b.night else ""),151,yy+151,20,LINEN,true,245)
		if b.titan>=0 and b.last_stand<=0 and cap_t<=0:
			frame(Rect2(1100,164,397,76),Color("#10101ae8"),LINE)
			txt(Sim.TITANS[b.titan],1298,192,23,GOLD,true,380,true)
			bar(Rect2(1113,200,370,12),float(b.titan_hp)/maxi(1,b.titan_max),RUBY)
			txt("Angriffsziel über Taktiken wählen",1298,231,16,LINEN,true,367)
func overlay():
	if !page.begins_with("five_"):
		super.overlay()
		return
	clickareas.clear()
	match page:
		"five_realm":realm5()
		"five_movie":movie_page()
		"five_combat":combat5()
		"five_lands":lands5()
		"five_capital":capital5()
		"five_avatar":avatar5()
		"five_elite":elite5()
		"five_bonds":bonds5()
		"five_titan":boss5()
		"five_dog":dog5()
		"five_dungeon":dungeon5()
		"five_forge":gear5()
		"five_stable":stable5()
		"five_guild":guild5()
		"five_quests":tasks5()
func outcome():
	if trial not in JOURNEYS:
		super.outcome()
		if !trial and page=="victory":txt(after5,1091,777,21,GOLD if r5.raider>=0 else MUTE,true,673)
		return
	var won=page=="victory"
	screen("Sieg jenseits der Mauer" if won else "Die Gilde zieht sich zurück",false,false)
	cover(TERRAIN[zone()],Rect2(131,156,572,630))
	fade(Rect2(131,415,572,371),INK,true)
	stamp("t5_"+num(titan5) if trial=="worldboss" else "e5_"+num(r5.job%10),Vector2(420,716),391)
	draw_rect(Rect2(131,156,572,630),GOLD,false,2)
	txt(scenario5,1080,249,38,GOLD,true,664,true)
	txt("%d Gegner besiegt"%b.kills,1080,321,25,LINEN,true,655)
	self.wrap(report5 if won else "Dein Heer hat sich in die Hauptstadt gerettet. Stelle mehr Truppen auf und versuche es erneut.",Rect2(756,389,646,120),27,GREEN if won else LINEN,true)
	if !won:button(Rect2(768,545,623,80),"retry","Erneut versuchen",1,"swords",27)
	elif trial=="worldboss":txt("Schaden am Weltboss · "+num(b.titan_damage),1080,555,25,PURPLE,true,620)
	button(Rect2(768,654,623,87),"new:exit","Zurück ins Reich",2,"flag",27)
func theo_page():
	super.theo_page()
	if !visiting and !trial:button(Rect2(790,654,296,85),"new:dog","Talente · "+num(r5.theo),2,"theo",23)
func chapter(title):
	screen(title)
	var x=882
	for unit in [["coin",num(b.gold)],["shield",num(r5.stone)+" Stein"],["gem",num(d.gems)]]:
		fit(unit[0],Rect2(x,55,43,48))
		txt(unit[1],x+50,91,23,PURPLE if unit[0]=="gem" else GOLD,false,115)
		x+=174
func title5(s,x=1100,y=218,w=676):
	txt(s,x,y,32,GOLD,true,w,true)
func line5(s,x,y,w,h=90,size=23,col=LINEN):
	self.wrap(s,Rect2(x,y,w,h),size,col,true)
func tile5(a,key,hero,head,detail5,cmd):
	var selected5=hit(a,"new:"+cmd)
	cover(key,a,Color.WHITE if selected5 else Color("#cec9cc"))
	if hero:
		glow(a.get_center(),a.size.y,Color("#ffd58c48"))
		stamp(hero,Vector2(a.get_center().x,a.end.y-28),a.size.y-32)
	fade(a,Color("#090918ff"),true)
	draw_rect(Rect2(a.position.x,a.end.y-63,a.size.x,63),Color("#0c0c19a9"))
	draw_rect(a,LINEN if selected5 else LINE,false,2)
	txt(head,a.position.x+14,a.end.y-37,25,LINEN,false,a.size.x-25,true)
	txt(detail5,a.position.x+14,a.end.y-11,18,GOLD,false,a.size.x-24)
func realm5():
	chapter("Jenseits der Mauer")
	var r=r5
	var entries=[
		["world","","Die 30 Reiche","%d von 500 Orten befreit"%R.owned(r)],
		["city","","Hauptstadt","%d von 8 Gebäuden errichtet"%(8-r.city.count(0))],
		["wood","e5_"+num(r.job%10),r.nick+" · Stufe "+num(R.level(r)),R.NAMES[r.job]+" · "+R.SPECS[r.job][r.spec]],
		["snow","e5_9","Elitekaserne","Zehn Truppengattungen"],
		["ash","t5_1","Weltbosse","%d von 6 bezwungen"%(6-r.trophies.count(0))],
		["zone2","asgard","Schwarze Rosen","%d von 6 Bündnissen"%r.bonds.count(1)],
		["theo","","Theos Talente","Stufe %d von 250"%r.theo],
		["zone3","m8","Dungeon","Tiefe · "+num(r.dungeons+1)],
		["fortress","e5_8","Runenschmiede","%d von 9 Setteilen"%r.parts.count(1)],
		["zone1","m11","Reittiere & Freunde",R.PETS[r.pet]+" · "+R.RIDES[r.mount]],
		["portal","rose","Gildenrang "+R.RANKS[r.guild],num(r.rep)+" Ansehen"],
		["field","book","Aufträge & Erfolge","%d von 100 Erfolgen"%r.badges.count(1)]]
	var indexes=[2,3,5,6,9] if trial else range(12)
	for k in indexes.size():
		var i=indexes[k]
		var item=entries[i]
		var a=Rect2(129+k%4*339,152+floori(k/4.0)*204,323,190)
		tile5(a,item[0],item[1],item[2],item[3],FIVEMENU[i])
	if trial:
		txt("Im Sandkasten kannst du Helden, Elite, Bündnisse, Theo und Begleiter ausprobieren.",800,659,27,LINEN,true,1250,true)
		button(Rect2(355,697,430,77),"new:weather","Wetter · "+("Auto" if r.climate<0 else Sim.SKY[r.climate]),2,"flag",25)
		button(Rect2(817,697,430,77),"new:cycle","Tageszeit · "+["Auto","Tag","Nacht"][r.cycle],2,"book",25)
	else:
		button(Rect2(133,775,345,58),"new:moviedemo","Theos Finale spielen",2,"theo",22)
		button(Rect2(1127,775,339,58),"v4:hall","Ordenshalle",0,"rose",22)
		txt("Alle fünf Minuten sammeln deine Orte Vorräte.",803,813,21,MUTE,true,613)
func movie_page():
	var t=movie5
	var first=t<7.4
	var area=Rect2(0,0,1600,900)
	cover("portal" if first else "wurst",area)
	if first:
		draw_rect(area,Color(.02,.012,.05,.38*(1-smoothstep(0.0,5.0,t))))
		for j in 3:
			draw_arc(Vector2(801,317),242+j*20,t*.48+2*j,t*.48+2*j+3.1,74,Color(1,.83,.44,.49),2.3,true)
		glow(Vector2(802,307),176+maxf(0,t-6.1)*460,Color("#fff5acd5"))
	if opts.detail>0:
		for j in 54:
			var p=Vector2(fposmod(59*j+42*sin(2*t+j),1600),fposmod(43*j-t*(30+j%9*17),875))
			glow(p,7+j%7,Color("#ffbc4988"))
			diamond(p,1.3+j%3,Color("#ffdf88e6"))
	draw_rect(Rect2(0,0,1600,44),Color("#080712f7"))
	draw_rect(Rect2(0,851,1600,49),Color("#080712f7"))
	fade(Rect2(0,520,1600,344),Color("#08050fff"),true)
	if first:
		txt("DER ORDEN DER SCHWARZEN ROSEN",800,664,23,GOLD,true,1000)
		var quote="Seit Anbeginn der Zeit fürchteten selbst die Götter seine Rückkehr." if t<3.9 else "Den Bezwinger der Drachen." if t<5.6 else "Den Vernichter der Welten."
		txt(quote,800,742,43,LINEN,true,1390,true,7)
		ornament(Vector2(800,786),350)
	else:
		txt("T H E O",800,661,35,GOLD,true,850,true)
		txt("Der göttliche Weltenverschlinger",800,738,64,LINEN,true,1410,true,7)
		if t>10.25:txt("Heute mit Leberwurst.",800,804,38,GOLD,true,1306,true)
	var flash=1.0-smoothstep(0,.35,absf(t-7.4))
	if flash>0 and opts.detail>0:draw_rect(area,Color(1,.91,.7,flash*.65))
	bar(Rect2(37,875,1526,5),t/13.3,GOLD)
	button(Rect2(1317,61,240,61),"new:skip","Überspringen" if first else "Zum Gefecht",0,"",21)
func combat5():
	screen("Schlachtbefehle")
	var r=r5
	var x=473
	title5(r.nick,x,225)
	circle_art("e5_"+num(r.job%10),Vector2(x,373),114)
	txt(R.MOVES[r.move],x,548,30,GOLD,true,580,true)
	txt("Übung · "+num(r.training[r.move]+training5)+" Einsätze",x,601,23,LINEN,true)
	button(Rect2(175,657,590,77),"new:cast","Wirken" if b.avatar_cd<=0 else "Bereit in "+num(ceili(b.avatar_cd))+" s",1 if b.avatar_cd<=0 else 3,"swords",26)
	title5("Die schwarzen Rosen",1110,222)
	button(Rect2(805,266,611,76),"new:pair",Sim.PAIRS[b.combo] if b.combo>=0 and !b.combo_used else "Bündnis fehlt" if b.combo<0 else "Bündnis genutzt",2 if b.combo>=0 and !b.combo_used else 3,"rose",24)
	button(Rect2(805,365,611,76),"new:god","Weltenverschlinger" if b.divine and !b.theo_saved else "Theo hat eingegriffen" if b.theo_saved else "Ab Theo-Stufe 100",2 if b.divine and !b.theo_saved else 3,"theo",25)
	if b.titan>=0:
		txt("Rüstung anvisieren",1110,502,26,GOLD,true,604,true)
		for j in 2:
			var state=num(b.plates[j])+" LP" if b.plates[j]>0 else "Zerstört"
			button(Rect2(804,538+91*j,611,73),"new:plate:"+num(j),["Schaden senken","Spezialattacken bremsen"][j]+" · "+state,4 if b.plate_target==j else 0,"shield",22)
	else:
		line5("Weltbosse haben zwei Rüstungsteile. Hier kannst du die Schwachstelle auswählen, die deine Truppen zuerst angreifen.",830,533,563,172,24,MUTE)
	txt(Sim.SKY[b.climate]+"   ·   "+Sim.WEATHER_EFFECT[b.climate],800,813,25,ICE,true)
func lands5():
	screen("Die 30 Reiche")
	button(Rect2(636,55,190,54),"six:atlas","Reich wählen",2,"flag",20)
	button(Rect2(843,55,188,54),"new:land:-1","Zurück")
	button(Rect2(1201,55,186,54),"new:land:1","Weiter")
	txt("%d / 50"%(kingdom+1),1116,91,23,GOLD,true)
	var box=Rect2(135,160,842,596)
	cover(R.SCENES[kingdom%12],box)
	draw_rect(box,Color("#15122466"))
	draw_rect(box,GOLD,false,2)
	var prev=Vector2.ZERO
	for i in 10:
		var k=kingdom*10+i
		var p=box.position+box.size*SPOTS[i]
		if i:draw_dashed_line(prev,p,GOLD if r5.hold[k-1] else MUTE,4,10)
		prev=p
	for i in 10:
		var k=kingdom*10+i
		var p=box.position+box.size*SPOTS[i]
		var ours=r5.hold[k]
		var war=r5.raider==k
		if k==site5:glow(p,96,GOLD)
		var key=["town","coin","tower","p3","farm","gem","farm","skull","flag","fortress"][i]
		if i==0:key="city"
		circle_art(key,p,38,Color("#ff7268") if war else GREEN if ours else GOLD if k==site5 else MUTE)
		var label="Überfall!" if war else R.SITES[i]
		txt(label,p.x,p.y+59,18,GREEN if ours and !war else LINEN,true,149)
		hit(Rect2(p-Vector2(63,46),Vector2(126,108)),"new:position:"+num(i))
	title5(R.province(kingdom),1229,217,433)
	txt(R.SITES[site5%10],1229,282,29,LINEN,true,431,true)
	line5("Vorteil für deinen Orden",1017,329,422,56,22,MUTE)
	txt(R.LAND_BONUS[site5%10],1228,422,33,GOLD,true,421,true)
	var owned=r5.hold[site5]
	var under=r5.raider==site5
	line5("Rohstoffe kommen nach Siegen und alle fünf Minuten. Bei einem Überfall hast du bis zum nächsten Kampagnensieg Zeit.",1016,472,424,166,22,LINEN)
	button(Rect2(1011,662,437,80),"new:march","Verteidigen" if under else "In deinem Besitz" if owned else "Erobern",1 if under or !owned else 4,"swords",25)
	var v=R.income(r5)
	txt("Befreit  %d / 500     ·     Ertrag je Sieg  %d Gold, %d Stein und %d Kristalle"%[R.owned(r5),v[0],v[1]+3,v[2]],800,816,24,GOLD,true,1292)
func capital5():
	chapter("Hauptstadt")
	var r=r5
	var box=Rect2(135,158,797,495)
	cover("city",box)
	draw_rect(box,Color("#120f2233"))
	for j in 9:
		var u=fposmod(tm*(.019+j*.0006)+j*.167,1.)
		var lane=(j%3)*3
		var p=SPOTS[lane].lerp(SPOTS[lane+1],u*2) if u<.5 else SPOTS[lane+1].lerp(SPOTS[lane+2],2*u-1)
		stamp("u0-"+num(int(tm*9+j)%6) if j%3 else "u6",box.position+p*box.size+Vector2(0,29),45)
	for j in 10:
		var p=box.position+SPOTS[j]*box.size
		var who=r.capital.find(j)
		var key=HOUSE_ART[who] if who>=0 else ""
		if who>=0:
			circle_art(key,p,34,GOLD if who==tower5 else LINE)
			txt(R.BUILD[who],p.x,p.y+53,17,GOLD if who==tower5 else LINEN,true,142)
		else:
			draw_circle(p,28,Color("#14111ee3"))
			draw_arc(p,28,0,TAU,36,GOLD,2,true)
			txt("+",p.x,p.y+10,30,LINEN,true)
		hit(Rect2(p-Vector2(47,39),Vector2(94,90)),"new:plot:"+num(j))
	draw_rect(box,GOLD,false,2)
	for j in 8:
		button(Rect2(135+j%4*201,677+floori(j/4.0)*70,190,61),"new:tower:"+num(j),R.BUILD[j]+" "+num(r.city[j]),2 if tower5==j else 0,"",20)
	var n=r.city[tower5]
	title5(R.BUILD[tower5]+" · "+num(n)+"/5",1200,211,445)
	line5(R.BENEFITS[tower5],970,244,467,137,23)
	button(Rect2(967,392,478,76),"new:build","%d Gold · %d Stein"%[70+65*n,10+8*n] if n<5 else "Voll ausgebaut",1 if n<5 else 3,"tower",24)
	line5("Wähle unten ein Gebäude. Tippe auf einen Bauplatz, um es zu versetzen. Beim Bauen wird automatisch ein freier Platz gewählt.",976,490,461,128,20,MUTE)
	match tower5:
		2:
			button(Rect2(967,652,478,72),"new:hatch","Geschlüpft" if r.pets[3] else R.detail(maxi(0,r.egg-R.now())) if r.egg else "Ei ausbrüten · 90 Gold, 5 Stein, 3 Kristalle",2,"m11",21)
		3:
			for j in 2:button(Rect2(967,630+j*76,478,68),"new:swap:"+num(j),["15 Stein","2 Kristalle"][j]+" · "+num([110,160][j]-n*10)+" Gold",2,"coin",22)
		7:
			if r.return_at:txt("Rückkehr in "+R.detail(maxi(0,r.return_at-R.now())),1200,685,27,GOLD,true,446)
			else:
				txt("Handelsschiff · 35 Gold und 4 Stein",1200,638,23,GOLD,true,452)
				for j in 3:button(Rect2(970+j*161,667,149,73),"new:voyage:"+num(j),["1 Min.","10 Min.","1 Std."][j],2)
		_:
			var target5=["elite","avatar","stable","forge","guild","elite","dog","quests"][tower5]
			button(Rect2(967,658,478,76),"new:"+target5,["Elitekaserne","Fähigkeiten","Drachen","Markt","Gildenhaus","Nekromanten","Theos Talente","Reisen"][tower5],2,HOUSE_ART[tower5],23)
	if !n:txt("Zuerst Stufe 1 errichten.",1202,803,21,GOLD,true,442)
func avatar5():
	screen("Dein Charakter")
	var r=r5
	var bonus=R.mods(r)
	frame(Rect2(132,148,390,671),Color("#201929"),LINE)
	cover(R.SCENES[r.job%12],Rect2(141,240,372,342),Color("#cfd0db"))
	fade(Rect2(141,310,372,272),INK,true)
	stamp("e5_"+num(r.job%10),Vector2(327,554),287)
	title5(R.NAMES[r.job],328,615,354)
	txt(R.SPECS[r.job][r.spec]+"  ·  Stufe "+num(R.level(r)),328,656,23,LINEN,true,360)
	bar(Rect2(161,677,330,12),float(r.xp%60)/60,GOLD)
	button(Rect2(164,717,323,70),"new:name","Name übernehmen",2,"",22)
	txt("+%d %% Angriff     +%d %% Leben     +%d %% Magie"%bonus,1053,94,23,GOLD,true,663)
	for j in 20:
		button(Rect2(552+j%4*230,149+floori(j/4.0)*62,220,53),"new:job:"+num(j),R.NAMES[j],2 if r.job==j else 0,"",20)
	txt("Spezialisierung · Wähle jederzeit neu",557,499,24,LINEN,false,866,true)
	for j in 3:
		button(Rect2(552+j*306,519,297,60),"new:special:"+num(j),R.SPECS[r.job][j]+" · "+BOOST[(r.job+j)%3],4 if r.spec==j else 0,"",20)
	txt("Aktive Fähigkeit · Klassenbonus für "+R.MOVES[R.AFFINITY[r.job]],557,623,24,LINEN,false,855,true)
	for j in 6:
		button(Rect2(552+j%3*306,641+floori(j/3.0)*70,297,59),"new:move:"+num(j),R.MOVES[j]+" · "+num(r.training[j]),4 if r.move==j else 3 if j>=2 and !r.city[1] and !trial else 0,"",21)
	txt("Die Akademie schaltet vier weitere Fähigkeiten frei." if !r.city[1] and !trial else "Jeder Einsatz trainiert deine Fähigkeit, sobald du das Gefecht gewinnst.",1000,812,20,MUTE,true,883)
func elite5():
	chapter("Elitekaserne")
	var r=r5
	for j in 10:
		var x=131+j%5*271
		var y=149+floori(j/5.0)*303
		var q=Rect2(x,y,256,288)
		panel(q,r.crew[j]>0,false)
		glow(Vector2(x+126,y+91),136,Color("#bf804053"))
		stamp("e5_"+num(j),Vector2(x+129,y+133),122)
		txt(Sim.ELITE[j],x+128,y+161,23,GOLD,true,244,true)
		txt(R.leader(r,j)+" · "+num(r.vets[j]),x+128,y+187,18,GREEN if r.vets[j]>2 else MUTE,true,241)
		txt(ROSTER_DESC[j],x+128,y+209,17,MUTE,true,241)
		button(Rect2(x+10,y+222,236,56),"new:hire:"+num(j),"Voll · 2/2" if r.crew[j]==2 else ("Gratis" if trial else num(R.price(r,j))+" Gold")+" · "+num(r.crew[j])+"/2",4 if r.crew[j]==2 else 1,"coin",19)
	if r.city[0] or trial:
		txt("Nach drei überlebten Einsätzen wird ein Soldat Veteran. Ab zehn führt er seine Einheit und stärkt das Heer.",800,804,22,LINEN,true,1290)
	else:button(Rect2(382,766,835,66),"new:capital","Errichte zuerst eine Taverne in deiner Hauptstadt",2,"tower",23)
func boss5():
	screen("Die sechs Weltbosse")
	txt("Rüstung brechen · Drei Kampfphasen",1106,93,22,GOLD,true,560)
	var r=r5
	for i in 6:
		var x=133+(i%3)*273
		var y=154+floori(i/3.0)*334
		var q=Rect2(x,y,258,319)
		cover(["ash","zone3","wood","zone2","snow","zone0"][i],q,Color("#9896a1"))
		fade(q,INK,true)
		stamp("t5_"+num(i),Vector2(x+128,y+207),174)
		var focus=hit(q,"new:giant:"+num(i))
		draw_rect(q,LINEN if focus else GOLD if i==titan5 else LINE,false,4 if i==titan5 else 2)
		txt(Sim.TITANS[i],x+129,y+256,24,LINEN,true,240,true)
		txt(num(r.trophies[i])+" Siege",x+129,y+295,22,GREEN if r.trophies[i] else GOLD,true,233)
	title5(Sim.TITANS[titan5],1218,231,476)
	line5(["Drei Mäuler speien Feuer über die Front.","Sein Knochenheer erhebt sich aus der Erde.","Er donnert mit seinen Geschützen gegen das Tor.","Die Königin ruft eine Brut aus der Tiefe.","Sein Sturzflug bedroht die Reihen der Wache.","Finsternis hüllt seine Leibgarde ein."][titan5],983,275,463,114,24)
	line5("Wähle im Kampf unter Taktiken ein Rüstungsteil. Zerstöre es, um Schaden oder Spezialangriffe abzuschwächen.",983,412,463,169,22,MUTE)
	txt("%d Kristalle und zwei Runen"%[4 if r.trophies[titan5] else 18+titan5*5],1215,627,23,PURPLE,true,457)
	button(Rect2(982,677,463,85),"new:challenge","Herausfordern",1,"skull",26)
func bonds5():
	screen("Der Orden der schwarzen Rosen")
	var r=r5
	var j=story5
	var done=r.bonds[j]>0
	var ok=R.available(d,j) or done or trial!=""
	for k in 6:
		button(Rect2(129,157+k*105,503,92),"new:story:"+num(k),Sim.PAIRS[k],4 if r.pair==k else 2 if k==j else 0,HEROES[HERO_PAIR[k][0]],25)
	var l=HERO_PAIR[j]
	cover("zone2",Rect2(667,155,789,258))
	fade(Rect2(667,155,789,258),INK,true)
	for n in 2:circle_art(HEROES[l[n]],Vector2(953+207*n,268),90)
	txt(R.PARTNERS[j],1060,398,28,GOLD,true,739,true)
	line5(R.LINES[j][int(done)],677,437,761,117,25,LINEN)
	txt(R.JOBS[j],1059,585,22,GREEN if ok else MUTE,true,763)
	line5(["Ghule flankieren die Horde und Dolche treffen die Bosse.","Zwei Wächter, ein Pfeilhagel und 22 % Heilung.","Dolche und Pfeile enttarnen die Feinde.","Eis fesselt die Horde und ruft zwei Magier.","Oskar und vier Ghule holen bis zu vier Gefallene zurück.","Neun Kämpfer rufen die Legionen. Das Horn stärkt acht Sekunden lang dein Heer."][j],680,610,751,71,21,PURPLE)
	button(Rect2(677,703,760,82),"new:combos:"+num(j),"Ausgewählt · Einsatz über Taktiken" if r.pair==j else "Angriff auswählen" if done else "Bündnis schließen" if ok else "Auftrag noch offen",4 if r.pair==j else 1 if ok else 3,"rose",24)
func dog5():
	screen("Theos Talentbaum")
	var r=r5
	cover("wurst" if r.theo>=100 else "theo",Rect2(135,158,477,515))
	fade(Rect2(135,414,477,259),INK,true)
	draw_rect(Rect2(135,158,477,515),GOLD,false,2)
	txt("Theo   ·   Stufe "+num(r.theo),371,571,33,GOLD,true,443,true)
	txt("Göttlicher Weltenverschlinger" if r.theo>=100 else "Seine Macht wächst mit jedem Sieg.",371,620,21,LINEN,true,447)
	bar(Rect2(153,641,442,11),r.theo/250.0,GOLD)
	if !trial:button(Rect2(135,703,477,82),"new:moviedemo","Finale im Sandkasten",1,"theo",25)
	else:txt("Im Gefecht über Taktiken rufen.",372,746,21,GOLD,true)
	for i in 8:
		var n=R.UNLOCK[i]
		var y=151+i*84
		var enabled=r.talents[i]==1
		var x=697
		if i<7:draw_line(Vector2(x,y+39),Vector2(x,y+123),GOLD if r.theo>=R.UNLOCK[i+1] else LINE,3,true)
		draw_circle(Vector2(x,y+39),26,Color("#2b191c"))
		draw_arc(Vector2(x,y+39),25,0,TAU,33,GOLD if r.theo>=n else MUTE,2,true)
		txt(n,x,y+47,20,GOLD,true)
		txt(R.TALENTS[i],749,y+31,23,GREEN if enabled else LINEN,false,521,true)
		txt(R.THEO_DESC[i],749,y+59,19,MUTE,false,520)
		button(Rect2(1289,y+7,157,63),"new:ability:"+num(i),"Aktiv" if enabled else "Lernen" if r.theo>=n else "Stufe "+num(n),4 if enabled else 2 if r.theo>=n else 3,"",19)
func dungeon5():
	chapter("Die Tiefen von Falkenwacht")
	var r=r5
	cover("zone3",Rect2(134,157,610,649))
	fade(Rect2(134,412,610,394),INK,true)
	stamp("m8",Vector2(431,675),367)
	txt("Ebene "+num(r.dungeons+1),437,743,40,LINEN,true,540,true)
	title5("Hinter der Falltür",1108,235,649)
	line5("Theo hat einen Luftzug unter der alten Taverne entdeckt. Jeder Abstieg führt euch an einen anderen Ort. Wache und Wetter wechseln mit dem Weg.",786,280,643,175,25)
	line5("Eine bestandene Ebene bringt dir eine Rune und ein legendäres Setteil. Hast du alle neun gefunden, gibt es stattdessen sechs Kristalle.",789,465,636,158,23,GOLD)
	button(Rect2(804,645,605,79),"new:descent","In die Tiefe",1,"skull",26)
	button(Rect2(804,744,605,59),"new:forge","Zur Runenschmiede",0,"anvil",22)
func gear5():
	chapter("Runenschmiede")
	var r=r5
	for j in 3:
		var x=136+448*j
		button(Rect2(x,157,430,72),"new:stock:"+num(j),["Schwarze Rose","Frostkrone","Nachtwache"][j],2 if j==r.set_id else 0,"shield",24)
		frame(Rect2(x,252,430,267))
		circle_art(["swords","shield","gem"][j],Vector2(x+213,339),64)
		var yes=r.parts[r.set_id*3+j]
		txt(R.GEAR[r.set_id][j],x+213,455,28,GOLD if yes else MUTE,true,397,true)
		txt("+8 % "+BOOST[j] if yes else "Im Dungeon finden",x+213,493,21,GREEN if yes else MUTE,true,385)
		button(Rect2(x,581,430,66),"new:gem:"+num(j),R.RUNES[j]+" · "+BOOST[j]+" · "+num(r.runes[j]),2 if rune5==j else 0,"gem",21)
		var t=r.sockets[j]
		button(Rect2(x,664,430,76),"new:socket:"+num(j),R.RUNES[t]+" entfernen" if t>=0 else "Sockel "+num(j+1)+" belegen",4 if t>=0 else 0,"",23)
	txt("Setbonus bei 3 Teilen · +24 % "+BOOST[r.set_id]+"     /     Rune wählen und in einen freien Sockel einsetzen · +9 %",800,558,21,LINEN,true,1305)
	txt("Alle Runen lassen sich wieder entnehmen. Sie bleiben beim Setwechsel aktiv.",800,799,22,MUTE,true)
func stable5():
	chapter("Gefährten und Reittiere")
	var r=r5
	for j in 4:
		var x=136+j*335
		frame(Rect2(x,154,317,306))
		circle_art(["theo","m1","h0","m11"][j],Vector2(x+159,252),77)
		txt(R.PETS[j],x+159,366,25,GOLD,true,287,true)
		button(Rect2(x+14,383,289,61),"new:pet:"+num(j),"Aktiv" if r.pet==j else "Mitnehmen" if r.pets[j] else "Drachenhort" if j==3 else "110 Gold · 2 Kristalle",4 if r.pet==j else 0,"",20)
		frame(Rect2(x,477,317,274))
		fit(["u0","u2","e5_9","e5_4"][j],Rect2(x+63,488,192,132))
		txt(R.RIDES[j],x+159,647,24,LINEN,true,286,true)
		var unlock=[true,r.wins>=3,r.dungeons>=2,r.pets[3]==1][j]
		button(Rect2(x+14,669,289,60),"new:mount:"+num(j),"Aktiv" if r.mount==j else "Auswählen" if unlock else ["","3 Siege","2 Dungeons","Drachenhort"][j],4 if r.mount==j else 0 if unlock else 3,"",20)
	txt("Spalten 2 bis 4 stärken Angriff, Leben oder Magie · Gefährte +10 %, Reittier +12 %. Theo bleibt immer dabei.",800,809,22,MUTE,true,1306)
func guild5():
	chapter("Gildenhaus")
	var r=r5
	cover("city",Rect2(130,152,562,653))
	fade(Rect2(130,152,562,653),INK,true)
	circle_art("rose",Vector2(412,378),141)
	txt("Gildenrang "+R.RANKS[r.guild],412,633,43,GOLD,true,481,true)
	txt("%d Ansehen"%r.rep,412,697,29,LINEN,true)
	title5("Dein Eid ist freiwillig",1084,226,673)
	line5("Schlachten, Ausfälle und Aufträge bringen Ansehen. Du bestimmst, wann du aufsteigst. Jeder neue Rang gibt dem Heer 3 % mehr Angriff, Leben und Magie.",759,269,644,154,24)
	for j in 9:
		var x=788+73*j
		var edge=GOLD if j<=r.guild else MUTE
		diamond(Vector2(x,491),34,Color("#6c4323") if j<=r.guild else Color("#211c29"))
		txt(R.RANKS[j],x,500,21,edge,true,59,true)
		txt(R.REP[j],x,565,18,MUTE,true,69)
	if r.guild<8:
		button(Rect2(754,621,665,80),"new:rank","In Rang "+R.RANKS[r.guild+1]+" aufsteigen" if r.city[4] else "Gildenhaus in der Hauptstadt errichten",1 if r.rep>=R.REP[r.guild+1] and r.city[4] else 3,"rose",24)
	else:txt("Höchster Rang erreicht",1080,685,30,GOLD,true)
	button(Rect2(754,722,665,64),"new:quests","Aufträge ansehen",0,"book",23)
func tasks5():
	chapter("Aufträge und Erfolge")
	var r=r5
	for j in 4:
		var period=r.daily if j<2 else r.weekly
		var goal5=[1,30,8,300][j]
		var done=period[2+j%2]
		var amount=period[j%2]
		var x=134+j*336
		frame(Rect2(x,159,316,195))
		txt(("Heute" if j<2 else "Diese Woche")+" · "+R.TASKS[j%2],x+158,197,22,GOLD,true,298,true)
		txt(num(amount)+" / "+num(goal5),x+158,236,23,LINEN,true)
		button(Rect2(x+13,266,290,64),"new:errand:"+num(j),"Abgeholt" if done else "Abholen · "+num(3 if j<2 else 12),4 if done else 1 if amount>=goal5 else 3,"gem",21)
	button(Rect2(135,384,215,59),"new:badgepage:-1","Zurück")
	button(Rect2(1241,384,215,59),"new:badgepage:1","Weiter")
	txt(R.TASKS[medal5]+"  ·  "+num(medal5+1)+"/10",800,424,29,GOLD,true,800,true)
	var count=R.totals(d)[medal5]
	for j in 10:
		var x=137+(j%5)*269
		var y=468+floori(j/5.0)*139
		var goal5=R.GOALS[medal5][j]
		var n=medal5*10+j
		var state=r.badges[n]
		txt(num(count)+" / "+num(goal5),x+123,y+28,21,LINEN,true)
		button(Rect2(x,y+49,246,64),"new:badge:"+num(n),"Abgeholt" if state else "+2 Kristalle",4 if state else 2 if count>=goal5 else 3,"gem",21)
	txt("Erfolge · %d / 100     ·     Aufträge wechseln um 00 Uhr UTC, die Woche beginnt montags."%r.badges.count(1),800,806,21,MUTE,true,1288)
