extends RefCounted
const INTACT=preload("res://fortress.webp")
const RUIN=preload("res://ruin6.webp")
const THRONE=preload("res://wurstheim.webp")
const THEO=preload("res://wurst.webp")
const RIFT=preload("res://portal.webp")
var g
var h
var note=""
var field
var out=false
var image
var blade=0
var default6={"name":"Die Wache","lv":1,"wall":1500,"places":0,"weapon":"Wachschwert","theo":0,"roses":0,"deed":0,"trail":0,"path":0,"imported":false,"forged":false}
var state:
	get:return g.s.wacht
func setup():
	h=g.hud
	if not g.s.has("wacht"):g.s.wacht=default6.duplicate(true)
	state.merge(default6)
	out=false
	note=""
	blade=g.inv.ITEMS.size()-1
	apply_blade()
	if not is_instance_valid(field):
		field=LineEdit.new()
		h.add_child(field)
		field.visible=false
		field.add_theme_font_override("font",h.body)
		field.add_theme_font_size_override("font_size",19)
		field.max_length=1400
		field.text_submitted.connect(func(_value):act("read"))
	field.text=""
func apply_blade():
	g.inv.ITEMS[blade][2]=6+mini(15,int(state.places/35.))+int(state.roses/2)
	if state.forged:g.s.aliases[blade]=state.weapon
func quest():
	return ["fwCaptain","fwKitchen","fwTheo","leave"][state.trail]
func spawn():
	g.new_npc("fwCaptain",Vector2(0,-5.7),"asgard","Asgard · Kartenraum")
	g.new_npc("fwForge",Vector2(9,-5),"smith","Wachschmiedin")
	g.new_npc("fwKitchen",Vector2(9,4.8),"yuna","Yuna · Küche")
	g.new_npc("fwPass",Vector2(-9,-5.),"tavia","Tavia · Reisepässe")
	if state.trail<3:g.new_npc("fwTheo",Vector2(-10,6.6),"theo","Theo")
	g.npcs.leave.title="Tor nach Aurecanto"
func intro():
	g.story.dialog("Der Riss im Südtor","Deine letzte Erinnerung ist ein Spaziergang in der Eifel. Du erwachst auf kalten Steinplatten. An deiner Hand hängt eine leere Leine. Hinter einer Tür klirrt Geschirr.",[["Zu Asgard","walk:fwCaptain"],["Reisepass einlesen","fw:panel"],["Selbst erkunden","close"]],"Falkenwacht   /   Die leere Leine")
func say(who,text,actions):
	g.story.dialog(who,text,actions,"Falkenwacht   /   Die leere Leine")
func encounter(id):
	var r=state
	match id:
		"leave":
			if r.trail<3:
				say("Spuren im Stein","Die Pfotenabdrücke führen weiter in die Halle. Dein kleiner Gefährte muss noch hier sein.",[["Zur nächsten Spur","walk:"+quest()],["Bleiben","close"]])
			else:g.leave()
		"fwCaptain":
			if r.trail==0:
				say("Asgard","„Ein Hund? Kurze Beine und der Blick eines Königs? Er hat zwei Wachen entwaffnet. Yuna wollte wissen, wo die Leberwurst geblieben ist. Hilfst du erst bei der Wache?“",[["Das Tor halten","fw:guard"],["Zivilisten retten","fw:help"],["Überlegen","close"]])
			elif r.trail<3:
				say("Asgard","„Meine Männer suchen den Dieb noch immer auf Augenhöhe.“ Asgard sieht an dir hinab. „Sag ihnen bitte nichts.“",[["Zur Spur","walk:"+quest()],["Die Festung ansehen","fw:panel"]])
			else:
				var memory="Du hast für den Schutz der Familien gesorgt." if r.path==2 else "Du hast am Tor Wache gehalten."
				if r.deed==1:memory+=" Die Rosen erinnern sich an deinen Schild vor dem Tor."
				if r.deed==2:memory+=" Die Familien haben eine Rose für dich hinterlegt."
				say("Asgard",memory+" „"+r.name+" hält "+str(r.places)+" Gebiete. Dein Name steht am Feuer unserer Wacht.“",[["Reisepass","fw:panel"],["Zur Schmiede","walk:fwForge"],["Zum Ausgang","walk:leave"]])
		"fwKitchen":
			if r.trail==0:say("Yuna","„Asgard wollte dich sehen. Hast du zufällig eine braune Wurst mit vier Füßen vorbeilaufen sehen?“",[["Zu Asgard","walk:fwCaptain"],["Bleiben","close"]])
			elif r.trail==1:say("Yuna","Auf dem Küchentisch liegt eine königliche Krone. Ein Happen fehlt. „Der einzige Zeuge hat Schlappohren und sitzt hinter den Fässern. Nimm das letzte Stück mit.“",[["Wurst mitnehmen","fw:lure"],["Später","close"]])
			elif r.trail==2:say("Yuna","„Psst. Hinter den Fässern, bei der goldenen Truhe.“",[["Zur Truhe","walk:fwTheo"],["Bleiben","close"]])
			else:say("Yuna","„Seine Majestät hat das Abendessen heute allein für sich beschlagnahmt.“",[["Zum Tor","walk:leave"],["Weiter","close"]])
		"fwTheo":
			if r.trail!=2:return
			var story="Auf seinem Rücken hängt ein roter Faden. Der Dackel hebt die Nase. Als er die Leberwurst erkennt, setzt er seinen unwiderstehlichen Blick auf."
			if r.theo>0:story="Erst gestern besiegte er den Metzger der Verdammnis. Heute will der göttliche Weltenverschlinger nur, dass du ihm den Bauch kraulst."
			say("Theo",story,[["Theo umarmen","fw:found"],["Noch kurz warten","close"]])
		"fwPass":open()
		"fwForge":
			if not r.imported:say("Wachschmiedin","„Tavia kann deine Waffe durch den Riss abzeichnen. Bring ihr einen ROSE6-Pass aus Falkenwacht.“",[["Zu Tavia","walk:fwPass"],["Pass öffnen","fw:panel"],["Später","close"]])
			else:say("Wachschmiedin","„Ich schmiede ein Gegenstück der Waffe für dich. Die andere bleibt in Falkenwacht.“  "+r.weapon+" · +" +str(g.inv.ITEMS[blade][2])+" Angriff. Ein neuer Pass ersetzt die Vorlage.",[["Klinge anlegen","fw:forge"],["Pass öffnen","fw:panel"],["Später","close"]])
		_:return false
	return true

func clean(s,n):
	if !(s is String):return ""
	var safe=""
	for ch in s:
		if ch.unicode_at(0)>=32 and ch.unicode_at(0)<0x2028 and not ch in ["<",">","[","]","%"]:safe+=ch
	return safe.strip_edges().left(n)
func passport():
	var weapon=g.inv.label(g.s.worn.get("weapon",0))
	var deed=state.path
	if g.s.rose==1:deed=2
	if g.s.rose<0:deed=1
	return "HEIM6-"+Marshalls.raw_to_base64(JSON.stringify({"name":clean(g.s.name,20),"lv":g.s.lv,"weapon":clean(weapon,24),"deed":deed}).to_utf8_buffer())
func decode(code):
	if not code.begins_with("ROSE6-") or code.length()>1400 or code.length()<14 or (code.length()-6)%4!=0:return {}
	var alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/="
	for ch in code.substr(6):
		if not ch in alphabet:return {}
	var data=Marshalls.base64_to_raw(code.substr(6))
	if data.size()==0 or Marshalls.raw_to_base64(data)!=code.substr(6):return {}
	var p=JSON.parse_string(data.get_string_from_utf8())
	if !(p is Dictionary):return {}
	var d={}
	d.name=clean(p.get("name"),20)
	d.weapon=clean(p.get("weapon"),26)
	if d.name=="" or d.weapon=="":return {}
	for k in ["lv","wall","places","theo","roses","deed"]:
		var x=p.get(k)
		if not (x is int or x is float) or not is_finite(x) or x<0 or x>100000000 or int(x)!=x:return {}
		d[k]=int(x)
	if d.lv<1 or d.lv>999 or d.places>500 or d.roses>8 or d.deed>2:return {}
	d.imported=true
	return d
func open():
	out=false
	field.text=""
	note=""
	g.show_screen("passport")
func act(cmd):
	var r=state
	match cmd:
		"guard","help":
			if r.trail!=0:return
			r.path=1 if cmd=="guard" else 2
			r.trail=1
			g.track=quest()
			g.atlas.rep("asgard" if cmd=="guard" else "yuna",5)
			say("Die leere Leine",("Dein Schild hält, bis die Schützen eintreffen." if cmd=="guard" else "Alle Familien schaffen es durch die Hintertür.")+" Aus der Küche hörst du ein einzelnes, triumphierendes Bellen.",[["Zu Yuna","walk:fwKitchen"],["Selbst suchen","close"]])
		"lure":
			if r.trail!=1:return
			r.trail=2
			g.snd("bark")
			g.npcs.fwTheo.ob.visible=true
			g.track=quest()
			g.walk_to(quest())
		"found":
			if r.trail!=2:return
			r.trail=3
			g.npcs.fwTheo.ob.visible=false
			g.dog=g.a+Vector2(.6,.5)
			g.theo.position=g.v3(g.dog)
			g.track="leave"
			g.snd("bark")
			g.gain(35,12,1)
			g.pulse(g.a,g.GOLD,1.8)
			say("Ein vertrautes Gesicht","Er nimmt erst die Wurst. Dann klettert er auf deinen Schoß und drückt sich ganz fest an dich. Theo folgt dir ab jetzt dauerhaft. +35 Erfahrung, 12 Kupfer und ein Lernpunkt.",[["Nach Aurecanto","fw:return"],["An der Wacht bleiben","close"],["Reisepass","fw:panel"]])
		"forge":
			if not r.imported:return
			if not g.inv.have(blade):
				if g.inv.carried()>=g.inv.capacity():
					say("Wachschmiedin","„Mach bitte einen Platz im Gepäck frei.“",[["Ausrüstung","pack"],["Später","close"]])
					return
				g.inv.deposit(blade,1)
			r.forged=true
			apply_blade()
			g.show_screen("")
			g.toast(g.inv.equip(blade))
		"panel":open()
		"write":
			out=true
			field.editable=false
			field.text=passport()
			field.select_all()
			if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
				DisplayServer.clipboard_set(field.text)
				note="HEIM6-Pass kopiert · In Falkenwacht einfügen."
			else:note="HEIM6-Pass zum Kopieren markiert."
		"reset":
			out=false
			field.editable=true
			field.text=""
			note="Füge den ROSE6-Pass aus Falkenwacht ein."
			field.grab_focus()
		"read":
			if out:return
			var fresh=decode(field.text.strip_edges())
			if fresh.is_empty():
				note="Bitte prüfe den ROSE6-Pass. Dein Stand bleibt unverändert."
				return
			r.merge(fresh,true)
			apply_blade()
			g.inv.dress()
			field.text=""
			if g.room=="wacht":
				g.transition("wacht",g.a,quest(),g.yaw)
				g.show_screen("passport")
			note="Falkenwacht verbunden · Die Schmiedin wartet in der Halle."
		"trip":
			if g.room=="wacht":g.walk_to(quest())
			elif g.room=="" and g.battle._nearest(g.a,11.)==null:
				g.enter("wacht")
				g.track=quest() if r.trail<3 else "fwCaptain"
			else:note="Reise aus dem Freien, wenn keine Feinde in der Nähe sind."
		"return":
			if g.room=="wacht" and r.trail==3:
				g.leave()
				if not "first_gate6" in g.s.events:
					g.s.events.append("first_gate6")
					g.story.talk("intro")
	g.save_game()
func draw():
	var p=h.pane("Falkenwacht","Das Tor der schwarzen Rosen   ·   Reise zwischen den Welten")
	var x=p.x
	var y=p.y
	var r=state
	var art=THRONE if r.theo>0 else RUIN if r.wall<800 else INTACT if r.imported else THEO if r.trail==3 else RIFT
	h.draw_texture_rect(art,Rect2(x,y,455,255),false)
	h.draw_rect(Rect2(x,y,455,255),h.edge,false,2)
	h.text(x,y+270,r.name+"   ·   Stufe "+str(r.lv),24,h.white,h.serif,false,445)
	h.text(x,y+313,"Mauer   "+str(r.wall)+" LP    ·    "+str(r.places)+" Gebiete",18,h.gold,h.bold,false,448)
	h.text(x,y+346,"Schwarze Rosen   "+str(r.roses)+" / 8",18,h.sub)
	h.text(x,y+382,r.weapon,20,h.cyan,h.bold,false,450)
	h.btn(x,y+426,455,59,"Zur Spur gehen" if g.room=="wacht" and r.trail<3 else "Zum Ausgang gehen" if g.room=="wacht" else "Falkenwacht besuchen","fw:trip",1)
	x+=490
	h.text(x,y,"Ein Siegel für zwei Welten",25,h.gold,h.serif)
	h.para(x,y+49,"Erzeuge in Falkenwacht einen ROSE6-Pass. Füge ihn hier ein, um die Festung zu besuchen und bei der Schmiedin eine Kopie der Waffe zu erhalten.",555,19,h.sub,27)
	field.visible=true
	field.position=Vector2(x,y+163)
	field.size=Vector2(570,60)
	field.placeholder_text="ROSE6-… hier einfügen"
	field.editable=not out
	h.btn(x,y+239,270,54,"Pass einlesen" if not out else "Neuen Pass eingeben","fw:read" if not out else "fw:reset",3,19)
	h.btn(x+282,y+239,288,54,"HEIM6-Pass kopieren","fw:write",0,19)
	h.para(x,y+314,note if note else "Dein Rückreisepass enthält deinen Namen, die Stufe, die getragene Waffe und eine Entscheidung. Das Original bleibt in Heimweg.",556,18,h.cyan,26)
	h.btn(x,y+426,570,59,"Zurück","back",3)

