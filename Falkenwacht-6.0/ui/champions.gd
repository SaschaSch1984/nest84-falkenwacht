extends "res://game/field.gd"
## Orders, equipment, spoils and guild commissions.

const GEAR_KEYS = ["swords","shield","gem"]
const GEAR_KIND = ["Waffe","Rüstung","Talisman"]
const GEAR_STAT = ["Waffenschaden","Truppenleben","Magie & Heilung"]
const TALENTS = ["Heldenkraft","Kriegskunst","Standhaftigkeit"]
const TALENT_NOTES = ["Stärke der Spezialfähigkeit","Schaden der Truppen","Leben der Truppen"]
const TALENT_STEP = [15,6,8]
const REWARD_PICS = ["swords","theo","fortress","m5","legend0","anvil","shadow","rose","guardian"]

var _hero_preview = -1
var _storage_page = 0

func champions():
	if _hero_preview>=0 and d.best>=UNLOCK[_hero_preview]:
		_hero_preview=-1
	var h=_hero_preview if _hero_preview>=0 else d.hero
	for i in 7:
		var x=131+i*193
		var r=Rect2(x,198,181,201)
		var is_open=d.best>=UNLOCK[i]
		var current=i==d.hero
		var hover=hit(r,"ch/leader/%d"%i)
		var edge=GOLD if current else (LINEN if hover or h==i else LINE)
		frame(r,INK,edge,7,3 if current else 2,3)
		cover(HEROES[i],Rect2(x+5,203,171,161),Color.WHITE if is_open else Color(0.59,0.59,0.65))
		fade(Rect2(x+5,292,171,73),Color("#10101b"),true)
		if current:
			frame(Rect2(x+9,207,80,31),Color("#41230df5"),GOLD,5,1)
			txt("Aktiv",x+49,230,20,LINEN,true,68)
		txt(NAMES[i],x+90,354,25,LINEN if is_open else MUTE,true,170,true)
		var hint="Stufe %d"%d.level[i] if is_open else "Ab Welle %d"%(UNLOCK[i]+1)
		txt(hint,x+90,387,22,GOLD if is_open else MUTE,true,165)
		if i==h:
			diamond(Vector2(x+90,400),8)
			diamond(Vector2(x+90,400),4,INK)
	var left=Rect2(131,419,565,370)
	var right=Rect2(711,419,759,370)
	frame(left,Color("#151521f7"),LINE,10,2,3)
	cover(TERRAIN[zone()],Rect2(135,423,557,131),Color(0.54,0.5,0.51,0.64))
	fade(Rect2(135,425,557,130),Color("#151521"),true)
	glow(Vector2(225,487),100,Color("#ffbc5370"))
	fit(HERO_ART[h],Rect2(155,421,117,131))
	txt(NAMES[h],287,472,33,LINEN,false,388,true)
	txt(SKILL[h],287,517,26,GOLD,false,388,true)
	self.wrap(LORE[h],Rect2(153,553,521,130),23,LINEN)
	if h==d.hero:
		var count=0
		for item in d.gear[h]:
			if not item.is_empty():count+=1
		button(Rect2(151,706,524,64),"ch/gear","Ausrüstung · %d / 3"%count,2,"anvil",25)
	else:
		button(Rect2(151,706,524,64),"ch/active","Zurück zu "+NAMES[d.hero],2,"",24)
	frame(right,Color("#121521f5"),LINE,10,2,3)
	txt("Talente",736,461,30,GOLD,false,310,true)
	var points_left=points(h)
	var note="%d freie Punkte"%points_left if points_left!=1 else "1 freier Punkt"
	if h!=d.hero:note="Nach Welle %d verfügbar"%UNLOCK[h]
	txt(note,1265,460,23,GREEN if points_left>0 and h==d.hero else MUTE,true,358)
	for j in 3:
		var y=477+j*88
		var rank=d.skill[h][j]
		var allowed=h==d.hero and points_left>0 and rank<5
		frame(Rect2(728,y,725,81),Color("#22232d"),Color("#504235"),7,1)
		txt(TALENTS[j],746,y+32,24,LINEN,false,364,true)
		txt("+%d %% %s"%[rank*TALENT_STEP[j],TALENT_NOTES[j]],746,y+64,21,MUTE,false,361)
		for k in 5:
			var p=Vector2(1130+26*k,y+40)
			diamond(p,11,GOLD if k<rank else LINE)
			diamond(p,6,Color("#ffe3a2") if k<rank else INK)
		var s="+%d %%"%TALENT_STEP[j] if rank<5 else "Max."
		button(Rect2(1268,y+10,170,61),"ch/talent/%d"%j,s,2 if allowed else 3,"",25)
	txt("Alle drei Stufen erhältst du einen Talentpunkt.",1090,771,21,MUTE,true,706)

func _equipped(i:int,y:int):
	var it=d.gear[d.hero][i]
	var empty=it.is_empty()
	var color=LINE if empty else QC[it[1]]
	frame(Rect2(131,y,634,161),Color("#161826f6"),color.darkened(0.21),8,2,3)
	var icon=Rect2(149,y+14,63,64)
	glow(icon.get_center(),63,Color(color,0.29))
	fit(GEAR_KEYS[i],icon,DIM if empty else Color.WHITE)
	if empty:
		txt(GEAR_KIND[i],235,y+55,28,LINEN,false,465,true)
		txt("Im Lager eine passende Beute anlegen.",235,y+96,22,MUTE,false,498)
		txt(GEAR_STAT[i],235,y+134,22,GOLD,false,487)
		return
	txt(ITEMS[it[1]][i],227,y+36,25,color,false,260,true)
	txt("+%d %% %s"%[item_power(it)+set_bonus(),GEAR_STAT[i]],497,y+36,21,LINEN,false,252)
	txt("%s · %s · %s"%[GEAR_KIND[i],SETS[it[2]],QUALITY[it[1]]],227,y+71,22,MUTE,false,519)
	var stone_cost=it[4]<5
	var spell_cost=it[5]<5
	var socket_label="Sockel %d · 2"%it[4] if stone_cost else "Sockel 5 · Max."
	var enchant_label="Zauber %d · %d"%[it[5],85+it[5]*25] if spell_cost else "Zauber 5 · Max."
	button(Rect2(145,y+88,194,61),"ch/socket/%d"%i,socket_label,0 if stone_cost else 3,"gem",22)
	button(Rect2(345,y+88,231,61),"ch/enchant/%d"%i,enchant_label,0 if spell_cost else 3,"coin",22)
	button(Rect2(582,y+88,168,61),"ch/remove/%d"%i,"Ablegen",0,"",22)

func equipment():
	var n=d.bag.size()
	var last=maxi(0,ceili(n/4.0)-1)
	_storage_page=clampi(_storage_page,0,last)
	frame(Rect2(131,197,634,76),Color("#161823fa"),LINE,8,2)
	circle_art(HEROES[d.hero],Vector2(175,235),27)
	txt(NAMES[d.hero],219,230,25,LINEN,false,338,true)
	txt("Setbonus  +%d %%"%set_bonus(),219,258,21,GOLD,false,338)
	button(Rect2(563,206,190,58),"ch/heroes","Helden",0,"",23)
	for i in 3:
		_equipped(i,284+172*i)
	frame(Rect2(781,197,689,592),Color("#10131ff4"),LINE,8,2,4)
	txt("Lager",801,242,29,GOLD,false,164,true)
	txt("%d / 18"%n,957,242,23,MUTE,true,110)
	var prev=0 if _storage_page>0 else 3
	var next_page=0 if _storage_page<last else 3
	button(Rect2(1178,209,71,55),"ch/prev","‹",prev,"",32)
	txt("%d / %d"%[_storage_page+1,last+1],1314,246,23,LINEN,true,111)
	button(Rect2(1382,209,71,55),"ch/next","›",next_page,"",32)
	var x=799
	var spans=[128,62,86,86,110,114]
	for q in 6:
		txt(QUALITY[q],x+spans[q]*0.5,299,21,QC[q],true,spans[q]-5)
		x+=spans[q]+12
	if n==0:
		glow(Vector2(1127,464),198,Color("#e79b3640"))
		fit("anvil",Rect2(1023,354,207,180))
		txt("Die Esse brennt",1126,569,29,LINEN,true,615,true)
		self.wrap("Schmiede deinen ersten Gegenstand oder besiege einen Boss. Baupläne garantieren mindestens legendäre Beute.",Rect2(842,586,566,103),22,MUTE,true)
	for j in 4:
		var k=_storage_page*4+j
		if k>=n:break
		var item=d.bag[k]
		var y=316+98*j
		var color=QC[item[1]]
		var category=item[0]
		var diff=item_power(item)-item_power(d.gear[d.hero][category])
		frame(Rect2(797,y,657,91),Color("#1a1e2b"),color.darkened(0.48),7,1)
		var icon=Rect2(809,y+17,54,55)
		glow(icon.get_center(),51,Color(color,0.3))
		fit(GEAR_KEYS[category],icon)
		txt(ITEMS[item[1]][category],875,y+36,23,color,false,203,true)
		txt("+%d %%"%item_power(item),1087,y+36,22,GREEN if diff>0 else LINEN,false,83)
		txt("%s · %s · %s"%[GEAR_KIND[category],SETS[item[2]],QUALITY[item[1]]],875,y+70,21,MUTE,false,289)
		button(Rect2(1174,y+14,133,64),"ch/equip/%d"%k,"Anlegen",2 if diff>0 else 0,"",22)
		button(Rect2(1314,y+14,130,64),"ch/sell/%d"%k,"Verkauf %d"%sell_value(item),0,"",21)
	button(Rect2(798,717,311,60),"ch/craft","Schmieden · 90",2,"coin",23)
	button(Rect2(1119,717,335,60),"ch/plan","Bauplan (%d) · 140"%d.blueprints,1 if d.blueprints else 3,"coin",23)

func records():
	var bounty=65+20*d.build[6]
	var gems=1+int(d.build[6]/2.0)
	frame(Rect2(131,197,573,374),Color("#161826f6"),LINE,9,2,4)
	txt("Gildenaufträge",151,238,28,GOLD,false,276,true)
	fit("coin",Rect2(462,209,35,35))
	txt("+%d"%bounty,507,237,23,LINEN,false,76)
	fit("gem",Rect2(593,209,35,35))
	txt("+%d"%gems,636,237,23,PURPLE,false,56)
	for j in 3:
		var y=257+102*j
		var ready=d.quest[j]>=GOALS[j]
		var achievement=float(d.quest[j])/GOALS[j]
		frame(Rect2(146,y,543,96),Color("#20212c"),Color("#504235"),7,1)
		if j==1:
			circle_art("theo",Vector2(190,y+48),30)
		else:
			fit("swords" if j==0 else "shield",Rect2(155,y+15,69,67))
		txt(QUESTS[j],234,y+37,23,LINEN,false,297)
		bar(Rect2(234,y+56,207,16),achievement,GREEN if ready else GOLD)
		txt("%d / %d"%[mini(d.quest[j],GOALS[j]),GOALS[j]],489,y+71,20,GREEN if ready else MUTE,true,85)
		button(Rect2(537,y+18,138,60),"ch/quest/%d"%j,"Einlösen",2 if ready else 3,"",22)
	frame(Rect2(131,585,573,204),Color("#161826f6"),LINE,9,2,4)
	txt("Schatzkammer",151,625,27,GOLD,false,279,true)
	var interest=mini(50,int(b.gold*0.05))*d.build[8]
	txt("Zinsen · +%d Gold"%interest,557,625,22,LINEN,true,250)
	var rate="Ausbauen für 5 % Zinsen auf deine Goldreserve."
	if d.build[8]>0:rate="%d %% auf deine Reserve, bis zu %d Gold pro Sieg."%[d.build[8]*5,d.build[8]*50]
	txt(rate,151,664,21,MUTE,false,536)
	button(Rect2(146,700,269,68),"ch/trade","2 für 145 Gold",0,"gem",22)
	button(Rect2(422,700,266,68),"ch/buygem","180 für 1 Kristall",0,"coin",22)
	frame(Rect2(720,197,750,592),Color("#11141ff5"),LINE,9,2,4)
	txt("Erfolge",741,239,29,GOLD,false,154,true)
	txt("%d / 9"%d.earned.size(),896,238,22,MUTE,true,92)
	txt("Welle %d  ·  %d Gegner  ·  Theo ×%d"%[d.best,d.kills,d.gazes],1214,238,21,LINEN,true,474)
	for j in 9:
		var done=j in d.earned
		var x=736+242*(j%3)
		var y=262+173*int(j/3.0)
		var r=Rect2(x,y,234,166)
		var edge=GOLD if done else Color("#4c4650")
		frame(r,Color("#37281e") if done else Color("#191b26"),edge,8,1)
		if done:
			glow(Vector2(x+117,y+48),78,Color("#efb3585b"))
			diamond(Vector2(x+20,y+20),7)
			diamond(Vector2(x+214,y+20),7)
		var shade=Color.WHITE if done else Color(0.65,0.64,0.69,0.85)
		if j in [1,2,4,7]:
			circle_art(REWARD_PICS[j],Vector2(x+117,y+43),29,edge,shade)
		else:
			fit(REWARD_PICS[j],Rect2(x+72,y+5,90,74),shade)
		txt(MEDALS[j],x+117,y+104,23,GOLD if done else LINEN,true,216,true)
		self.wrap(BADGES[j],Rect2(x+8,y+109,218,49),20,LINEN if done else MUTE,true)

func champion_click(id:String)->bool:
	if not id.begins_with("ch/"):return false
	var fields=id.split("/")
	var what=fields[1]
	var i=int(fields[2]) if fields.size()>2 else 0
	if b.phase!="prep" and what not in ["prev","next","heroes","gear","records","active"]:
		toast("Änderungen sind zwischen den Wellen möglich.")
		return true
	match what:
		"heroes","gear","records":
			page=what
			_hero_preview=-1
		"active":
			_hero_preview=-1
		"leader":
			if d.best<UNLOCK[i]:
				_hero_preview=i
			else:
				_hero_preview=-1
				if i!=d.hero:
					purchase("leader",i)
					toast(NAMES[i]+" führt jetzt dein Heer.")
		"prev":
			_storage_page=maxi(0,_storage_page-1)
		"next":
			_storage_page=mini(_storage_page+1,maxi(0,ceili(d.bag.size()/4.0)-1))
		"talent":
			if _hero_preview>=0:
				toast("Dieser Held ist noch gesperrt.")
			else:
				var previous=d.skill[d.hero][i]
				var msg=purchase("talent",i)
				toast(TALENTS[i]+" · Stufe "+num(previous+1) if d.skill[d.hero][i]!=previous else msg)
		_:
			var before=d.gold
			var count=d.bag.size()
			var msg=purchase(what,i)
			if count<d.bag.size() and what in ["craft","plan","remove"]:
				_storage_page=0
			if msg=="Gespeichert":
				match what:
					"sell":msg="Verkauft · +%d Gold"%(d.gold-before)
					"trade":msg="Tausch · +145 Gold"
					"buygem":msg="Tausch · +1 Kristall"
					"quest":msg="Auftrag erfüllt · +%d Gold"%(d.gold-before)
					"socket":msg="Edelstein eingesetzt · +4 %"
					"enchant":msg="Verzauberung · +5 %"
					"remove":msg="Im Lager abgelegt"
			toast(msg)
	return true

