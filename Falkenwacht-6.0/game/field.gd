extends "res://ui/canvas.gd"
const BODY=[101,97,128,73,109,99,94,91,121,139]
const MON=[110,79,105,159,115,208,99,157,127,122,82,151,204,101,223,227,103,116,140,126,180,244]
const WALK=["u0","u1","u2","u4","m0","m1","m3","m5","m6","m11","u0t2","u0t3","u2t3"]
const FXS={"imperial6":1.48,"rally6":1.61,"rush6":0.55,"line6":1.25,"cleaver6":0.68,"hit":0.28,"horn":1.0,"wall":0.7,"fall":2.35,"ice":1.1,"fire":0.77,"slash":0.22,"text":1.5,"coin":0.85,"portal":1.35,"revive":1.4,"heal":0.75,"breach":1.9,"hero":1.45,"boss":1.6,"gaze":1.0,"combo":1.9,"avatar":1.28,"plate":0.97,"bolt5":0.38,"divine":1.8,"tower_fall":1.42}
var fx=[]
var shakes=0.0
var parade=0.0
var end_delay=0.0
var hero_intro=0.0
var noise=0.0
var dog_face=false
var dog_run=0.0
var dog_last=Vector2(198,605)
var moving=false
var sound
var look=Transform2D.IDENTITY
var elapsed=0.0
var guestfx=[]
var boss_t=0.0
var caption=""
var cap_t=0.0
var skytime=0.0
func handle_fx(events):
	for e in events:
		if coop and coop.role=="host" and coop.ready_peer and guestfx.size()<110:guestfx.append(e.duplicate(true))
		var k=e.type
		_field_cue6(e)
		if k=="plate":
			shakes=9.0
		if k=="tower_fall":
			shakes=13.0
			sound.play("impact")
		if k=="avatar":
			sound.play(["sword","horn","fire","ice","heal","portal"][e.index])
		if k=="divine":
			for j in range(fx.size()-1,-1,-1):
				if fx[j].e.type=="shot" and fx[j].e.enemy:fx.remove_at(j)
		if k=="bolt5":
			shakes=4.0
			sound.play("impact")
		if k=="climate":
			toast(Sim.SKY[b.climate]+"  ·  "+Sim.WEATHER_EFFECT[b.climate],2.2)
		if k=="last_stand":
			sound.play("bark")
			sound.play("puppy")
			shakes=9.0
			cap_t=0.0
			boss_t=0.0
		if k=="heerbann":
			sound.play("heerbann" if ResourceLoader.exists("res://music/heerbann.ogg") else "bossintro")
			parade=8.0
		if k=="hero":
			var h=int(e.hero)
			caption=VOICES[h] if h!=0 or b.level<50 else "Der schwarze Heerbann!"
			sound.say(h,VOICES[h])
			cap_t=3.35
			hero_intro=1.2
		if k=="gaze":
			sound.play("bark")
			sound.play("puppy")
			wave_gaze=true
			caption="Dackelblick"
			cap_t=0.0
		if k=="boss":
			boss_t=2.1
			sound.play("boss")
			sound.play("bossintro")
		if k=="win":
			end_delay=1.45 if b.wave%5==0 else 0.8
			sound.play("victory")
		if k=="loss":
			end_delay=1.1
			sound.play("defeat")
		if k in ["ice","fire","heal","coin","horn","portal"]:sound.play(k)
		if k=="slash":sound.play("sword")
		if k in ["breach","wall"]:sound.play("impact")
		if k=="shot" and e.fx in ["arrow","bolt"]:sound.play("arrow")
		if k in ["breach","wall","fire"]:shakes=8.0 if k=="wall" else 13.0
		if k=="fall" and e.unit.boss:
			noise=1.2
			shakes=12.0
		if FXS.has(k) or k=="shot":
			if opts.detail==0 and k in ["slash","hit","heal"] and fx.size()>14:continue
			if fx.size()>=220:fx.pop_front()
			fx.append({"e":e,"age":0.0,"life":float(e.get("duration",FXS.get(k,0.65)))})
func tick_effects(delta,real):
	shakes=maxf(0,shakes-43*real)
	_arrival6=maxf(0.0,_arrival6-real)
	_march6=maxf(0.0,_march6-delta)
	_pipers6=maxf(0.0,_pipers6-delta)
	_strike6=maxf(0.0,_strike6-real)
	_flash6=maxf(0.0,_flash6-delta)
	if _strike6>0:shakes=maxf(shakes,minf(11.0,_strike6*13.0))
	if _march6>0:shakes=maxf(shakes,3.8*minf(1.0,_march6))
	if b.storm_t6>=4.5 and b.hazard6==3:shakes=maxf(shakes,7.5)
	noise=maxf(0,noise-real)
	parade=maxf(0,parade-delta)
	hero_intro=maxf(0,hero_intro-delta)
	boss_t=maxf(0,boss_t-real)
	cap_t=maxf(0,cap_t-real)
	elapsed+=delta
	skytime+=real
	moving=dog_last.distance_to(b.theo)>0.3
	if moving:
		dog_run=0.14
		dog_face=b.theo.x<dog_last.x
		dog_last=b.theo
	else:dog_run=maxf(0,dog_run-delta)
	for j in range(fx.size()-1,-1,-1):
		var f=fx[j]
		if (b.gaze>0 or b.last_stand>0 or b.wave6>0) and f.e.type=="shot" and f.e.enemy:continue
		f.age+=delta
		if f.age>=f.life:fx.remove_at(j)
func clear_art():
	_arrival6=0.0
	_march6=0.0
	_pipers6=0.0
	_strike6=0.0
	_flash6=0.0
	fx.clear()
	parade=0.0
	hero_intro=0.0
	noise=0.0
	guestfx.clear()
	boss_t=0.0
	cap_t=0.0
	shakes=0.0
	end_delay=0.0
	dog_run=0.0
	dog_last=b.theo
	dog_face=false
	zoom=1.0
	camera=Vector2(800,450)
func camera_transform():
	camera.x=clampf(camera.x,800.0/zoom,1600-800.0/zoom)
	camera.y=clampf(camera.y,450.0/zoom,900-450.0/zoom)
	var shake=Vector2(sin(tm*178),sin(tm*152))*shakes*0.43 if opts.detail>0 else Vector2.ZERO
	var lens=zoom
	var eye=camera
	if opts.detail>0:
		if _arrival6>0.0:
			var pan=sin(PI*_arrival6/2.1)
			lens+=0.19*pan
			eye=eye.lerp(Vector2(1164,423),0.17*pan)
		if _march6>0.0:
			var wide=smoothstep(0,1.3,_march6)*smoothstep(0,0.87,5.8-_march6)
			var kickoff=sin(PI*clampf((5.8-_march6)/0.88,0.0,1.0))
			lens=lerpf(lens,1.0,wide)+kickoff*0.15
			eye=eye.lerp(Vector2(800,450),wide)
	eye=eye.clamp(Vector2(800,450)/lens,Vector2(1600,900)-Vector2(800,450)/lens)
	look=Transform2D(0.0,Vector2(lens,lens),0.0,Vector2(800,450)-eye*lens+shake)
	draw_set_transform_matrix(look)
func ground(p):
	return look.affine_inverse()*p
func weather():
	var t=skytime
	var w=b.climate
	var night=0.12*(0.5-0.5*cos(t*0.116+0.78*(b.wave-1)))+(0.47 if b.night else 0.0)
	var sky=Rect2(0,0,1600,900)
	if b.blood:
		draw_rect(sky,Color(0.28,0.02,0.04,0.5))
		glow(Vector2(1165,217),237,Color("#ff220eb4"))
		draw_circle(Vector2(1165,217),69,Color("#ee562c"),true,-1,true)
		draw_arc(Vector2(1165,217),69,0,TAU,92,Color("#ffad6f"),3,true)
		for j in 35:
			var p=Vector2(1165,217)+Vector2.from_angle(13.13*j)*fmod(j*23.46,57)
			draw_circle(p,4+j%10,Color(0.3,0.02,0.0,0.07))
	else:
		draw_rect(sky,Color(0.039,0.05,0.176,night))
		if b.night:
			fade(Rect2(0,0,1600,446),Color("#010721bc"))
			for j in 30+35*opts.detail:
				var p=Vector2(421+fmod(j*278.51,1074),fmod(j*173.7,305))
				draw_circle(p,0.8+j%3*0.3,Color(0.86,0.95,1.0,0.45+0.35*sin(t+j*8.15)))
			var moon=Vector2(1114+36*sin(t*0.024),228+20*cos(t*0.032))
			glow(moon,209,Color("#c1ddff8e"))
			draw_circle(moon,51,Color("#ebf5ff"),true,-1,true)
			for j in 24:
				var p=moon+Vector2.from_angle(17.31*j)*fmod(j*19.77,42)
				draw_circle(p,2+j%7,Color(0.27,0.38,0.56,0.065))
	if parade>0:draw_rect(sky,Color(0.041,0.012,0.092,0.58*minf(1,parade)))
	if w==2:
		fade(Rect2(0,180,1600,520),Color("#d2ebff39"),true)
		for j in 32+61*opts.detail:
			var p=Vector2(fposmod(j*167.1+t*38,1680)+sin(j+t)*18,fposmod(j*54.1+t*(64+j%75),810))
			draw_circle(p,1.2+j%3*0.7,Color(0.91,0.96,1,0.65))
	elif w in [1,4]:
		fade(Rect2(0,0,1600,644),Color("#0b0c2ba4") if w==4 else Color("#17345288"))
		for j in 32+61*opts.detail:
			var p=Vector2(fposmod(j*114.5-t*173,1640),fposmod(j*43.2+t*(690+j%136),835))
			draw_line(p,p+Vector2(-6,23),Color(0.88,0.92,1,0.38),1.4)
		for j in 19*opts.detail:
			var p=Vector2(fmod(j*237.8,1540),477+fmod(j*321.5,202))
			var q=fposmod(t*1.17+j*0.724,1.0)
			draw_set_transform_matrix(look*Transform2D(0.0,Vector2(1.0,0.26),0,p))
			draw_arc(Vector2.ZERO,1+q*19,0,TAU,20,Color(0.77,0.93,1,(1-q)*0.46),1.7)
		draw_set_transform_matrix(look)
	elif w==3:
		fade(Rect2(0,76,1600,430),Color("#caf0ff57"),true)
		for i in 12:glow(Vector2(fmod(t*54+i*201.2,2200)-300,382+i%4*29),483,Color("#eaf5ff67"),0.19)
	for j in 32*opts.detail:
		var p=Vector2(fmod(j*213.1+t*(21+j%30),1620),675-fmod(j*174.2+t*29,489))
		draw_circle(p,0.8+j%3*0.5,Color(1.0,0.78,0.38,0.32+0.24*sin(j+t*3.1)))

func _battle_wear():
	var hp=float(b.wall)/maxi(1,b.wall_max)
	if hp>0.71 and b.burning<=0.0:return
	var t=elapsed
	var count=2 if hp>0.38 else 5
	for i in count:
		var base=Vector2(99+74*i,499+21*(i%3))
		if b.burning>0 or hp<0.24:
			var flame=0.83+0.16*sin(t*7.7+i)
			stamp("blast",base,113*flame,Color(1,0.6,0.3,0.57))
			if opts.detail>0:
				for j in 7:
					var f=fposmod(t*(0.9+j*0.07)+1.212*j,1.0)
					var p=base-Vector2(13*sin(t*3+j*2.7)+37*f,f*182+31)
					draw_circle(p,1.4+j%3,Color(1.0,0.65+0.27*f,0.21,1-f))
		if hp<0.38:
			for j in 7:
				var block=base+Vector2(49*sin(14.5*j+1.6*i),76+12*cos(j*22))
				var r=Rect2(block,Vector2(14+2*(j%3),9))
				draw_rect(r,Color("#483a35"))
				draw_rect(Rect2(block,Vector2(r.size.x,2)),Color("#c4a78b"))

func _actor_shadow(u):
	var h=height(u)
	var factor=0.15 if u.air else 0.25
	glow(u.pos,h*(0.57 if u.air else 0.78),Color("#09060798") if u.air else Color("#090607ba"),factor)
	if opts.detail<1 or u.hidden or u.air or b.last_stand>0 and u.enemy:return
	if opts.detail==1 and not (u.boss or u.has("elite")):return
	# Project the moving silhouette across the ground, away from the torches
	# at night. The nearby contact shadow above remains independent of light.
	var lean=(0.44 if b.blood or b.night else -0.51)+0.00024*(800-u.pos.x)+0.09*sin(0.071*elapsed)
	var view=Transform2D(Vector2(1,0),Vector2(-lean,-0.23),u.pos)
	draw_set_transform_matrix(look*view)
	var color=Color(0.075,0.04,0.045,0.37 if b.climate==0 else 0.24)
	stamp(sprite_key(u),Vector2.ZERO,h,color,u.has("converted"))
	draw_set_transform_matrix(look)

func _fifth_avatar():
	if b.avatar_art<0:return
	var p=Vector2(326,647)
	var t=elapsed
	var cast=maxf(0,b.avatar_cd-13.28)/0.72
	glow(p,97,Color("#05040bce"),0.23)
	draw_set_transform_matrix(look*Transform2D(0,Vector2(1,0.29),0,p))
	for j in 3:
		var start=t*0.74+j*TAU/3.0
		draw_arc(Vector2.ZERO,52,start,start+1.74,32,Color("#ffdf9895"),4,true)
	draw_set_transform_matrix(look)
	if cast>0:glow(p-Vector2(0,62),139,Color(1.0,0.79,0.32,cast))
	var height5=146+sin(t*3)*1.6+7*sin(cast*PI)
	draw_set_transform_matrix(look*Transform2D(0.06*sin(cast*PI),p))
	stamp("e5_"+num(b.avatar_art),Vector2.ZERO,height5)
	draw_set_transform_matrix(look)
	diamond(p-Vector2(0,height5+13),8,Color("#ffdaa2"))

func _titan_crest(u):
	# A two-part combat indicator above the giant. Broken seals do not
	# obscure the body or a player's aim while selecting other creatures.
	var anchor=at_unit(u)-Vector2(0,height(u)+9)
	anchor.x=clampf(anchor.x,197,1403)
	anchor.y=maxf(223,anchor.y)
	if b.last_stand>0:
		anchor.y=u.pos.y-height(u)*0.82
	var w=225
	var x=anchor.x-w*0.5
	var y=anchor.y
	txt(Sim.TITANS[u.titan]+"  ·  "+num(u.stage+1),anchor.x,y-13,22,LINEN,true,315,true)
	frame(Rect2(x-5,y-5,w+10,31),Color("#15121aee"),Color("#bd8b55"),6,1)
	draw_rect(Rect2(x,y,w*u.hp/float(u.max_hp),9),Color("#e35b55"))
	for j in 2:
		var r=Rect2(x+j*114,y+13,111,7)
		if b.plates[j]>0:
			draw_rect(Rect2(r.position,Vector2(r.size.x*float(b.plates[j])/maxi(1,b.plate_max[j]),7)),GOLD if j==0 else ICE)
			if b.plate_target==j:
				diamond(r.get_center()+Vector2(0,8),5,LINEN)
		else:
			draw_line(r.position+Vector2(2,3),r.end-Vector2(2,4),Color("#52414a"),2)

func _divine_sausage(p:Vector2,size:float):
	# Dangles from Theo's mouth while the army gets back on its feet.
	p+=Vector2(size*0.352,-size*0.708)
	var scale5=size/175.0
	draw_set_transform_matrix(look*Transform2D(0.26+sin(elapsed*5.2)*0.14,Vector2(scale5,scale5),0,p))
	var rope=PackedVector2Array([Vector2(-28,-4),Vector2(-16,1),Vector2(2,3),Vector2(19,1),Vector2(38,-6)])
	for y in [0,-1]:
		var color=Color("#442311") if y==0 else Color("#be693f")
		for j in 4:
			draw_line(rope[j]+Vector2(0,y),rope[j+1]+Vector2(0,y),color,21 if y==0 else 17,true)
			draw_circle(rope[j]+Vector2(0,y),10.5 if y==0 else 8.5,color,true,-1,true)
		draw_circle(rope[-1]+Vector2(0,y),10.5 if y==0 else 8.5,color,true,-1,true)
	for side in [-1,1]:
		var end=rope[0] if side<0 else rope[-1]
		var offset=Vector2(side*8,-3)
		draw_line(end+offset-Vector2(-2*side,6),end+offset+Vector2(-2*side,6),LINEN,3,true)
		draw_colored_polygon(PackedVector2Array([end+offset,end+offset+Vector2(side*9,-11),end+offset+Vector2(side*12,2)]),Color("#e7874a"))
	draw_polyline(PackedVector2Array([Vector2(-25,-8),Vector2(-14,-4),Vector2(12,-4),Vector2(28,-9)]),Color("#ffd99f"),2.4,true)
	draw_set_transform_matrix(look)


func bg():
	var z=zone()
	var castle=["wood","field","fortress"][mini(2,d.tech[0])]
	if b.siege6 and b.layer6>=2:cover("ruin6",Rect2(0,0,1600,900))
	elif b.butcher6:cover("wurstheim",Rect2(0,0,1600,900))
	elif z==0:pic(castle,Rect2(0,0,1600,900))
	else:
		pic(TERRAIN[z],Rect2(0,0,1600,900))
		var im=img(castle)
		var pts=PackedVector2Array([Vector2(0,0),Vector2(260,0),Vector2(570,0),Vector2(570,900),Vector2(260,900),Vector2(0,900)])
		var uvs=PackedVector2Array()
		for p in pts:uvs.append(p/Vector2(1600,900))
		var a=Color.WHITE
		var c=Color(1,1,1,0)
		draw_polygon(pts,PackedColorArray([a,a,c,c,a,a]),uvs,im)
	weather()
	var t=elapsed
	glow(Vector2(1450,387),117+8*sin(t*4),Color("#ff741f85"))
	if d.tech[4] and b.layer6<2 and !b.reverse6:stamp("moat",b.fort[3],244)
	if b.siege6:_terrain6()
	if b.sea6:_fleet6()
	if d.tech[5] and b.layer6<2 and !b.reverse6:
		for i in 4:stamp("stakes",b.fort[4]+Vector2(50-i*33,-79+53*i),46)
	if d.tech[1] or b.reverse6:
		stamp("ruin" if b.wall<0.24*b.wall_max or b.layer6>=2 else "watch2" if d.tech[1]>1 else "watch",b.fort[0],210)
	if d.tech[2] and !b.reverse6:stamp("ballista" if b.layer6<3 else "ruin",b.fort[1],101)
	if d.tech[3] and !b.reverse6:stamp("catapult" if b.layer6<4 else "ruin",b.fort[2],115)
	if (b.gate or b.wall<=0) and b.layer6<2:
		draw_circle(Vector2(144,484),59,Color("#1c110fef"))
		draw_rect(Rect2(85,484,118,121),Color("#180f10f1"))
		glow(Vector2(144,578),76,Color("#ffc24cb9"))
	if b.wall<0.65*b.wall_max or b.burning>0:
		for i in (4 if b.wall<0.25*b.wall_max else 2):
			var p=Vector2(70+i*81,442+i*25)
			stamp("smoke",p,192+17*sin(t*5+i))
			glow(p-Vector2(0,53),92,Color("#ff521786"))
	if b.wall<=0 and b.layer6<2:stamp("ruin",Vector2(160,610),238)
	_battle_wear()
	for i in 2:
		var p=Vector2(47+i*174,464-12*i)
		glow(p,64+8*sin(16*t+i),Color("#ff7c2289"))
		if opts.detail>0:
			for j in 11:
				draw_circle(p+Vector2(sin(j*13.8+t*4)*10,-fmod(t*70+j*71.8,73)),1.6,GOLD)
	
	draw_set_transform_matrix(look*Transform2D(0.036*sin(t*2.7),Vector2(180,530)))
	stamp("flag",Vector2(-43,0),155)
	draw_set_transform_matrix(look)
	glow(Vector2(226,501),100,Color("#9a49ff47"))
	stamp(HERO_ART[b.hero],Vector2(217,564),126+1.7*sin(t*2.3))
	if hero_intro>0:glow(Vector2(247,462),183*hero_intro,Color("#edc1ffd9"))
func sprite_key(u):
	if u.has("visitor6"):return "e5_0"
	if u.has("titan"):return "butcher" if u.titan==6 else "t5_"+num(u.titan)
	if u.has("elite"):return "e5_"+num(u.elite)
	if u.has("converted"):return "m"+num(u.converted)
	if u.enemy:return "m"+num(11 if u.kind==14 else u.kind)
	if u.kind>=7:return ["ghoul","oskar","guardian"][u.kind-7]
	return "u"+num(u.kind)+("t"+num(u.tier+1) if u.tier else "")
func height(u):
	if u.has("elite"):return [113,99,114,106,146,116,122,158,121,143][u.elite]
	if u.has("titan"):return [268,259,336,254,265,299,301][u.titan]
	if u.has("brood"):return 49
	if u.has("converted"):return MON[u.converted]
	var h=MON[u.kind] if u.enemy else BODY[u.kind]
	if u.air and !u.enemy:h=148
	return h*(1.0+0.00087*(u.pos.y-548))*(1.0+u.tier*0.043)
func at_unit(u):
	return u.pos-Vector2(0,(86 if u.has("titan") else 119) if u.air else 0)
func find_unit(group,p):
	var goal=null
	var score=99999
	for u in group:
		var dist=(at_unit(u)-Vector2(0,height(u)*0.43)).distance_to(p)
		if dist<maxf(56,height(u)*0.59) and dist<score:
			goal=u
			score=dist
	return goal
func fighter(u):
	var p=at_unit(u)
	var h=height(u)
	var key=sprite_key(u)
	var ix=u.id*3.3
	var t=elapsed+ix
	var in_motion=u.walk and u.stun<=0
	var levitating=u.air or (u.enemy and u.kind in [4,8,19]) or (!u.enemy and u.kind==8)
	var attack=sin(u.attack*PI/0.4) if u.attack>0 else 0.0
	var tint=Color.WHITE
	if u.has("mutation6"):
		tint=[Color.WHITE,Color(1.11,1.22,1.39),Color(0.77,1.07,1.39),Color(1.43,1.17,0.61)][u.mutation6]
	if u.has("kit6") and u.kit6>0:
		tint=Color(1.0+0.07*u.kit6,1.0+0.03*u.kit6,1.0-0.09*u.kit6)
	if u.hidden:tint=Color(0.53,0.66,0.92,0.14)
	elif u.hit>0:tint=Color(2.1,1.45,1.25)
	elif u.mutant:tint=Color(1.54,0.64,0.78)
	elif u.enemy and u.kind==14:tint=Color(1.7,0.44,0.54)
	elif u.stun>0:tint=Color(0.6,0.85,1.4)
	if u.stun<=0:
		if levitating:p.y+=sin(t*3.8)*7-6
		elif in_motion:p.y-=absf(sin(t*11))*5
		else:p.y+=1.55*sin(t*2.6)
	var direction=-1 if u.enemy else 1
	p.x+=direction*(attack*13-u.hit*58)
	if key in ["u0","u1","m0"] and attack>0:
		key+="a"+num(clampi(int((0.39-u.attack)*10.25),0,3))
	elif key in WALK and (in_motion or u.air) and u.stun<=0:
		key+="-"+num(int(t*(9.5 if u.air else 13.0))%6)
	if (u.kind==2 or u.kind==9 and u.enemy) and in_motion and opts.detail>0 and b.siege6:
		for j in 4:
			var q=fposmod(t*1.72+j*0.47,1.0)
			var dust=p-Vector2(direction*(24+q*93),3+q*36+sin(t*6)*4)
			var col=Color(0.89,0.92,1,0.48*(1-q)) if b.season6==3 else Color(0.77,0.62,0.46,0.4*(1-q))
			glow(dust,25+q*36,col,0.43)
	if !u.enemy and u.kind==2 and in_motion and opts.detail>0:
		for j in 4:glow(p+Vector2(-74-23*j,-17-16*sin(t*12+j)),32,Color("#e6b78155"),0.62)
	if u.mutant:glow(p-Vector2(0,h*0.5),h,Color("#ec102963"))
	if u.get("titan",-1)==6:
		glow(p-Vector2(0,165),236+43*u.stage,Color(1.0,0.27,0.03,0.4+0.12*u.stage))
		if opts.detail>0:
			for j in 17:
				var k=fposmod(elapsed*0.71+j*0.67,1.0)
				var ember=p+Vector2(146*sin(j*6.79+elapsed*0.7),-k*310)
				draw_circle(ember,1.3+2*(j%3),Color(1.0,0.38+0.3*k,0.08,1.0-k))
	if u.has("nemesis6"):
		glow(p-Vector2(0,h*0.47),h,Color("#b81c3387"))
		stamp("flag",p+Vector2(51,-117),119,Color("#ff7066"))
	if u.has("converted") and opts.detail>0:
		diamond(p-Vector2(0,h+17),5.2,GREEN)
	if u.id==selected or u.id==b.focus:
		var color=GOLD if !u.enemy else Color("#ff6449")
		draw_set_transform_matrix(look*Transform2D(0,Vector2(1,0.33),0,p))
		draw_arc(Vector2.ZERO,h*0.56,0,TAU,54,color,5,true)
		draw_set_transform_matrix(look)
	if u.enemy and b.last_stand>0:
		var bow=smoothstep(0.0,0.44,10.0-b.last_stand)*smoothstep(0.0,0.23,b.last_stand)
		p=p.lerp(u.pos,bow)
		draw_set_transform_matrix(look*Transform2D(-0.49*bow,Vector2(1.0,1.0-bow*0.34),0,p))
		stamp(key,Vector2.ZERO,h,tint)
		draw_set_transform_matrix(look)
		draw_heart(p+Vector2(-h*0.26,-h*0.77-13+sin(t*3)*6),6.5)
		return
	if u.has("elite") or u.has("titan"):
		# Apply momentum to a character's centre of mass before each strike.
		var gait=sin(t*(7.1 if u.boss else 12.6)) if in_motion else 0.0
		var acc=direction*(0.084*attack+gait*0.022)
		var offset=Vector2(gait*2.7,-absf(gait)*2.1)
		draw_set_transform_matrix(look*Transform2D(acc,p+offset))
		stamp(key,Vector2.ZERO,h,tint)
		draw_set_transform_matrix(look)
	elif attack>0 or in_motion:
		draw_set_transform_matrix(look*Transform2D(direction*(0.078*attack+0.027*sin(t*12)),p))
		stamp(key,Vector2.ZERO,h,tint,u.has("converted"))
		draw_set_transform_matrix(look)
	else:stamp(key,p,h,tint,u.has("converted"))
	if u.has("nemesis6"):
		var eye=p-Vector2(9,h*.75)
		draw_line(eye-Vector2(11,-4),eye+Vector2(12,-5),INK,3.1,true)
		draw_circle(eye,6,INK)
		diamond(eye,3.5,Color("#ff552e"))
	if u.has("kit6") and u.kit6>0:
		var pin=p-Vector2(0,h+25)
		for r in mini(4,u.kit6):
			var badge=pin+Vector2(8*(r-(mini(4,u.kit6)-1)*0.5),0)
			diamond(badge,3.8,GOLD)
	if u.has("elite") and u.veteran>0:
		var col=PURPLE if u.veteran>=10 else GOLD
		diamond(p-Vector2(0,h+7),4+mini(3,int(u.veteran/10.0)),col)
	if u.has("titan"):
		for j in 2:
			if b.plates[j]<=0:continue
			var shield_color=GOLD if j==0 else ICE
			var a=p+Vector2(h*(j*2-1)*0.41,-h*(0.37+0.07*j)+4*sin(t*3))
			glow(a,37,Color(shield_color,0.65))
			draw_arc(a,15,0,TAU,6,shield_color,2,true)
			diamond(a,7,shield_color)
	if b.safety>0 and !u.enemy:
		var a=p-Vector2(0,h*0.52)
		draw_arc(a,0.55*h,0,TAU,26,Color(0.67,0.91,1,0.57),2,true)
	if u.kind in [4,5,8] and !u.enemy:
		glow(p+Vector2(h*0.36,-h*0.83),24+attack*36,Color("#67fabcba") if u.kind==5 else Color("#be73ffd9"))
	if u.stun>0:
		if b.gaze>0 and u.enemy:
			draw_heart(p-Vector2(0,h+25+6*sin(4*t)),7.0)
		elif !u.hidden:stamp("ice",p+Vector2(0,5),h*0.49)
func draw_heart(p,r):
	var c=Color("#ff7990")
	draw_circle(p-Vector2(r*0.66,0),r,c,true,-1,true)
	draw_circle(p+Vector2(r*0.66,0),r,c,true,-1,true)
	draw_colored_polygon(PackedVector2Array([p+Vector2(-1.61*r,0.27*r),p+Vector2(1.61*r,0.27*r),p+Vector2(0,2.1*r)]),c)
func dog():
	if b.reverse6:return
	if b.away6>0 and b.last_stand<=0:
		stamp("shadow",Sim.HOME,98+11*sin(6.7*elapsed))
		return
	var p=b.theo
	if b.last_stand>0:
		var pulse=sin(elapsed*3.1)
		var rise=1-smoothstep(0.0,0.53,10-b.last_stand)
		var size=175+4*pulse-88*rise
		glow(p-Vector2(0,77),262+pulse*10,Color("#ffc649c0"))
		for j in 3:
			var r=fmod(elapsed*94+j*74,222.0)
			draw_set_transform_matrix(look*Transform2D(0,Vector2(1,.32),0,p))
			draw_arc(Vector2.ZERO,r,0,TAU,55,Color(1,.77,.39,1-r/222),5,true)
			draw_set_transform_matrix(look)
		stamp("dog4",p,size)
		if b.divine_used:_divine_sausage(p,size)
		var crown=p-Vector2(0,size+5+pulse*4)
		var rim=PackedVector2Array()
		for o in [Vector2(-26,5),Vector2(-36,-27),Vector2(-14,-10),Vector2(0,-39),Vector2(14,-10),Vector2(36,-27),Vector2(26,5)]:rim.append(crown+o)
		draw_colored_polygon(rim,GOLD)
		draw_polyline(rim,Color("#70421c"),3,true)
		diamond(crown-Vector2(0,11),7,Color("#cf2734"))
		for j in 12:
			var u=fmod(elapsed*0.55+j*.12,1.45)
			diamond(p+Vector2(sin(j*2.7+elapsed*.7)*108,-166*u),4*(1.46-u))
		return
	var idx=0
	if b.sleeping:idx=3
	elif b.gaze>0:idx=4
	elif dog_run>0:idx=[1,5,2,2][int(elapsed*11.0)%4]
	var h=[72,51,59,46,87,68][idx]
	glow(p,79,Color("#000000ed"),0.25)
	stamp("dog"+num(idx),p,h+1.4*sin(4*elapsed),Color.WHITE,dog_face and idx in [1,2,5])
	if idx==3:txt("z Z",p.x+14,p.y-55+sin(elapsed*3)*6,19,LINEN,true)
	if idx==4:
		glow(p-Vector2(0,36),95,Color("#ff6a8c67"))
		draw_heart(p+Vector2(0,-95),10)
func splinters(p,q,col,count,scale=1.0):
	if opts.detail==0:return
	for j in count:
		var dir=Vector2.from_angle(j*2.39)
		var pos=p+dir*(32+fmod(j*46.37,110))*q*scale+Vector2(0,(142*q*q-74*q)*scale)
		draw_circle(pos,1.2+(j%4)*scale,Color(col,1-q))
func effect(f):
	var a=f.e
	var p=a.pos
	var q=clampf(f.age/f.life,0,1)
	var alpha=minf(1,2.4-2.4*q)
	var white=Color(1,1,1,alpha)
	match a.type:
		"imperial6","rally6","line6","rush6","cleaver6":
			_stage_fx6(a,q,alpha)
		"tower_fall":
			# The top tips first. Once the tower strikes, ash disperses
			# across the keep, leaving the permanent wreck in the scene.
			var tip=minf(1,q*1.52)
			var fall=tip*tip
			var foot=p+Vector2(7*fall,23*fall)
			var turn=-1.42*fall+sin(25*q)*0.024*(1.0-fall)
			var visible_tower=1.0-smoothstep(0.61,0.93,q)
			draw_set_transform_matrix(look*Transform2D(turn,foot))
			stamp("watch" if a.level==1 else "watch2",Vector2.ZERO,210,Color(1.0,0.94,0.86,visible_tower))
			draw_set_transform_matrix(look)
			var trail=foot+Vector2(0,-153).rotated(turn)
			glow(trail,111,Color(1.0,0.51,0.19,visible_tower*0.68))
			stamp("smoke",trail,164,Color(1,1,1,alpha*0.81))
			splinters(trail,q,Color("#dc9863"),19)
			if q>0.58:
				var dust=(q-0.58)/0.42
				for j in 6:
					var v0=p+Vector2(-33*j,46+dust*33)
					glow(v0,113+dust*82,Color(0.69,0.56,0.43,0.65*(1.0-dust)),0.5)
				splinters(foot-Vector2(88,19),dust,Color("#a78865"),31)
		"bolt5":
			var from=p-Vector2(125,730)
			var origin=from
			glow(p,175,Color(ICE,alpha*0.8),0.38)
			if opts.detail>0:
				for j in 29:
					var v0=origin.lerp(p,(j+1)/29.0)+Vector2(19*sin(j*91.3)+12*cos(j*7.7),0)
					draw_line(from,v0,Color(0.23,0.62,1.0,alpha*0.47),10,true)
					draw_line(from,v0,Color(0.94,1.0,1.0,alpha),3.7,true)
					from=v0
			else:
				draw_line(from,p,Color(ICE,alpha),4,true)
			splinters(p,q,ICE,11)
		"plate":
			glow(p-Vector2(0,129),264,Color(ICE if a.index==1 else GOLD,alpha*0.76))
			splinters(p-Vector2(0,172),q,GOLD if a.index==0 else ICE,42,1.75)
		"avatar":
			var c=[GOLD,ICE,Color("#ff8132"),ICE,GREEN,PURPLE][a.index]
			var center=p-Vector2(0,69)
			glow(center,154,Color(c,alpha*0.6))
			draw_arc(center,45+q*80,0,TAU,64,Color(c,alpha),3,true)
			splinters(center,q,c,23)
			txt(Sim.AVATAR_SKILLS[a.index],p.x,p.y-160-39*q,24,Color(c,alpha),true,325,true)
		"combo":
			var c=[PURPLE,GREEN,Color("#ff4774"),ICE,Color("#a3eebe"),GOLD][a.index]
			var center=Vector2(800,299-54*q)
			glow(center,421,Color(c,alpha*0.43),0.31)
			txt(Sim.PAIRS[a.index],center.x,center.y+22,43,Color(c,alpha),true,694,true,7)
			if opts.detail>0:
				for k in 28:
					var d=Vector2.from_angle(k*2.4+q*1.1)
					var v=p+d*Vector2(269,113)*sqrt(q)
					draw_line(v,v+d*31,Color(c,alpha),3,true)
		"divine":
			glow(p-Vector2(0,184),475,Color(GOLD,alpha*0.89))
			for j in 4:
				draw_arc(p-Vector2(0,57),45+(255+98*j)*sqrt(q),0,TAU,76,Color(GOLD,alpha*0.64),5,true)
			splinters(p-Vector2(0,207),q,GOLD,53,2.1)
		"shot":
			var goal=a.target-Vector2(0,38)
			var start=p-Vector2(0,57)
			var high=216 if a.fx=="stone" else 93 if a.fx in ["arrow","bolt"] else 26
			var x=start.lerp(goal,q)-Vector2(0,4*q*(1-q)*high)
			var v=(goal-start-Vector2(0,4*(1-2*q)*high)).normalized()
			if a.fx in ["arrow","bolt","dagger"]:
				if a.fx=="arrow" and !a.enemy and (b.season6==1 or b.hazard6==2) and b.siege6:
					for k in 6:
						var fleck=x-v*(k*5.2+5.0)+Vector2(0,3*sin(24*elapsed+k))
						glow(fleck,15-1.6*k,Color(1,.31,.06,0.7-k*.1))
					draw_circle(x,3.1,Color("#ffdf88"))
				var c=Color("#ffc1b4") if a.enemy else LINEN
				draw_line(x-57*v,x,c,5 if a.fx!="arrow" else 2.4,true)
				draw_line(x-9*v,x,c,5.7,true)
			else:
				var c=Color("#ff792d") if a.enemy or a.fx=="stone" else Color("#ab6bff")
				for j in 7:glow(x-v*j*7,(47 if a.fx=="breath" else 26)-j*2,Color(c,1.0-j*0.13))
				draw_circle(x,14 if a.fx=="stone" else 6,Color("#392322") if a.fx=="stone" else LINEN)
		"ice","fire":
			var frost=a.type=="ice"
			var c=ICE if frost else Color("#ff862a")
			var r=(287 if frost else 185)*(0.4+0.6*sqrt(q))
			glow(p,r*1.6,Color(c,0.5*alpha),0.56)
			stamp("ice" if frost else "blast",p+Vector2(0,63),r,white)
			splinters(p,q,c,29,1.6)
		"portal","revive":
			var r=184*maxf(0.0,sin(PI*pow(q,0.65)))
			glow(p-Vector2(0,r*0.5),r,Color("#8130e78c"))
			stamp("shadow",p,r,white)
		"hit","wall","breach":
			if a.type=="hit":p.y-=48
			glow(p,32+25*q,Color(GOLD,alpha*0.7))
			splinters(p,q,Color("#b09a84") if a.type=="breach" else GOLD,54 if a.type=="breach" else 8,2.1 if a.type=="breach" else 0.51)
			if a.type=="breach":
				for j in 16:
					var v0=Vector2(185+23*j,-550-(j%5)*90)
					var stone=p-Vector2(45,99)+v0*q+Vector2(0,975*q*q)
					if stone.y>661:continue
					draw_set_transform_matrix(look*Transform2D(q*(13+j),stone))
					draw_rect(Rect2(-13,-7,26,14),Color("#886e54"))
					draw_rect(Rect2(-12,-7,23,4),Color("#d4b68a"))
				draw_set_transform_matrix(look)
			if a.type=="wall":txt("−"+num(a.d),p.x,p.y-56*q,26,Color(1,0.52,0.43,alpha),true)
		"slash":
			p.y-=53
			draw_arc(p,46,PI*(q-0.6),PI*q,16,Color(LINEN,alpha),5*(1-q)+1,true)
		"heal":glow(p-Vector2(0,38),79,Color(GREEN,alpha*0.61))
		"hero":
			if a.hero==2:
				for j in 68:
					var v=Vector2(q*1853+sin(j*3.43)*182,531+cos(j*18.31+8*q)*143)
					draw_line(v,v+Vector2.from_angle(j*2+9*q)*10,Color(1,0.82,0.90,alpha),4,true)
		"fall":
			var u=a.unit
			var key=sprite_key(u)
			var angle=(-1.0 if !u.enemy else 1.0)*minf(1,q*5)*1.47
			if key in ["u0","u1","m0"]:
				key+="d0" if q<0.11 else "d1"
				angle=0
			if opts.gore:
				glow(p,63,Color(0.38,0.02,0.04,alpha),0.32)
				splinters(p-Vector2(0,40),q,Color.DARK_RED,17)
			draw_set_transform_matrix(look*Transform2D(angle,p-Vector2(0,maxf(0,119-544*q) if u.air else 0)))
			stamp(key,Vector2.ZERO,height(u),Color(0.68,0.59,0.61,alpha*0.82))
			draw_set_transform_matrix(look)
		"text","coin":
			var text=a.get("msg","+2")
			txt(text,p.x,p.y-q*45-28,22,Color(GOLD if a.type=="coin" else LINEN,alpha),true)
		"gaze","horn":
			draw_arc(p,14+q*530,0,TAU,72,Color(Color("#ff8098") if a.type=="gaze" else GOLD,alpha*0.7),3,true)
func boss_arrival():
	if boss_t<=0.0:return
	var x=clampf(1.0-boss_t/2.1,0,1)
	var a=clampf(6.0*minf(1.0-x,x),0,1)
	glow(Vector2(1256,444),295,Color(1.0,0.19,0.05,0.68*a))
	stamp("shadow",Vector2(1270,557),340+37*sin(x*PI),Color(1.0,0.34,0.23,a))
	for j in 59:
		var xx=Vector2(1260+sin(j*3.812)*(102+145*x),554-fmod(j*23+640*x,322))
		draw_circle(xx,1+j%4,Color(1.0,0.62,0.19,a))

func field():
	camera_transform()
	bg()
	boss_arrival()
	if _march6>0 or _pipers6>0:_vanguard6()
	if _flash6>0:fade(Rect2(0,0,1600,520),Color(0.62,0.04,0.01,_flash6*0.24))
	for f in fx:
		if f.e.type=="fall":effect(f)
	if parade>0:
		for ix in 9:
			var xx=fmod((8-parade)*455+ix*136,3100)-1090
			if xx>187 and xx<1630:
				stamp("u2-"+num(int(elapsed*13+ix)%6),Vector2(xx,424-12*(ix%3)),77)
		for j in 230:
			var v=Vector2(fposmod((8-parade)*423+j*211.23,3200)-1430,410+fmod(j*437.8,78))
			if v.x>=170 and v.x<1670:
				stamp("ghoul",v,46+sin(elapsed*12+j)*3,Color("#bc9aefde"))
	for p in b.coins:stamp("coin",p,27+3*cos(elapsed*6+p.x))
	var group=b.units+b.enemies
	group.sort_custom(func(a,c):return a.pos.y<c.pos.y)
	for u in group:
		if !u.enemy and u.kind==3:continue
		_actor_shadow(u)
	for u in group:fighter(u)
	_fifth_avatar()
	dog()
	for f in fx:
		if f.e.type!="fall":effect(f)
	for u in group:
		if u.hidden:continue
		if u.has("titan"):
			_titan_crest(u)
			continue
		var p=at_unit(u)-Vector2(0,height(u)+12)
		var w=117 if u.boss else 55
		if u.hp<u.max_hp or u.boss or u.id in [b.focus,selected]:
			draw_rect(Rect2(p.x-w*0.5-2,p.y-2,w+4,10),INK)
			draw_rect(Rect2(p.x-w*0.5,p.y,w*u.hp/float(u.max_hp),6),Color("#ff583f") if u.enemy else GREEN)
		if u.has("visitor6"):txt(u.visitor6,p.x,p.y-25,18,GOLD,true,219,true)
		if u.id==selected and u.has("rank6"):
			txt(Sim.IMPERIAL6.LEVELS[u.rank6]+" "+u.name6,p.x,p.y-27,19,GOLD,true,279,true)
		if u.boss or u.id==b.focus:
			txt((u.name6 if u.has("nemesis6") else FOES[u.kind])+(" · "+num(u.stage+1) if u.boss and u.stage else ""),p.x,p.y-12,21,LINEN,true,218,true)
	if selected!=-1 and dragging!=-1:
		var dest=ground(cursor)
		draw_arc(dest,38,0,TAU,32,GOLD,3,true)
	if target>=0:
		var pick=ground(cursor)
		if pick.y<315 or pick.y>700:pick=Vector2(1080,554)
		pick.y=clampf(pick.y+35,458,670)
		var c=ICE if target==3 else Color("#ff8c43")
		draw_set_transform_matrix(look*Transform2D(0,Vector2(1,0.52),0,pick))
		var r=218 if target==3 else 176
		glow(Vector2.ZERO,r,Color(c,0.6))
		draw_arc(Vector2.ZERO,r,0,TAU,68,c,3,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	_line_status6()


# Dynamic effects use only the simulation clock, existing sound library and
# GPU canvas primitives. Low detail retains warnings but thins the crowds.
var _arrival6 = 0.0
var _march6 = 0.0
var _pipers6 = 0.0
var _strike6 = 0.0
var _flash6 = 0.0

func _field_cue6(e):
	match e.type:
		"rally6":
			sound.play("horn")
			if e.index==0:
				_march6=5.8
				shakes=12.0
				sound.play("heerbann" if ResourceLoader.exists("res://music/heerbann.ogg") else "bossintro")
			elif e.index==1:
				_pipers6=8.5
				sound.play("heerbann" if ResourceLoader.exists("res://music/heerbann.ogg") else "bossintro")
		"imperial6":
			sound.play(["portal","coin","puppy","bark","bark","bossintro"][e.index])
			if e.index==5:_flash6=2.3
		"line6":
			shakes=16.5
			_strike6=0.96
			sound.play("impact")
		"hazard6":
			if e.index==3:
				_strike6=1.6
				shakes=14.0
			sound.play(["horn","ice","fire","impact","portal","boss"][e.index])
		"pirate6":
			sound.play("impact")
			shakes=9.0
		"cleaver6":
			sound.play("sword")
		"boss":
			if b.butcher6:_arrival6=2.1

func _vanguard6():
	if _march6>0:
		# 15 columns, ten riders each. Offset their gait and row depth
		# to retain the appearance of an actual mounted charge.
		var age=5.8-_march6
		var forward=69.0+age*336.0
		var shade=smoothstep(0.0,0.65,_march6)
		for row in range(0,10,2 if opts.detail==0 else 1):
			for col in range(0,15,2 if opts.detail==0 else 1):
				var center=Vector2(forward-col*52-8*abs(5-row),406+row*7+sin(col*2.7)*3)
				if center.x<-57 or center.x>1664:continue
				if opts.detail>0 and col%3==0:
					glow(center+Vector2(-30,-6),66,Color(0.89,0.74,0.47,0.26*shade),0.38)
				stamp("u2-"+num(int(13.0*elapsed+row+4*col)%6),center,60+1.4*row,Color(1.0,0.95,0.9,shade))
				if col==0 and row in [2,6]:
					stamp("flag",center+Vector2(-7,-41),100,Color(1,1,1,shade))
	if _pipers6>0:
		var age=8.5-_pipers6
		var shade=smoothstep(0.0,0.7,_pipers6)
		var xx=73+423*smoothstep(0.0,2.4,age)
		for row in range(0,10,2 if opts.detail==0 else 1):
			for col in 10:
				var pos=Vector2(xx-col*29+row*4,403+row*5)
				var beat=sin(age*8.15+row*PI)
				stamp("u0-"+num(int(11*elapsed+col*1.6)%6),pos,49+row*0.55,Color(1.05,0.77,0.7,shade))
				if row<8:continue
				draw_line(pos+Vector2(7,-33),pos+Vector2(22,-51+2*beat),Color(GOLD,shade),2.3,true)
				if col%3==0:
					draw_circle(pos+Vector2(9,-21),8,Color(0.43,0.11,0.09,shade))
					draw_arc(pos+Vector2(9,-21),8,0,TAU,20,Color(GOLD,shade),1.5,true)
					draw_line(pos+Vector2(2,-40),pos+Vector2(9,-28+8*beat),Color(LINEN,shade),2.3,true)

func _terrain6():
	if !b.siege6:return
	var age=elapsed
	var wash=[Color("#d8ee9a12"),Color("#ffe49d17"),Color("#ee79351f"),Color("#a8ccf526")][b.season6]
	draw_rect(Rect2(0,0,1600,900),wash)
	if !b.blood and b.season6 in [0,2] and opts.detail>0:
		for j in 17*opts.detail:
			var p=Vector2(fposmod(j*137.55+age*57,1650)-25,fposmod(j*173.6+age*(43+j%29),770))
			var v=Vector2.from_angle(2.13*age+j*11.37)
			draw_line(p,p+v*(3+j%7),Color("#ffcfc9b2") if b.season6==0 else Color("#ff963ec4"),1.8+j%3,true)
	if b.season6==3:
		var trench=b.fort[3]
		draw_colored_polygon(PackedVector2Array([trench+Vector2(-68,4),trench+Vector2(82,-247),trench+Vector2(203,-247),trench+Vector2(69,4)]),Color("#96cae363"))
		for j in 9:
			var p=trench+Vector2(24+j*16.1-20*sin(j),-j*26.2)
			draw_line(p-Vector2(17,0),p+Vector2(23,1),Color("#dcebfaaa"),1.6,true)
	if b.layer6==0:
		var broken=1.0-float(b.front6)/maxi(1,b.front_max6)
		for i in 5:
			var pos=Vector2(483-31*i,467+52*i)
			if i==2:continue
			if broken>0.4 and i==1 or broken>0.7 and i==3:
				draw_set_transform_matrix(look*Transform2D(0.16,Vector2(1.0,0.39),0.0,pos))
				stamp("ruin",Vector2.ZERO,62)
				draw_set_transform_matrix(look)
			else:
				stamp("stakes",pos,50,Color("#d4c3a9"))
	elif b.layer6==2:
		for j in [0,2]:
			var pos=Vector2(199,Sim.Y[j])
			stamp("stakes",pos,68)
			stamp("stakes",pos+Vector2(45,28),58)
	elif b.layer6>=3:
		var pos=Vector2(137,550)
		stamp("ruin",pos,172)
		if b.layer6==4:
			glow(pos-Vector2(14,79),134,Color("#fdac6686"))
			stamp("rose",pos-Vector2(14,27),111)
			for j in 2:
				stamp("flag",pos+Vector2(j*109-75,0),147)
	if b.storm_t6<=0:return
	var force=minf(smoothstep(0,0.52,b.storm_t6),smoothstep(0,0.55,6.0-b.storm_t6))
	match b.hazard6:
		1:
			fade(Rect2(0,429,1600,301),Color(0.05,0.39,0.56,0.63*force),true)
			for j in (20+19*opts.detail):
				var start=Vector2(fposmod(313*age+j*217.3,1720)-110,468+fposmod(j*131.24,222))
				draw_line(start,start+Vector2(30+j%44,2.5*sin(7*age+j)),Color(0.68,0.93,1.0,0.52*force),2,true)
		2:
			for j in 10:
				var p=Vector2(590+j*115,421+14*cos(j*1.7))
				stamp("blast",p,123+33*sin(11*age+j),Color(1.0,0.5,0.23,0.66*force))
				if opts.detail>0:stamp("smoke",p,185+32*cos(3*age+j),Color(0.37,0.26,0.31,force*0.95))
		3:
			for j in 34:
				var p=Vector2(fposmod(j*233.4,1600),462+fposmod(j*83.7,204))
				glow(p-Vector2(13*sin(j+age),21*force),86,Color(0.7,0.51,0.31,0.48*force),0.48)
		4:
			draw_rect(Rect2(0,0,1600,900),Color(0.06,0.03,0.21,0.52*force))
			var point=Vector2(1146,221)
			glow(point,266,Color(1,0.49,0.24,force))
			draw_circle(point,71,Color(0.988,0.73,0.40,force),true,-1,true)
			draw_circle(point+Vector2(38*(b.storm_t6-3.0)*0.45,0),67,Color(0.05,0.04,0.105,force),true,-1,true)
		5:
			for j in 3:
				var p=Vector2(1124+191*j,Sim.Y[j])
				stamp("shadow",p,217+22*cos(3*age+j),Color(1.0,0.38,0.29,force*0.78))

func _line_status6():
	if !b.siege6 or b.phase!="fight":return
	if b.gaze>0 or b.last_stand>0 or boss_t>0 or cap_t>0:return
	var broken=b.layer6>=2
	var hue=Color("#ef926c") if broken else GOLD
	var top=Rect2(521,130,558,58)
	frame(top,Color("#120f18ed"),Color("#9a5c46") if broken else LINE,9,1,3)
	var title=Sim.LAYERS6[b.layer6]
	txt(title,539,159,22,LINEN,false,167,true)
	txt("%d / %d"%[b.front6,b.front_max6],706,158,17,hue,false,121)
	var tag=Sim.SEASONS6[b.season6]
	if b.hazard6:tag+=" · "+Sim.STORMS6[b.hazard6]
	if b.sea6:tag="Piraten · Breitseite"
	if b.reverse6:tag="Belagerung · "+str(maxi(0,ceili(90.0-b.t)))+" s"
	if b.away6>0:tag="Bei Frauchen · "+num(ceili(b.away6))+" s"
	elif b.wave6>0:tag="Pssst! Theo schläft."
	txt(tag,945,158,18,ICE if b.storm_t6>0 else MUTE,true,229)
	var fill=clampf(float(b.front6)/maxi(1,b.front_max6),0.0,1.0)
	for j in 5:
		var rect=Rect2(539+j*105,169,100,6)
		draw_rect(rect,Color("#453b3a") if j<b.layer6 else Color("#70604a"))
		if j==b.layer6:
			draw_rect(Rect2(rect.position,Vector2(100*fill,6)),hue)
		elif j>b.layer6:draw_rect(rect,Color("#98734e"))

func _stage_fx6(e,q,alpha):
	var pos=e.pos
	match e.type:
		"line6":
			for j in 12:
				var point=pos+Vector2(34*sin(19*j),21*cos(j*4.12))
				var fall=smoothstep(0.0,0.6,q)
				var end=point+Vector2((24+7*j)*sin(2.9*j),54*cos(4.7*j))*fall-Vector2(0,89*sin(PI*fall))
				draw_set_transform_matrix(look*Transform2D(fall*5*(1+j%3),end))
				draw_rect(Rect2(-8,-5,16,10),Color(0.41,0.28,0.16,alpha))
				draw_rect(Rect2(-8,-5,16,2),Color(0.92,0.77,0.57,alpha))
				draw_set_transform_matrix(look)
			glow(pos-Vector2(0,50),213*q,Color(0.74,0.53,0.41,0.58*alpha),0.65)
		"cleaver6":
			var point=(pos-Vector2(111,157)).lerp(e.target,q)-Vector2(0,336*q*(1-q))
			glow(point,81,Color(1.0,0.37,0.09,0.5*alpha))
			draw_set_transform_matrix(look*Transform2D(-q*TAU*1.5,point))
			draw_line(Vector2(-28,0),Vector2(21,0),Color(GOLD,alpha),6,true)
			draw_rect(Rect2(3,0,29,25),Color(0.47,0.31,0.28,alpha))
			draw_rect(Rect2(3,21,29,5),Color(1.0,0.6,0.24,alpha))
			draw_set_transform_matrix(look)
		"rush6":
			var end=pos.lerp(e.target,minf(1,q*2))
			draw_line(pos,end,Color(1.0,0.69,0.29,alpha*0.5),12,true)
			draw_line(pos,end,Color(1.0,0.94,0.78,alpha),2,true)
			stamp("dog2",end,64,Color(1.0,0.94,0.74,alpha))
		"rally6","imperial6":
			var imperial=e.type=="imperial6"
			var c=Color("#efc477") if imperial else Color("#ee9176")
			var name6=Sim.POWERS6[e.index] if imperial else Sim.RALLIES6[e.index]
			var center=Vector2(799,298-42*q)
			glow(center,428,Color(c,0.37*alpha),0.27)
			txt(name6,center.x,center.y+12,39,Color(c,alpha),true,698,true,7)
			if imperial:
				var base=pos-Vector2(0,25)
				for k in 3:
					draw_arc(base,21+q*140+k*19,0,TAU,42,Color(c,0.72*alpha),2.7,true)
			elif e.index==0 and opts.detail>0:
				var bounds=Rect2(499,center.y+23,600,111)
				cover("cavalry6",bounds,Color(1,1,1,0.89*alpha))
				draw_rect(bounds,Color(c,alpha),false,1.5)


func _fleet6():
	# Shoreline and two ships cresting waves behind the playing area.
	fade(Rect2(386,328,1214,187),Color("#16374eef"),true)
	for i in 45+25*opts.detail:
		var sz=17+sin(i*11.37+elapsed*2.7)*11
		var point=Vector2(411+fposmod(i*84.2+elapsed*77,1200),384+fmod(i*172.76,119))
		draw_line(point,point+Vector2(sz,-1),Color("#cae5fe64"),1.8,true)
	for j in 2:
		var pos=Vector2(997+343*j-11*sin(0.52*elapsed),397+27*j+6*sin(2.4*elapsed+j))
		var size6=0.58 if j==0 else 1.0
		draw_set_transform_matrix(look*Transform2D(0.049*sin(elapsed*1.7+j),Vector2(size6,size6),0.0,pos))
		var mast=Color("#342534")
		var metal=Color("#936347")
		var hull=PackedVector2Array([Vector2(-164,-64),Vector2(-85,-43),Vector2(68,-43),Vector2(119,-80),Vector2(138,-61),Vector2(108,5),Vector2(-108,4)])
		draw_colored_polygon(hull,mast)
		draw_polyline(hull,metal,4,true)
		draw_line(Vector2(-126,-43),Vector2(128,-43),GOLD,3,true)
		for k in 6:
			var hole=Vector2(-87+34*k,-25)
			draw_rect(Rect2(hole-Vector2(8,7),Vector2(16,14)),Color("#170f1c"))
			glow(hole,14,Color("#ffac54b2"))
		for k in 2:
			var h=170-43*k
			var x=69-113*k
			draw_line(Vector2(x,-42),Vector2(x,-h-36),mast,8,true)
			var belly=17+6*sin(elapsed*4.4+k)
			var sail=PackedVector2Array([Vector2(x-43,-h),Vector2(x+35,-h),Vector2(x+25,-h*0.68),Vector2(x+37,-61),Vector2(x-46,-67),Vector2(x-50-belly,-h*0.7)])
			draw_colored_polygon(sail,Color("#6f1c2b") if k==0 else Color("#211b29"))
			draw_polyline(sail,Color("#ba8056"),2,true)
			draw_line(Vector2(x-51,-h),Vector2(x+41,-h),mast,4,true)
			if k==0:stamp("skull",Vector2(x-9,-84),53)
		draw_set_transform_matrix(look)
		glow(pos+Vector2(0,8),144*size6,Color("#d4e4ea8e"),0.08)

