extends "res://ui/estate.gd"
var help_index=0
var coop_guest_pause=false
const GUIDE=[
["Vor der Schlacht","Die erste Welle","Wirb mit den Karten unten Truppen an. Zwei Magier und ein weiterer Bogenschütze sind ein guter Anfang. Tippe auf einen Kämpfer und dann auf seine Position oder ziehe ihn dorthin.","Stadt & Ausbau","Baue zuerst eine stabile Front auf. Unter Heer beförderst du ganze Gattungen. In der Gilde kannst du Aufträge einlösen, in der Schmiede Funde anlegen. Forschung kostet Kristalle.","Dein Begleiter","Theo sammelt Gold, stärkt die Moral und spürt Schatten auf. Sein Dackelblick stoppt die ganze Horde für fünf Spielsekunden. Er kann nicht verletzt werden."],
["Im Gefecht","Befehle","Deine Truppen greifen selbst an. Tippe ein Monster an, um den Beschuss zu bündeln. Für Feuer und Eis wählst du zuerst den Zauber und dann das Ziel. Die Zeit läuft dabei langsamer.","Stellung halten","Wechsle die Formation oder nutze die Taktikpause. Die Reserve öffnet das Tor. Schließe es rechtzeitig, damit die Angreifer den Bergfried nicht erreichen. Er fällt zuletzt.","Steuerung","Mit + und − oder dem Mausrad zoomst du. Ziehe die Landschaft zum Verschieben. Leertaste startet oder pausiert. T ruft Theo, E die Heldenkraft. Q und W wählen Feuer und Eis."],
["Das Abenteuer","Orden der schwarzen Rosen","Jeder Sieg stärkt den aktiven Helden. Auch die übrigen Helden lernen mit. Gib Talentpunkte unter Helden aus. Asgard ruft auf Stufe 50 den Schwarzen Heerbann.","Blutmond und Bosse","Alle sieben Wellen greifen Mutanten an. Achte auf Überraschungen hinter der Front. Jeder fünfte Angriff bringt einen Boss. Pläne schalten in der Schmiede legendäre Gegenstände frei.","Speichern","Jeder der drei Plätze hat ein eigenes Heer. Nach einem Neustart beginnst du in der letzten Vorbereitung. Im Pausenmenü findest du Übertragung und den gemeinsamen LAN-Modus."]]
func manual():
	screen("Feldhandbuch")
	for j in 5:
		button(Rect2(130+j*269,151,259,59),"help:"+num(j),["Vorbereitung","Gefecht","Abenteuer","Bestiarium","Ordenshalle"][j],2 if help_index==j else 0)
	if help_index==3:
		for j in 22:
			var x=139+int(j/6.0)*335
			var y=233+(j%6)*91
			fit("m"+num(11 if j==14 else j),Rect2(x,y,89,82))
			txt(FOES[j],x+99,y+47,22,GOLD if j in Sim.CHIEFS else LINEN,false,222,true)
		txt("Die Horde reagiert auf deine Armee. Fernkämpfer locken Tunnelgräber an, schwere Mauern reizen die Belagerer.",800,821,22,MUTE,true,1324)
	else:
		var words=GUIDE[help_index] if help_index<4 else ["Ordenshalle","Training ohne Risiko","Gehe oben auf Königreich und wähle Hauptstadt. Baue eine Taverne für die Elite oder die Akademie für deine Fähigkeiten. Im Sandkasten der Ordenshalle kannst du alles ausprobieren.","Theos Funde und Heldenrelikte","Nach Siegen gräbt Theo seltene Ausrüstung aus. Seine Relikte verstärken Asgard, Yuna oder Liora. Im Festungseditor kannst du Türme, Fallen und deine Frontlinie versetzen.","Die ewige Rose","Nach Welle 100 kannst du neu mit Prestige beginnen oder bis Welle 1.000 weiterkämpfen. Im Königreich kannst du 30 Reiche befreien und deine Gilde führen."]
		for j in 3:
			var y=236+j*180
			var key=[["p4","city","theo"],["fire","shield","legend4"],["legend0","m12","legend3"],[],["swords","theo","rose"]][help_index][j]
			circle_art(key,Vector2(238,y+77),65)
			txt(words[2*j+1],342,y+42,30,GOLD,false,1040,true)
			self.wrap(words[2*j+2],Rect2(342,y+59,1056,104),24,LINEN)
		txt("NEST84    ·    Falkenwacht 6.0    ·    Der Orden der schwarzen Rosen",800,820,20,GOLD,true)
func theo_page():
	screen("Theo   ·   Wächter der schwarzen Rosen")
	cover("theo",Rect2(139,158,593,635))
	draw_rect(Rect2(139,158,593,635),GOLD,false,2)
	txt("Der Dackelblick",789,234,44,LINEN,false,640,true)
	txt("EINMAL PRO WELLE    /    5 BIS 7 SEKUNDEN",790,292,24,GOLD)
	self.wrap("Im Kampf genügt ein Tipp auf Theos Porträt. Sogar der Dämonenfürst bleibt stehen. Frisch eintreffende Monster trifft der Blick für die verbleibende Zeit.",Rect2(790,325,639,143),26)
	self.wrap("Theo sammelt Gold ein, enttarnt versteckte Angreifer und stärkt den Mut deiner Soldaten. Wenn am Tor Ruhe ist, hält er ein Nickerchen. Theo ist unsterblich.",Rect2(790,479,639,151),25,LINEN)
	stamp("dog3",Vector2(966,752),97)
	button(Rect2(1125,659,280,84),"pet","Theo kraulen",1)
	txt("Dackelblick in "+num(d.gazes)+" gewonnenen Wellen",1116,800,21,GOLD,true,628)
func settings():
	screen("Pause   ·   Welle "+num(b.wave))
	circle_art("theo",Vector2(381,315),119)
	txt("Falkenwacht 6.0",381,504,39,LINEN,true,455,true)
	txt("NEST84    /    "+("LAN-Koop" if visiting else "Platz "+num(slot)),381,550,22,GOLD,true)
	txt(("Endlos" if d.endless else "Kampagne")+"   ·   "+ZONES[zone()],381,599,24,LINEN,true,442)
	button(Rect2(167,632,431,75),"close","Weiterspielen",1,"swords",31)
	var opt=[["music","Musik"],["voice","Stimmen"],["fx","Klänge"],["gore","Blutspuren"]]
	for i in opt.size():
		var entry=opt[i]
		var on=opts[entry[0]]
		button(Rect2(672+i%2*388,160+int(i/2.0)*89,372,77),"option:"+entry[0],entry[1]+"   ·   "+("Ein" if on else "Aus"),4 if on else 0)
	button(Rect2(672,339,372,78),"option:detail","Grafik   ·   "+["Sparmodus","Normal","Hoch"][opts.detail])
	button(Rect2(1060,339,372,78),"page:help","Feldhandbuch",0,"book")
	if b.sandbox or b.arena>=0 or get("trial"):
		button(Rect2(672,430,760,78),"v4:return","Training beenden",2,"rose")
	elif OS.has_feature("web"):
		button(Rect2(672,430,760,78),"v4:hall" if b.phase=="prep" else "close","Ordenshalle" if b.phase=="prep" else "Zurück zur Schlacht",2,"rose")
	else:button(Rect2(672,430,760,78),"page:coop","LAN-Koop   ·   "+("Verbunden" if coop.ready_peer else "Bis zu acht Spieler"),2)
	if !b.sandbox and b.arena<0 and !get("trial"):button(Rect2(672,522,760,78),"page:profile","Spielstände & Übertragung" if b.phase=="prep" else "Spielstände   ·   In der Vorbereitung",0 if b.phase=="prep" else 3,"legend3")
	button(Rect2(672,613,372,78),"retryask","Welle neu starten")
	if OS.has_feature("web"):button(Rect2(1060,613,372,78),"close","Zurück zum Spiel")
	else:button(Rect2(1060,613,372,78),"exitask","Spiel beenden")
	if OS.get_name() in ["Windows","Linux","macOS"]:
		button(Rect2(167,719,431,56),"full","Vollbild wechseln")
	txt("Übung · Dein Spielstand bleibt erhalten." if b.sandbox or b.arena>=0 or get("trial") else "Vor jeder Welle wird der Stand automatisch gespeichert." if status_save=="" else status_save,800,823,22,MUTE,true,1260)
func profiles():
	screen("Deine Spielstände")
	for i in 3:
		var a=slot_data[i]
		var r=Rect2(132+i*449,162,434,335)
		var x=r.get_center().x
		panel(r,i+1==slot,hit(r,"slot:"+num(i+1)))
		if a:
			cover(TERRAIN[mini(6,int((a.wave-1)%100/15.0))],Rect2(r.position+Vector2(5,5),Vector2(424,159)))
			fade(Rect2(r.position+Vector2(5,27),Vector2(424,141)),Color("#110f16"),true)
			circle_art(HEROES[a.hero],Vector2(x,244),54)
		else:fit("rose",Rect2(x-58,185,116,117),Color("#8b8182"))
		txt("Platz "+num(i+1)+("   ·   Aktiv" if slot==i+1 else ""),x,355,29,GOLD,true,388,true)
		txt(("Endlos" if a.endless else "Kampagne")+"   ·   "+("Gewonnen" if a.complete else "Welle "+num(a.wave)) if a else "Freier Platz",x,400,24,LINEN,true,387)
		txt("%d Gold   ·   %d Kristalle"%[a.gold,a.gems] if a else "Antippen zum Beginnen",x,446,22,MUTE,true,375)
	txt("Auf Platz "+num(slot),800,558,28,GOLD,true,526,true)
	button(Rect2(131,588,434,74),"reset:0","Neue Kampagne",0)
	button(Rect2(581,588,434,74),"reset:1","Neuer Endlosmodus",0)
	button(Rect2(1031,588,434,74),"transfer","Übertragen",2,"legend3")
	self.wrap("Wähle einen Platz zum Wechseln. Übertragen kopiert den Spielstand als Code. Jede Übernahme erfordert eine Bestätigung." if OS.has_feature("web") else "Wähle einen Platz zum Wechseln. Übertragen kopiert den Spielstand als Code oder über deinen eigenen WebDAV-Server. Jede Übernahme erfordert eine Bestätigung.",Rect2(170,702,1260,100),23,MUTE,true)
func coop_page():
	screen("Gemeinsame Wacht   ·   LAN-Koop")
	txt("Eine Mauer, bis zu acht Kommandanten",800,194,35,LINEN,true,1180,true)
	self.wrap("Öffne eine Partie im eigenen vertrauenswürdigen Heimnetz. Bis zu sieben Gäste geben die komplette Einladung ein. Der Gastgeber verwaltet Stadt, Gold, Spieltempo und Spielstand. Alle geben im Kampf Befehle.",Rect2(205,224,1190,123),24,MUTE,true)
	txt(coop.status,800,397,28,GOLD,true,1259)
	if coop.role=="host":
		txt(coop.invitation,800,500,40,LINEN,true,1109,true)
		if coop.invitation:button(Rect2(531,549,538,73),"copyroom","Einladung kopieren",2)
	elif coop.role=="":
		button(Rect2(173,454,466,88),"host","Partie öffnen",1)
		button(Rect2(743,565,637,74),"join","Als Gast beitreten",2)
		txt("Einladung vom Gastgeber",1058,447,22,GOLD,true)
	else:txt("Der Spielstand des Gastgebers bleibt auf seinem Gerät.",800,490,24,LINEN,true)
	if coop.role!="":button(Rect2(545,681,514,71),"disconnect","Verbindung beenden")
	txt("Privates IPv4-Netz    ·    UDP 45843    ·    Unverschlüsselt    ·    Raumcode fünf Minuten gültig",800,810,21,MUTE,true,1310)
func confirmation():
	screen("Sicher?")
	var task={"campaign":"Neue Kampagne beginnen","endless":"Endlosmodus starten","exit":"Spiel beenden","retry":"Welle erneut beginnen"}
	fit("rose",Rect2(683,176,234,229))
	txt(task.get(confirm,"Fortfahren"),800,472,38,LINEN,true,972,true)
	var msg="Der Durchlauf auf Platz "+num(slot)+" wird ersetzt. Forschung, Erfolge, freigeschaltete Helden und ihre Ausrüstung bleiben erhalten."
	if confirm in ["retry","exit"]:msg="Du kehrst beim nächsten Start zur letzten Vorbereitung zurück. Der Fortschritt innerhalb der aktuellen Schlacht geht verloren."
	self.wrap(msg,Rect2(308,508,984,122),25,MUTE,true)
	button(Rect2(364,666,408,87),"close","Abbrechen")
	button(Rect2(830,666,408,87),"accept","Bestätigen",1)
func outcome():
	var victory=page=="won" or page=="victory"
	var end=page=="won"
	var w=1000 if end else b.wave
	var title="Die Rose blüht" if end else "Die Mauer hält!" if victory else "Der Bergfried ist gefallen"
	if page=="victory" and w%7==0:title="Blutmond überstanden"
	screen(title,false,false)
	var key="theo" if end else TERRAIN[result.get("region",zone())] if victory else "ash"
	cover(key,Rect2(132,157,549,626))
	fade(Rect2(132,558,549,225),INK,true)
	draw_rect(Rect2(132,157,549,626),GOLD,false,2)
	txt("Welle "+num(w),406,706,43,LINEN,true,500,true)
	txt("%d Gegner besiegt"%(d.kills if end else b.kills),406,755,24,GOLD,true)
	if victory:
		var story="Birk stemmt sich gegen das Tor. Asgard will ihm helfen, doch Theo ist schneller. Mit der Nase stupst er den Riegel zur Seite. Zum ersten Mal seit hundert Nächten bleibt das Tor offen, bis alle zu Hause sind." if end else result.get("story",story_for(zone()))
		txt("Falkenwacht" if end else ZONES[result.get("region",zone())],1091,219,38,GOLD,true,632,true)
		self.wrap(story,Rect2(741,250,697,157),26,LINEN,true)
		txt(("+%d Gold   ·   +%d "%[result.get("gold",0),result.get("gems",0)])+("Kristall" if result.get("gems",0)==1 else "Kristalle"),1091,463,30,GOLD,true,680)
		var loot=result.get("loot","")
		var badge=result.get("medal","")
		var bonus=["","",""]
		if loot:bonus[0]="Beute   ·   "+loot
		if badge:bonus[1]="Erfolg   ·   "+badge
		if UNLOCK.has(w):bonus[2]="Neu im Orden   ·   "+NAMES[UNLOCK.find(w)]
		elif w%7==0 or w%10==0:bonus[2]="Seltener Bauplan für die Schmiede"
		for i in 3:txt(bonus[i],1091,517+i*38,23,PURPLE if i==0 else GREEN,true,692)
		button(Rect2(753,648,676,83),"next","Als Endlosspiel fortsetzen" if end else "Weiter zu Welle "+num(d.wave),1,"swords",29)
		if !end and !has_method("resolve5"):txt("Die nächste Vorbereitung ist gespeichert.",1091,774,20,MUTE,true)
	else:
		txt("Die Wache sammelt sich",1090,298,39,LINEN,true,692,true)
		self.wrap("Die Wache ist gefallen. Ihre Namen bleiben auf der Ehrentafel. Mit dem verbliebenen Gold kannst du eine neue Mannschaft anwerben." if d.get("empire",{}).get("hard",0) and !get("trial") else "Die Überlebenden ziehen sich zurück. Dein Stand vor der Welle ist gesichert. Ändere die Formation oder setze Theo erst ein, wenn die Gegner dicht beieinanderstehen.",Rect2(758,352,649,202),26,MUTE,true)
		button(Rect2(753,611,676,84),"retry","Zurück zur Vorbereitung",1,"shield",29)
func overlay():
	clickareas.clear()
	match page:
		"city","defense","troops","science","heroes","gear","records":
			screen("Der Orden der schwarzen Rosen",true)
			match page:
				"city":city()
				"defense":defense()
				"troops":school()
				"science":science()
				"heroes":champions()
				"gear":equipment()
				"records":records()
		"theo":theo_page()
		"help":manual()
		"map":world()
		"formation":formations()
		"recruit":recruitment()
		"pause":settings()
		"profile":profiles()
		"coop":coop_page()
		"confirm":confirmation()
		"victory","won","lost":outcome()

