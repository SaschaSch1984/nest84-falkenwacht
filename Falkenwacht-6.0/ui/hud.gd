extends "res://ui/champions.gd"
const FORM=["Frei","Schildwall","Speerwall","Rückzug"]
const ABILITY=["Dackelblick","Heldenkraft","Feuerregen","Eisnova","Salve","Flanke","Schlachtruf"]
const POWER_ART=["theo","legend0","fire","frost","p3","p2","horn"]
var host_wait=false
func bank(x,y,n,gem=false):
	var w=134 if gem else 165
	var z=Rect2(x,y,w,61)
	var h=hit(z,"page:science" if gem else "page:gear")
	panel(z,false,h)
	fit("gem" if gem else "coin",Rect2(x+6,y+5,51,51))
	txt("∞" if b.sandbox else num(n),x+w*0.5+21,y+41,30,PURPLE if gem else GOLD,true,w-70,true)
func crest():
	fade(Rect2(0,0,1600,176),Color("#080912cc"))
	frame(Rect2(37,20,376,85),Color("#100e16ee"),LINE,10,2,6)
	ornament(Vector2(244,104),157)
	var shape=PackedVector2Array([Vector2(0,0),Vector2(.33,.05),Vector2(.51,0),Vector2(.77,.05),Vector2(1,0),Vector2(.94,.49),Vector2(.79,.73),Vector2(.50,1),Vector2(.21,.73),Vector2(.06,.49)])
	var border=PackedVector2Array()
	for f0 in shape:border.append(Vector2(19,10)+f0*Vector2(106,109))
	draw_polygon(border,PackedColorArray([Color.WHITE]),shape,img("rose"))
	txt("Falkenwacht",133,53,31,LINEN,false,223,true)
	txt("6.0",378,49,19,GOLD,true)
	var inner=b.wall<=0
	bar(Rect2(132,64,259,27),float(b.keep)/b.keep_max if inner else float(b.wall)/b.wall_max,Color("#993c3a") if inner else Color("#4e994e"))
	txt(("Bergfried  %d / %d"%[b.keep,b.keep_max]) if inner else ("Mauer  %d / %d"%[b.wall,b.wall_max]),260,84,20,Color.WHITE,true,250)
	if b.keep<b.keep_max and !inner:
		bar(Rect2(130,92,259,9),float(b.keep)/b.keep_max,RUBY)
	var plaque=PackedVector2Array([Vector2(589,-3),Vector2(1011,-3),Vector2(971,87),Vector2(800,116),Vector2(629,87),Vector2(589,-3)])
	draw_colored_polygon(plaque,Color("#100e16f5"))
	draw_polyline(plaque,GOLD,3,true)
	fade(Rect2(642,0,316,78),Color("#9a4025ab") if b.blood else Color("#65442b55"))
	txt("WELLE "+num(b.wave)+("" if d.endless else " / 1.000"),800,44,32,LINEN,true,315,true)
	var stage="VORBEREITUNG" if b.phase=="prep" else "%d GEGNER"%b.remaining
	if b.blood:stage="BLUTMOND"+("   ·   "+num(b.remaining) if b.phase=="fight" else "")
	elif b.phase=="prep" and b.wave%5==0:stage="BOSSWELLE"
	if paused or host_wait:stage="TAKTIKPAUSE"
	txt(stage,800,77,20,Color("#ff8475") if b.blood else GOLD,true,307)
	if b.phase=="fight":bar(Rect2(683,85,234,11),1-float(b.remaining)/maxi(1,b.total),GOLD)
	else:ornament(Vector2(800,93),76)
	diamond(Vector2(800,115),9)
	bank(1045,22,b.gold)
	bank(1220,22,d.gems,true)
	button(Rect2(1365,22,66,61),"speed",num(speed)+"×",0,"",25)
	button(Rect2(1441,22,66,61),"page:help","",0)
	fit("book",Rect2(1450,31,49,43))
	button(Rect2(1517,22,62,61),"pause","")
	for x in [1536,1552]:draw_rect(Rect2(x,40,8,25),LINEN)
	button(Rect2(26,128,255,58),"page:map",("Endlos · " if d.endless else "")+ZONES[zone()],0,"legend4",23)
	if coop and coop.role!="":
		button(Rect2(292,128,212,58),"page:coop","Koop · "+("Gast" if visiting else "Gastgeber"),2)
	if b.phase=="fight":
		button(Rect2(1297,99,282,59),"tactical","Fortsetzen" if paused else "Taktikpause",2 if paused else 0,"swords",24)
	else:
		button(Rect2(1350,99,229,59),"page:profile","Spielstand "+num(slot),0,"legend3",21)
	for i in 2:button(Rect2(1517,234+i*67,62,59),"zoom:"+num(i),"+" if i==0 else "−",0,"",32)
	if zoom>1.0:button(Rect2(1517,368,62,59),"zoom:2","1:1",0,"",22)
func troop_card(i,box):
	var cx=box.get_center().x
	var y=box.position.y
	var n=0
	for a in b.units:
		if !a.temp and a.kind==i:n+=1
	var dim=Sim.COST[i]>b.gold or n>=Sim.CAP[i]
	var h=hit(box,"buy:"+num(i))
	frame(box,Color("#15121a"),LINEN if h else LINE if dim else GOLD,8,2,5)
	var tier=d.tiers[i]
	var part=Rect2(box.position.x+5,y+5,box.size.x-10,box.size.y-59)
	if tier==0:cover(PORTRAIT[i],part,Color("#858189") if dim else Color.WHITE)
	else:
		fade(part,Color("#895620"))
		fit("u"+num(i)+"t"+num(tier+1),part)
	fade(Rect2(part.position.x,part.end.y-47,part.size.x,57),Color("#15121aff"),true)
	if h:draw_rect(box.grow(-3),Color(1,0.87,0.51,0.09))
	diamond(box.position+Vector2(7,7),4)
	diamond(Vector2(box.end.x-7,box.position.y+7),4)
	txt(TROOPS[i] if tier==0 else RANKS[i][tier],cx,box.end.y-36,22,LINEN,true,box.size.x-10,true)
	var c=Sim.COST[i]
	var w=25 if c>=100 else 18
	fit("coin",Rect2(cx-w-11,box.end.y-28,22,22))
	txt("Max." if n>=Sim.CAP[i] else num(c),cx+12,box.end.y-10,21,Color("#f39c89") if dim else GOLD,true)
	if n>0:
		draw_circle(Vector2(box.end.x-21,y+22),16,Color("#100e17eb"))
		draw_arc(Vector2(box.end.x-21,y+22),16,0,TAU,32,LINE,1.3,true)
		txt(n,box.end.x-21,y+29,20,LINEN,true)
func ability(i,x,w,big=false):
	var prep=b.phase=="prep"
	var off=!prep and b.cool[i]>0.01
	var area=Rect2(x,704,w,185)
	var center=Vector2(x+w/2.0,777)
	var hot=hit(area,["page:theo","page:heroes"][i] if prep and i<=1 else "power:"+num(i))
	var color=Color("#efbc65") if i==0 else PURPLE if i==1 else GOLD
	var r=62 if big else 50
	if !off:
		glow(center,r*1.52,color*Color(1,1,1,0.44+0.12*sin(tm*3)))
		if i<2 or target==i:draw_arc(center,r+9,0,TAU,72,color,1.2,true)
	circle_art(HEROES[b.hero] if i==1 else POWER_ART[i],center,r,LINEN if hot or target==i else color,Color("#6b6870") if off else Color.WHITE)
	if off:
		var s="Genutzt" if b.cool[i]>950 else num(ceil(b.cool[i]))+" s"
		txt(s,center.x,789,27,LINEN,true,2*r-5)
	if i<2:
		diamond(center+Vector2(0,-r-6),6,LINEN)
		frame(Rect2(x+3,826,w-6,32),Color("#191320fb"),color,4,1)
		txt("Theo" if i==0 else NAMES[b.hero],center.x,850,23,LINEN,true,w-12,true)
		txt("Dackelblick" if i==0 else ("Heerbann" if b.hero==0 and b.level>=50 else SKILL[b.hero]),center.x,881,18,color,true,w-4)
	else:txt(ABILITY[i],center.x,862,22,LINEN,true,w-2,true)
func dock():
	var prep=b.phase=="prep"
	fade(Rect2(0,591,1600,232),Color("#080710fb"),true)
	draw_rect(Rect2(0,823,1600,77),Color("#080710fb"))
	ornament(Vector2(810,699),746)
	ability(0,15,151,true)
	ability(1,180,151,true)
	if prep:
		for i in 7:troop_card(i,Rect2(351+i*132,714,123,170))
		button(Rect2(1292,714,285,82),"start","Boss starten" if b.wave%5==0 else "Welle starten",1,"skull" if b.wave%5==0 else "swords",26)
		button(Rect2(1292,806,285,78),"page:city","Stadt & Ausbau",0,"tower",25)
		button(Rect2(26,626,224,57),"page:formation","Aufstellung",0,"shield",22)
		button(Rect2(1348,626,230,57),"page:gear","Schmiede",0,"anvil",23)
	else:
		for i in 5:ability(i+2,346+i*139,136)
		button(Rect2(1062,721,211,74),"page:formation",FORM[b.formation],0,"shield",22)
		button(Rect2(1062,807,211,74),"gate","Tor zu" if b.gate else "Tor auf",2 if b.gate else 0,"tower",23)
		button(Rect2(1292,721,285,74),"reserve","Reserve · "+num(b.reserve),1 if b.reserve else 3,"horn",25)
		button(Rect2(1292,807,285,74),"page:recruit","Verstärkung",0,"swords",23)
		if b.last_stand>0:
			frame(Rect2(439,134,722,131),Color("#220f17f5"),GOLD,16,3,12)
			circle_art("theo",Vector2(481,190),63)
			txt(("Endboss Theo   ·   %.1f s"%b.last_stand).replace(".",","),846,179,31,GOLD,true,559,true)
			txt("„Niemand greift Herrchens Burg an!“",846,221,28,LINEN,true,555,true)
			bar(Rect2(558,237,570,11),b.last_stand/10.0,Color("#ed8e66"))
		elif b.gaze>0.0:
			frame(Rect2(547,136,506,75),Color("#271425ee"),GOLD,16,2,10)
			bar(Rect2(641,190,383,12),b.gaze/(7 if b.talents[0] else 5),Color("#ff7990"))
			circle_art("theo",Vector2(581,171),46)
			txt(("Dackelblick    %.1f s"%b.gaze).replace(".",","),831,177,30,LINEN,true,377,true)
		elif cap_t>0.0:
			frame(Rect2(411,136,778,60),Color("#140f1ddb"),LINE,8)
			txt(NAMES[b.hero]+"   ·   "+caption,800,175,25,LINEN,true,746,true)
		elif boss_t>0:
			for u in b.enemies:
				if u.boss:
					txt(Sim.TITANS[b.titan] if u.get("titan",-1)>=0 else FOES[u.kind],800,189,49,Color("#ffae80"),true,608,true,9)
					ornament(Vector2(800,213),235)
	if target>=0 or selected>=0:
		var s=ABILITY[target]+"  ·  Ziel wählen" if target>=0 else "Standort wählen"
		button(Rect2(586,615,428,60),"cancel",s+"    ×",2)
	if !visiting and prep and d.quest[0]>=GOALS[0]:
		button(Rect2(1350,171,229,53),"page:records","Auftrag erfüllt",2,"legend5",22)
func hud():
	crest()
	dock()

