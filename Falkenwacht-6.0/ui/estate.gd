extends "res://ui/hud.gd"
const TABS=["city","defense","troops","heroes","gear","science","records"]
const HEADS=["Stadt","Festung","Heer","Helden","Schmiede","Forschung","Gilde"]
const POINTS=[Vector2(0.20,0.22),Vector2(.51,.21),Vector2(.79,.18),Vector2(.16,.47),Vector2(.49,.46),Vector2(.85,.44),Vector2(.17,.72),Vector2(.54,.71),Vector2(.83,.71)]
const MARKS=[Vector2(.17,.65),Vector2(.16,.20),Vector2(.383,.115),Vector2(.733,.12),Vector2(.849,.419),Vector2(.727,.70),Vector2(.50,.37)]
func screen(title,has_tabs=false,can_close=true):
	draw_rect(Rect2(0,0,1600,900),Color("#04040bb6"))
	frame(Rect2(89,33,1422,833),Color("#12141ffa"),Color("#cba065"),17,2,23)
	frame(Rect2(96,40,1408,819),Color.TRANSPARENT,Color("#725839"),12,1)
	fade(Rect2(102,43,1395,284),Color("#75462437"))
	txt(title,132,100,40,LINEN,false,820,true)
	if has_tabs:
		pic("coin",Rect2(1002,62,38,38))
		txt("∞" if b.sandbox else d.gold,1054,93,29,GOLD,false,138,true)
		fit("gem",Rect2(1204,57,38,44))
		txt("∞" if b.sandbox else d.gems,1254,93,29,PURPLE,false,117,true)
		for j in TABS.size():
			button(Rect2(130+j*193,117,185,59),"page:"+TABS[j],HEADS[j],2 if page==TABS[j] else 0,"",25)
	else:ornament(Vector2(800,126),667)
	if can_close:button(Rect2(1410,53,71,57),"close","×",0,"",35)
func city():
	var a=Rect2(130,197,952,610)
	cover("city",a)
	fade(Rect2(130,197,952,118),Color("#120f18a5"))
	draw_rect(a,LINE,false,2)
	for j in 9:
		var p=a.position+a.size*POINTS[j]
		var r=Rect2(p.x-100,p.y+24,200,50)
		var h=hit(r.grow(6),"building:"+num(j))
		glow(p,35+8*sin(j+tm*3),Color("#ffb629b6"))
		diamond(p,12,GOLD if d.build[j] else MUTE)
		diamond(p,7,Color("#54221b"))
		panel(r,j==card_idx,h)
		txt(BUILDINGS[j]+"  "+num(d.build[j]),p.x,r.position.y+33,21,LINEN,true,184,true)
		if d.build[j]:
			var height0=24+d.build[j]*5
			stamp("flag",p-Vector2(0,5),height0)
			glow(p-Vector2(0,height0),31+6*d.build[j],Color(1.0,0.69,0.28,0.44+0.14*sin(j+tm*2.7)))
			for k in d.build[j]:diamond(p+Vector2((k-(d.build[j]-1)/2.0)*15,76),6,GOLD)
	var i=card_idx
	frame(Rect2(1096,197,371,610),Color("#191922"),LINE)
	var tex=img("city")
	var part=Rect2(POINTS[i]*tex.get_size()-Vector2(188,113),Vector2(376,226))
	part.position=part.position.clamp(Vector2.ZERO,tex.get_size()-part.size)
	draw_texture_rect_region(tex,Rect2(1103,204,357,213),part,Color(1.0,1.0,1.0,0.65+0.07*d.build[i]))
	fade(Rect2(1103,337,357,85),Color("#191922"),true)
	txt(BUILDINGS[i],1280,433,34,LINEN,true,335,true)
	txt("STUFE %d / 5"%d.build[i],1280,475,21,GOLD,true)
	ornament(Vector2(1281,501),127)
	self.wrap(BENEFIT[i],Rect2(1123,524,317,121),24,MUTE,true)
	button(Rect2(1118,654,327,68),"build:"+num(i),("Bauen" if !d.build[i] else "Ausbauen")+"   "+num(city_price(i))+" Gold" if d.build[i]<5 else "Voll ausgebaut",1 if d.build[i]<5 else 3,"",23)
	button(Rect2(1118,733,327,55),"close","Zurück zur Mauer")
func defense():
	for i in 6:
		var r=Rect2(130+(i%3)*452,195+int(i/3.0)*239,433,227)
		var p=r.position
		panel(r)
		fit(TECH_ICON[i],Rect2(p+Vector2(12,10),Vector2(97,92)))
		txt(TECH[i],p.x+119,p.y+44,27,LINEN,false,290,true)
		txt("STUFE %d / 5"%d.tech[i],p.x+119,p.y+80,21,GOLD)
		self.wrap(DESC[i],Rect2(p+Vector2(19,100),Vector2(391,60)),20)
		button(Rect2(p+Vector2(16,161),Vector2(401,55)),"tech:"+num(i),"Ausbauen   ·   "+num(tech_price(i))+" Gold" if d.tech[i]<5 else "Voll ausgebaut",2 if d.tech[i]<5 else 3)
	frame(Rect2(130,687,1337,117),Color("#201b20"),LINE)
	txt(["Holzpalisade","Steinmauer","Festungsmauer"][mini(2,d.tech[0])],161,733,29,LINEN,false,370,true)
	txt("Bergfried  %d / %d"%[b.keep,b.keep_max],161,774,22,MUTE)
	bar(Rect2(533,722,412,39),b.wall/float(b.wall_max),Color("#539c55"))
	txt("%d / %d"%[b.wall,b.wall_max],738,749,23,LINEN,true)
	button(Rect2(986,705,453,78),"repair:0","Reparatur  +550   ·   55 Gold",1 if d.wall<b.wall_max else 3)
func school():
	for i in 7:
		var r=Rect2(130+(i%4)*336,194+int(i/4.0)*308,324,298)
		var p=r.position
		var stage=d.tiers[i]
		var art="u"+num(i)+"t"+num(mini(3,stage+2))
		panel(r)
		fade(r.grow(-3),Color("#a26d3241"))
		fit(art,Rect2(p+Vector2(16,12),Vector2(292,106)))
		txt(RANKS[i][stage],p.x+162,p.y+145,25,LINEN,true,294,true)
		self.wrap(ROLES[i],Rect2(p+Vector2(16,155),Vector2(292,65)),21,MUTE,true)
		button(Rect2(p+Vector2(10,225),Vector2(304,61)),"promote:"+num(i),RANKS[i][mini(2,stage+1)]+" · "+num(tier_price(i)) if stage<2 else "Rang III erreicht",2 if stage<2 else 3,"",22)
	txt("Heeresstärke",1300,579,28,LINEN,true,290,true)
	txt("%d / %d"%[b.units.size(),b.max_units],1300,637,34,GOLD,true)
	self.wrap("Beförderungen gelten für alle aktuellen und künftigen Kämpfer einer Gattung. Die Kosten zahlst du in Gold.",Rect2(1167,656,270,131),21,MUTE,true)
func science():
	for j in 3:
		var y=200+j*166
		txt(["Stahl","Bollwerk","Arkana"][j],137,y+79,28,GOLD,false,172,true)
		for k in 3:
			var i=j*3+k
			var x=318+389*k
			var maxrank=1 if k==2 else 3
			var n=d.research[i]
			var lock=k>0 and !d.research[i-1]
			var r=Rect2(x,y,370,148)
			if k!=2:draw_line(Vector2(r.end.x,y+74),Vector2(r.end.x+20,y+74),GOLD if n>0 else LINE,4)
			var h=hit(r,"study:"+num(i))
			panel(r,n>0,h)
			txt(SCIENCE[i],x+18,y+40,26,MUTE if lock else LINEN,false,275,true)
			txt("%d/%d"%[n,maxrank],x+300,y+39,21,GOLD)
			txt(SCI_DESC[i],x+18,y+79,22,MUTE,false,340)
			if !lock and n<maxrank:
				fit("gem",Rect2(x+16,y+96,29,34))
				txt(num(study_price(i))+"   ·   Erforschen",x+56,y+122,22,PURPLE)
			else:txt("Gesperrt" if lock else "Erforscht",x+17,y+122,22,MUTE if lock else GREEN)
	ornament(Vector2(800,718),437)
	self.wrap("Erforsche die Zweige von links nach rechts. Kristalle und Wissen bleiben beim Neustart eines Durchlaufs auf diesem Platz erhalten.",Rect2(231,740,1138,76),23,MUTE,true)
func world():
	screen("Kriegskarte")
	var map_rect=Rect2(130,155,985,637)
	pic("world",map_rect)
	draw_rect(map_rect,LINE,false,2)
	var prev=Vector2.ZERO
	for j in 7:
		var p=map_rect.position+map_rect.size*MARKS[j]
		if j>0:
			draw_dashed_line(prev,p,Color("#281b15"),6,12)
			draw_dashed_line(prev,p,GOLD if d.endless or j<=zone() else MUTE,3,12)
		prev=p
	for j in 7:
		var p=map_rect.position+map_rect.size*MARKS[j]
		var active=j==region
		var color=GOLD if active else MUTE
		var box=Rect2(p.x-104,p.y+26,208,47)
		var hot=hit(Rect2(p.x-104,p.y-31,208,110),"region:"+num(j))
		glow(p,62,Color("#ffbe398f") if j==zone() else Color("#21132077"))
		draw_circle(p,26,INK)
		draw_arc(p,25,0,TAU,48,color,2,true)
		txt(j+1,p.x,p.y+9,24,color,true,45,true)
		panel(box,active,hot)
		txt(ZONES[j],p.x,p.y+57,21,LINEN,true,195,true)
	frame(Rect2(1131,155,339,637),Color("#171721"),LINE)
	cover(TERRAIN[region],Rect2(1140,164,321,183))
	txt(ZONES[region],1300,393,31,LINEN,true,314,true)
	txt("Welle %d – %d"%[region*15+1,mini(100,region*15+15)],1300,433,23,GOLD,true)
	self.wrap(story_for(region),Rect2(1156,461,290,223),23,MUTE,true)
	var msg="Hier kämpfen" if d.endless else "Am Schauplatz" if region==zone() else "Besucht" if region<zone() else "Ab Welle "+num(region*15+1)
	button(Rect2(1150,705,302,63),"travel",msg,2 if d.endless or region==zone() else 3)
	txt("Endlosmodus  ·  Schauplatz frei wählbar" if d.endless else "Kampagne  ·  Die Reise folgt deinen Siegen",631,834,21,GOLD,true,961)
func formations():
	screen("Schlachtordnung")
	var info=["Die Truppen rücken selbstständig vor. Verschiebe einen Kämpfer direkt auf dem Schlachtfeld.","Schwertkämpfer halten die Front. Die hinteren Reihen sind geschützt.","Lanzenträger sichern den Zugang. Gut gegen schnelle Angreifer und schwere Gegner.","Ziehe das Heer vor die Mauer zurück, damit Türme und Schützen die Horde treffen."]
	for i in 4:
		var r=Rect2(135+i*336,164,318,487)
		var p=r.position
		var c=r.get_center().x
		var h=hit(r,"form:"+num(i))
		panel(r,b.formation==i,h)
		fit(["u2","u0t3","u1t3","tower"][i],Rect2(p+Vector2(48,22),Vector2(220,154)))
		txt(FORM[i],c,386,30,LINEN,true,283,true)
		self.wrap(info[i],Rect2(p.x+19,415,280,134),22,MUTE,true)
		button(Rect2(p.x+14,565,290,66),"form:"+num(i),"Aktiv" if b.formation==i else "Wählen",2 if b.formation==i else 0)
	button(Rect2(134,685,412,76),"gate","Tor schließen" if b.gate else "Tor öffnen",2,"tower")
	self.wrap("Ein offenes Tor lässt Gegner zum Bergfried durch. Nach sechs Kampfsekunden fällt der Riegel automatisch. Der Einsatz der Reserve öffnet das Tor ebenfalls.",Rect2(583,684,841,102),23)
	txt("Tippe auf einen Kämpfer und dann auf sein Ziel oder ziehe ihn direkt an seine Position.",800,824,22,GOLD,true,1240)
func recruitment():
	screen("Verstärkung")
	txt("Noch %d Gold  ·  %d / %d Einheiten"%[b.gold,b.units.size(),b.max_units],800,226,32,GOLD,true,1160,true)
	for j in 7:troop_card(j,Rect2(143+j*190,284,174,240))
	self.wrap("Rekrutiere Truppen durch Antippen. Neue Einheiten rücken direkt zum Heer vor. Jeder Bogenschütze besetzt einen der vier geschützten Mauerplätze.",Rect2(237,573,1126,105),25,MUTE,true)
	button(Rect2(580,722,440,71),"close","Zurück ins Gefecht",1)

