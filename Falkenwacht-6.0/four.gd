extends "res://promo.gd"
# Keep the v3 save envelope and folder. All v4 additions are optional for old saves.
const BOSSES=[5,12,14,21]
const RELICS=["Asgards Beschwörerring","Yunas Zwillingsdolche","Lioras Rosenbogen"]
const EFFECTS=["Asgard ruft zwei zusätzliche Wächterrüstungen.","Bei Yunas Dolchtanz trifft jede Klinge doppelt.","Rosenwind schießt einen Pfeil mehr je Ziel und heilt 70 %."]
const DIFF=["Leicht","Normal","Albtraum"]
const PLUS=["empire","realm","prestige","prestige_ready","unlocked","attuned","medals4","finds","walks","last_find","fort","promo_ids","gift_theo_2021"]
var trial=""
var original={}
var test_wave=1
var test_foe=-1
var test_wall=false
var arena_idx=0
var rank4=1
var fort_idx=0
var draft=[]
var dig=""
var game4_start=0.0
func pairs(a):
	var out=[]
	for p in a:out.append([roundi(p.x),roundi(p.y)])
	return out
func ensure4(p):
	if p.has("prestige"):return
	p.prestige=0
	p.prestige_ready=p.complete or p.best>=100
	p.unlocked=[false,false,false]
	p.attuned=[false,false,false]
	p.medals4=[0,0,0,0]
	p.finds=0
	p.walks=0
	p.last_find=""
	p.fort=pairs(Sim.FORT_DEFAULT)
	p.promo_ids=[]
func validate(x):
	var p=super.validate(x)
	if p.is_empty():return p
	ensure4(p)
	for key in ["prestige","walks","finds"]:
		if checked(x.get(key),0):p[key]=clampi(int(x[key]),0,10 if key=="prestige" else 999999)
	if x.get("prestige_ready") is bool:p.prestige_ready=x.prestige_ready and p.best>=100
	if x.get("last_find") is String:p.last_find=x.last_find.left(80)
	for key in ["unlocked","attuned","medals4"]:
		if checked(x.get(key),p[key]):p[key]=x[key].duplicate()
	for i in 3:p.attuned[i]=p.attuned[i] and p.unlocked[i]
	for i in 4:p.medals4[i]=clampi(int(p.medals4[i]),0,3)
	p.fort=pairs(Sim.sanitize_fort(x.get("fort",[])))
	if x.get("promo_ids") is Array:
		for item in x.promo_ids:
			if p.promo_ids.size()>=2048:break
			if item is String and item.length()==32 and item.is_valid_hex_number(false) and item not in p.promo_ids:p.promo_ids.append(item)
	return p
func config():
	ensure4(d)
	if trial=="sandbox":
		d.gold=999999
		d.gems=999999
		d.blueprints=999
	var c=super.config()
	c.relics=d.attuned.duplicate()
	c.arena=BOSSES[arena_idx] if trial=="arena" else -1
	c.difficulty=rank4
	c.sandbox=trial=="sandbox"
	c.foe=test_foe
	c.fragile=c.sandbox and test_wall
	return c
func save_now():
	ensure4(d)
	if trial:
		if b.phase=="prep":
			d.gold=b.gold
			d.men=b.roster()
			d.wall=b.wall
			d.form=b.formation
		return
	super.save_now()
func can_gift():
	return trial=="" and super.can_gift()
func begin_trial(which):
	if trial or visiting or coop.role!="" or b.phase!="prep":return
	if which=="arena" and d.best<5*(arena_idx+1):return
	save_now()
	original=d.duplicate(true)
	trial=which
	d.complete=false
	d.endless=true
	d.map=-1
	if which=="sandbox":
		d.wave=test_wave
		d.best=maxi(100,d.best)
		d.unlocked.fill(true)
		d.attuned.fill(true)
		for j in 7:d.level[j]=maxi(d.level[j],mini(99,test_wave+4))
		for j in 6:d.tech[j]=maxi(1,d.tech[j])
		d.wall=1500+350*d.tech[0]
	else:
		d.wave=5*(arena_idx+1)
		d.wall=1500+350*d.tech[0]
	fresh()
	toast("Freies Training · Dein Spielstand bleibt unverändert." if trial=="sandbox" else "Arena · Nur Siege und Relikte bleiben erhalten.")
func leave_trial():
	if !trial:return
	var was=trial
	trial=""
	d=original
	original={}
	fresh()
	show_page("four_"+was)
func reward():
	dig=""
	if trial:
		if trial=="arena":
			var first=original.medals4[arena_idx]==0
			original.medals4[arena_idx]=maxi(original.medals4[arena_idx],rank4+1)
			if first and arena_idx<3 and !original.unlocked[arena_idx]:
				original.unlocked[arena_idx]=true
				original.attuned[arena_idx]=true
				dig=RELICS[arena_idx]+" geborgen"
			elif first and arena_idx==3:
				original.gems+=25
				dig="Erster Sieg · 25 Kristalle"
			if write_disk(slpath(slot),original):slot_data[slot-1]=original.duplicate(true)
			else:status_save="Arena-Ergebnis konnte nicht gespeichert werden."
		return
	var current=d.wave
	d.walks+=1
	if d.walks>=4 or (d.finds==0 and d.walks>=1) or randomizer.randf()<(0.43 if d.has("realm") and d.realm.talents[1] else 0.22):
		d.walks=0
		d.finds+=1
		var ix=d.unlocked.find(false)
		if d.finds%3==0 and ix>=0:
			d.unlocked[ix]=true
			d.attuned[ix]=true
			dig=RELICS[ix]+" · Legendär"
		else:
			var old_gold=d.gold
			dig=forge(3 if d.finds%4==0 else 2)
			b.gold+=d.gold-old_gold
		d.last_find=dig
		sound.play("puppy")
	if current in [100,500,1000] and !d.endless:d.prestige_ready=true
	super.reward()
	game4_start=tm
func restart_rose():
	if !d.prestige_ready or d.prestige>=10 or trial or visiting or coop.role:return
	var before=d
	d=blank_profile()
	for k in PLUS+["level","hero","earned","research","gems","best","kills","gazes","gear","skill","bag","quest","blueprints"]:
		if before.has(k):d[k]=before[k]
	d.prestige+=1
	d.prestige_ready=false
	fresh()
	save_now()
	toast("Die Rose blüht erneut · Prestige "+num(d.prestige))
func show_page(p):
	if trial and p in ["coop","profile","map"]:
		toast("Beende zuerst das Training.")
		return
	super.show_page(p)
func close_page():
	if page=="four_prestige" and d.complete:page="won"
	elif page=="four_fort" and trial:page=""
	elif page.begins_with("four_") and page!="four_hall":page="four_hall"
	else:super.close_page()
func action(id):
	if trial and id.get_slice(":",0) in ["slot","reset","transfer","host","join","promo"]:return
	if !id.begins_with("v4:"):
		super.action(id)
		return
	if visiting:return
	sound.play("click")
	var cmd=id.get_slice(":",1)
	var j=int(id.get_slice(":",2))
	match cmd:
		"hall":
			if !trial and b.phase=="prep":
				test_wave=clampi(d.wave,1,1000)
				show_page("four_hall")
		"sandbox","arena","prestige","relics","hunt","fort":
			if cmd in ["sandbox","arena","prestige"] and coop.role:
				toast("Beende zuerst die Koop-Verbindung.")
				return
			if cmd=="fort":draft=Sim.sanitize_fort(d.fort)
			show_page("four_"+cmd)
		"wave":test_wave=clampi(test_wave+j,1,1000)
		"foe":test_foe=j
		"weak":test_wall=!test_wall
		"boss":arena_idx=j
		"rank":rank4=j
		"test":begin_trial("sandbox")
		"duel":begin_trial("arena")
		"return":leave_trial()
		"breach":
			if trial=="sandbox" and b.phase=="fight" and !b.theo_saved:
				b._fortress(b.wall_max*4,false,"wall",Vector2(225,562))
				handle_fx(b.events)
				b.events.clear()
				paused=false
				speed=1
		"attune":
			if d.unlocked[j]:
				d.attuned[j]=!d.attuned[j]
				reset_field()
				save_now()
			else:toast("Theo sucht noch · Oder besiege "+FOES[BOSSES[j]]+" in der Arena.")
		"renew":restart_rose()
		"object":fort_idx=j
		"place":
			draft[fort_idx]=cursor.round().clamp(Sim.FORT_MIN[fort_idx],Sim.FORT_MAX[fort_idx])
		"defaults":draft=Sim.FORT_DEFAULT.duplicate()
		"save":
			d.fort=pairs(draft)
			reset_field()
			save_now()
			close_page()
			toast("Aufstellung für diese Übung übernommen" if trial else "Bauplan gespeichert")
func sandbox_badge():
	return "Sandkasten" if trial=="sandbox" else "Bossarena"
func hud():
	super.hud()
	if visiting:return
	if b.phase=="prep" and !trial:
		var label="Ordenshalle" if !d.prestige else "Ordenshalle · "+num(d.prestige)
		button(Rect2(518 if coop.role else 292,128,254,58),"v4:hall",label,2,"rose",24)
	if trial in ["arena","sandbox"]:
		button(Rect2(26,128,255,58),"v4:return","Training beenden",1,"",23)
		if b.phase=="prep":
			button(Rect2(1350,99,229,59),"v4:fort","Bauplan",2,"tower",23)
			txt(sandbox_badge(),422,167,30,GOLD,true,240,true)
		if trial=="sandbox" and b.phase=="fight" and !b.theo_saved:
			button(Rect2(26,202,255,58),"v4:breach","Mauerfall testen",2,"theo",22)
func overlay():
	if !page.begins_with("four_"):
		super.overlay()
		return
	clickareas.clear()
	match page:
		"four_hall":hall()
		"four_fort":fort_editor()
		"four_sandbox":sandbox_page()
		"four_arena":arena_page()
		"four_hunt":hunt_page()
		"four_relics":relic_page()
		"four_prestige":prestige_page()
func outcome():
	if !trial:
		super.outcome()
		if page=="won":
			button(Rect2(753,744,676,61),"v4:prestige","Prestige · Die ewige Rose",2,"rose",24)
		if dig and page in ["victory","won"]:
			frame(Rect2(153,177,506,105),Color("#151220f5"),GOLD)
			circle_art("theo",Vector2(209,228),44)
			txt("Theo hat etwas ausgegraben!",451,220,25,LINEN,true,378,true)
			txt(dig,451,255,21,GOLD,true,381)
			for i in 8:
				var age=fmod(maxf(0,tm-game4_start)+i*0.153,1.3)
				diamond(Vector2(214+sin(i*2.7)*age*88,261-age*92),6*(1.3-age))
		return
	screen(sandbox_badge(),false,false)
	var won=page=="victory"
	cover(TERRAIN[zone()],Rect2(131,156,572,630))
	fade(Rect2(131,415,572,371),INK,true)
	stamp("dog4" if b.theo_saved else "m"+num(11 if arena_idx==2 else BOSSES[arena_idx]) if trial=="arena" else HERO_ART[d.hero],Vector2(411,753),413)
	draw_rect(Rect2(131,156,572,630),GOLD,false,2)
	txt("Sieg!" if won else "Die Festung ist gefallen",1082,258,45,GOLD,true,667,true)
	txt("Welle %d   ·   %d Gegner besiegt"%[b.wave,b.kills],1082,334,28,LINEN,true)
	txt("Theo hat eingegriffen!" if b.theo_saved else "Die Wache kehrt zurück.",1082,398,27,GREEN,true)
	txt(dig if dig else "Deine Kampagne bleibt erhalten.",1082,475,26,PURPLE,true,680)
	button(Rect2(756,569,652,84),"retry","Nochmal versuchen",1,"swords",28)
	button(Rect2(756,675,652,84),"v4:return","Training beenden",2,"rose",28)
func hall():
	screen("Ordenshalle der schwarzen Rosen")
	txt("PRESTIGE   "+num(d.prestige)+" / 10",1238,92,21,GOLD,true,286)
	var tiles=[
		["sandbox","Sandkasten","Wellen und Gegner frei wählen","wood","swords"],
		["arena","Bossarena","%d von 4 Bossen freigeschaltet"%mini(4,int(d.best/5.0)),"ash","skull"],
		["fort","Festungseditor","Türme, Fallen und Verteidigungslinie","fortress","tower"],
		["hunt","Theos Schatzsuche","%d Schätze ausgegraben"%d.finds,"theo","gold"],
		["relics","Legendäre Relikte","%d von 3 Relikten gefunden"%d.unlocked.count(true),"zone2","gem"],
		["prestige","Die ewige Rose","Neuer Feldzug ab Welle 100","snow","rose"]]
	for i in 6:
		var t=tiles[i]
		var r=Rect2(131+451*(i%3),157+330*floori(i/3.0),435,311)
		var focused=hit(r,"v4:"+t[0])
		cover(t[3],r,Color.WHITE if focused else Color("#dddbea"))
		if i==1:stamp("m21",r.position+Vector2(242,246),229)
		if i==4:
			for j in 3:circle_art(HEROES[j],r.position+Vector2(104+113*j,119-(j%2)*24),61)
		fade(Rect2(r.position+Vector2(0,40),Vector2(435,271)),Color("#0c0a16ff"),true)
		draw_rect(Rect2(r.position+Vector2(0,224),Vector2(435,87)),Color("#0e0b15bd"))
		draw_rect(r,LINEN if focused else LINE,false,3)
		circle_art(t[4],r.position+Vector2(47,257),34)
		txt(t[1],r.position.x+93,r.position.y+255,31,LINEN,false,330,true)
		txt(t[2],r.position.x+93,r.position.y+289,19,GOLD,false,325)
func sandbox_page():
	screen("Sandkasten")
	txt("Freies Training   ·   Gold und Kristalle unbegrenzt",1036,94,23,GOLD,true,687)
	frame(Rect2(130,152,405,659))
	txt("Welle "+num(test_wave),333,222,41,LINEN,true,380,true)
	for j in 6:
		var diff=[-1,1,-10,10,-100,100][j]
		button(Rect2(154+185*(j%2),255+77*floori(j/2.0),169,65),"v4:wave:"+num(diff),("+" if diff>0 else "")+num(diff),0,"",27)
	button(Rect2(154,509,354,74),"v4:weak","Mauer mit 1 LP" if test_wall else "Volle Mauer",4 if test_wall else 0,"tower",23)
	self.wrap("Alle Helden und Relikte sind hier frei. Dein Speicherstand bleibt erhalten.",Rect2(157,601,349,107),22,MUTE,true)
	button(Rect2(154,707,354,77),"v4:test","Zum Schlachtfeld",1,"swords",25)
	txt("Gegner wählen",574,200,30,LINEN,false,396,true)
	button(Rect2(1004,147,458,65),"v4:foe:-1","Reguläre Welle",2 if test_foe<0 else 0,"flag",23)
	for i in 22:
		var x=566+228*(i%4)
		var y=235+95*floori(i/4.0)
		var rect=Rect2(x,y,217,84)
		var focused=hit(rect,"v4:foe:"+num(i))
		panel(rect,test_foe==i,focused)
		fit("m"+num(11 if i==14 else i),Rect2(x+6,y+5,61,72),Color("#ff917c") if i==14 else Color.WHITE)
		txt(FOES[i],x+72,y+49,20,GOLD if test_foe==i else LINEN,false,138)
	txt("Auswahl",1279,738,18,MUTE,true)
	txt(FOES[test_foe] if test_foe>=0 else "Reguläre Welle",1279,773,24,GOLD,true,340,true)
func arena_page():
	screen("Bossarena")
	txt("Siege zählen für deinen Orden. Dein Heer kehrt unversehrt zurück.",1012,94,22,GOLD,true,719)
	for i in 4:
		var id=BOSSES[i]
		var ready=d.best>=(i+1)*5
		var r=Rect2(131+339*i,159,321,403)
		var focused=hit(r,"v4:boss:"+num(i))
		cover(["ash","zone3","zone0","zone1"][i],r,Color("#a3a2aa") if ready else Color("#665569"))
		fade(r,INK,true)
		stamp("m"+num(11 if id==14 else id),r.position+Vector2(160,280),251,Color("#ff8265") if id==14 else Color.WHITE)
		draw_rect(r,GOLD if i==arena_idx else LINEN if focused else LINE,false,5 if i==arena_idx else 2)
		txt(FOES[id],r.position.x+160,488,29,LINEN,true,290,true)
		var state="Sieg · "+DIFF[d.medals4[i]-1] if d.medals4[i] else "Bereit" if ready else "Ab Sieg in Welle "+num((i+1)*5)
		txt(state,r.position.x+160,532,22,GREEN if ready else MUTE,true,288)
	for i in 3:button(Rect2(134+i*298,598,283,74),"v4:rank:"+num(i),DIFF[i],2 if rank4==i else 0)
	txt(["2 Begleiter · 70 % Leben","4 Begleiter · 115 % Leben","7 Begleiter · 185 % Leben"][rank4],571,723,24,GOLD,true,858)
	txt("Erster Sieg   ·   "+(RELICS[arena_idx] if arena_idx<3 else "25 Kristalle"),571,780,25,PURPLE,true,858,true)
	var ready=d.best>=(arena_idx+1)*5
	button(Rect2(1050,615,411,108),"v4:duel","In die Arena" if ready else "Noch gesperrt",1 if ready else 3,"skull",30)
func relic_page():
	screen("Legendäre Relikte")
	txt("Aktivierte Relikte verstärken die jeweilige Heldenkraft.",1064,94,22,GOLD,true,631)
	for i in 3:
		var x=139+446*i
		var owned=d.unlocked[i]
		frame(Rect2(x,160,426,644),Color("#1c1725"),GOLD if d.attuned[i] else LINE)
		glow(Vector2(x+213,302),229,[PURPLE,RUBY,ICE][i].darkened(.5))
		circle_art(HEROES[i],Vector2(x+213,311),117)
		txt(RELICS[i],x+213,489,29,GOLD,true,399,true)
		self.wrap(EFFECTS[i],Rect2(x+28,517,367,110),24,LINEN,true)
		txt(NAMES[i] if owned else "Fund oder Arena · "+FOES[BOSSES[i]],x+213,661,21,MUTE,true,396)
		button(Rect2(x+31,695,364,79),"v4:attune:"+num(i),"Aktiv" if d.attuned[i] else "Anlegen" if owned else "Noch verborgen",4 if d.attuned[i] else 0 if owned else 3,"gem",26)
func hunt_page():
	screen("Theos Schatzsuche")
	cover("theo",Rect2(133,157,575,641))
	draw_rect(Rect2(133,157,575,641),GOLD,false,2)
	txt("Die beste Nase der Gilde",1082,238,38,GOLD,true,690,true)
	self.wrap("Nach jedem Sieg geht Theo auf Schatzsuche. Spätestens nach vier Siegen gräbt er ein seltenes oder besseres Fundstück aus. Jeder dritte Fund bringt ein fehlendes Relikt, solange noch eins versteckt ist.",Rect2(755,282,659,211),25,LINEN,true)
	for j in 4:
		var x=880+j*135
		diamond(Vector2(x,518),18,GOLD if d.walks>j else LINE)
	txt("Funde  "+num(d.finds)+"    ·    Siege seit dem letzten Fund  "+num(d.walks),1080,585,24,MUTE,true,668)
	txt(d.last_find if d.last_find else "Theo nimmt die erste Fährte auf …",1080,647,29,PURPLE,true,681,true)
	button(Rect2(765,703,310,73),"page:gear","Schmiede",0,"anvil",24)
	button(Rect2(1096,703,310,73),"v4:relics","Relikte",2,"gem",24)
func prestige_page():
	screen("Die ewige Rose")
	cover("zone2",Rect2(134,158,547,633))
	fade(Rect2(134,158,547,633),INK,true)
	circle_art("rose",Vector2(407,414),142)
	txt("Prestige "+num(d.prestige)+" / 10",407,666,40,LINEN,true,508,true)
	txt("Ein neuer Feldzug",1070,236,44,GOLD,true,701,true)
	self.wrap("Nach dem Sieg in Welle 100 kannst du von vorne beginnen. Pro Rang gewinnen deine Truppen 10 % Leben, Schaden und Magie. Monster erhalten 25 % mehr Leben und 18 % mehr Schaden.",Rect2(749,272,651,188),25,LINEN,true)
	self.wrap("Du behältst Helden, Kristalle, Relikte, Forschung, Beute und Bauplan. Stadt, Heer, Gold und Festung werden auf den Anfangsstand gesetzt.",Rect2(751,472,648,160),24,MUTE,true)
	var ready=d.prestige_ready and d.prestige<10 and !trial
	button(Rect2(746,644,668,82),"v4:renew","Aufstieg bestätigen · Neustart" if ready else "Höchster Rang" if d.prestige>=10 else "Erst Kampagnenwelle 100 gewinnen",1 if ready else 3,"rose",26)
	txt("Schließen, um bei deiner jetzigen Wacht zu bleiben.",1080,776,21,MUTE,true,668)
func fort_editor():
	draw_set_transform_matrix(Transform2D.IDENTITY)
	pic(["wood","field","fortress"][mini(2,d.tech[0])],Rect2(0,0,1600,900))
	fade(Rect2(0,0,1600,330),Color("#090715fc"))
	fade(Rect2(0,497,1600,420),Color("#090715fe"),true)
	txt("Festungseditor",50,75,44,LINEN,false,460,true)
	button(Rect2(785,29,229,68),"v4:defaults","Standard",0)
	button(Rect2(1031,29,221,68),"close","Abbrechen",0)
	button(Rect2(1270,29,277,68),"v4:save","Übernehmen",1,"shield",25)
	var names=["Wachturm","Balliste","Katapult","Burggraben","Pfahlfalle","Frontlinie"]
	var art=["watch","ballista","catapult","moat","stakes","shield"]
	var point=draft[fort_idx]
	txt(names[fort_idx]+" auswählen und ins goldene Feld tippen.",51,142,24,GOLD,false,949)
	txt("Blasse Bauwerke werden nach dem Ausbau in der Stadt aktiv.",51,183,22,MUTE,false,988)
	var zone4=Rect2(Sim.FORT_MIN[fort_idx],Sim.FORT_MAX[fort_idx]-Sim.FORT_MIN[fort_idx])
	hit(Rect2(0,205,1600,514),"v4:place")
	draw_rect(zone4,Color("#ffdc862b"))
	draw_rect(zone4,GOLD,false,3)
	for j in [3,4,0,1,2,5]:
		var color=Color.WHITE if j==5 or d.tech[j+1]>0 else Color(1,1,1,0.54)
		var p=draft[j]
		if j==5:
			draw_dashed_line(p-Vector2(0,103),p+Vector2(0,103),GREEN,6,12)
			stamp("flag",p+Vector2(0,-29),81)
		elif j==4:
			for k in 4:stamp("stakes",p+Vector2(50-k*33,-79+k*53),46,color)
		else:stamp(art[j],p,[210,101,115,244][j],color)
		draw_circle(p,11,INK)
		draw_circle(p,8,GOLD if j==fort_idx else LINEN)
	draw_arc(point,27+sin(5*tm)*3,0,TAU,42,GOLD,4,true)
	for i in 6:
		button(Rect2(34+i*257,746,244,81),"v4:object:"+num(i),names[i],2 if fort_idx==i else 0,art[i],23)
	txt("Die grüne Linie bestimmt die vorderste Position deines Heeres.",800,875,23,LINEN,true)

func _ready():
	super._ready()
	if OS.has_feature("web"):
		await RenderingServer.frame_post_draw
		JavaScriptBridge.eval("window.falkenwachtBereit && window.falkenwachtBereit()",true)
