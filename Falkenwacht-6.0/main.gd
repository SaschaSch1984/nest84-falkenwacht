extends "res://ui/pages.gd"
const SNAP_FIELDS=["wave","blood","phase","t","wall","wall_max","keep","keep_max","gold","kills","remaining","total","units","enemies","theo","sleeping","gaze","cool","focus","gate","formation","reserve","coins","burning","hero","level","heroic","horn","max_units","last_stand","theo_saved","fort","titan","plates","plate_max","plate_target","titan_damage","titan_hp","titan_max","climate","night","combo","combo_used","divine","divine_used","talents","safety","avatar_cd","avatar_art","siege6","butcher6","reverse6","season6","hazard6","dog6","roses6","dog_cd6","rally_cd6","layer6","essence6","nemesis6","front6","front_max6","storm_t6","away6","wave6"]
var send_time=0.0
var network_prev=""
var prev_probe=false
var dragged=false
var swipe=false
var point_start=Vector2.ZERO
var camera_start=Vector2.ZERO
var rmb=false
var result_time=0.0
var pet_t=0.0
var sleep_delay=0.0
var is_up=false
var editing=""
var pressed_p=Vector2.ZERO
var tooltiptext=""
var drawn_once=false
func _ready():
	brushes()
	sound=preload("res://game/audio.gd").new()
	coop=preload("res://game/coop.gd").new()
	transfer=preload("res://game/transfer.gd").new()
	add_child(sound)
	add_child(coop)
	add_child(transfer)
	coop.command.connect(_coop_order)
	coop.frame.connect(_coop_frame)
	transfer.imported.connect(_take_save)
	transfer.closed.connect(func():cursor=Vector2(-50,-50))
	invitation=LineEdit.new()
	add_child(invitation)
	invitation.placeholder_text="192.168.1.23#123456"
	invitation.add_theme_font_override("font",SANS)
	invitation.add_theme_font_size_override("font_size",28)
	invitation.position=Vector2(743,481)
	invitation.size=Vector2(637,66)
	invitation.alignment=HORIZONTAL_ALIGNMENT_CENTER
	invitation.max_length=65
	invitation.visible=false
	init_game()
	sound.config(opts)
	Engine.max_fps=[30,50,60][opts.detail]
	if d.complete:page="won"
	is_up=true
	queue_redraw()

func _take_save(data):
	if visiting:return
	var value=validate(data)
	if !value:
		toast("Ungültiger Spielstand")
		return
	# Keep all already issued campaign receipts when replacing a slot with an older save.
	var known=slot_data[slot-1].get("promo_ids",[])
	if value.has("promo_ids"):
		for marker in known:
			if marker not in value.promo_ids:value.promo_ids.append(marker)
		if value.promo_ids.size()>2048:
			toast("Zu viele Promo-Belege für diesen Platz.")
			return
	d=value
	reset_field()
	save_now()
	clear_art()
	page="won" if d.complete else "profile"
	toast("Spielstand übernommen")

func _coop_order(action,i,p):
	if coop.role!="host" or b.phase!="fight" or page!="":return
	issue(action,i,p)
func send_world():
	var snap={}
	for k in SNAP_FIELDS:snap[k]=b.get(k)
	coop.send_frame({"sim":snap,"pause":!page.is_empty() or paused,"state":d,"fx":guestfx,"speed":speed})
	guestfx=[]
func _coop_frame(packet):
	if coop.role!="guest":return
	if !packet.has_all(["sim","state","pause","fx","speed"]) or !(packet.sim is Dictionary) or !packet.sim.has_all(SNAP_FIELDS):return
	var profile=validate(packet.state)
	if profile.is_empty():return
	if !visiting:
		visiting=true
		b=Sim.new()
		page=""
		paused=false
		clear_art()
		toast("Gemeinsame Wacht · Du bist als Gast dabei")
	if b.wave!=packet.sim.wave:clear_art()
	if b.phase!="fight" and packet.sim.phase=="fight" and packet.sim.blood:sound.play("bloodmoon")
	d=profile
	for k in SNAP_FIELDS:b.set(k,packet.sim[k])
	host_wait=packet.pause
	speed=packet.speed
	handle_fx(packet.fx)
func return_home():
	if visiting:
		visiting=false
		host_wait=false
		speed=1
		choose_slot(slot)
		clear_art()
		paused=false
		page="won" if d.complete else ""
		toast("Zurück bei deinem eigenen Spielstand")
func session():
	if visiting and coop.role!="guest":return_home()
	if network_prev!=coop.role:
		if coop.role=="":guestfx.clear()
		network_prev=coop.role
	if prev_probe!=coop.ready_peer:
		if coop.role=="host" and coop.ready_peer:toast("Mitspieler verbunden")
		prev_probe=coop.ready_peer
func show_page(p):
	if p in TABS or p in ["profile","map","recruit"]:
		if visiting:
			toast("Die Stadt verwaltet der Gastgeber.")
			return
		if b.phase=="fight" and p!="recruit":
			toast("Zwischen den Wellen verfügbar.")
			return
	if p=="help":help_index=0
	if p=="map":region=zone()
	if p=="heroes":_hero_preview=-1
	if p=="recruit" and b.phase!="fight":return
	if p=="coop" and b.phase=="fight" and !coop.role:
		toast("Neue Koop-Partien starten in der Vorbereitung.")
		return
	if page=="pause" and p!="pause":old_page="pause"
	elif p=="confirm":old_page=page
	elif p!=old_page:old_page=""
	page=p
	target=-1
	selected=-1
	notice_t=0
	hold=""
func close_page():
	if page in ["lost","won","victory"]:return
	if transfer.active:
		transfer.close()
		return
	if page=="confirm":page=old_page
	elif page=="help" and old_page=="pause":page="pause"
	else:page=""
	old_page=""
	cursor=Vector2(-1,-1)
	selected=-1
	hold=""
	target=-1
func back():
	if transfer.active:transfer.close()
	elif page:close_page()
	elif target!=-1 or selected!=-1:
		target=-1
		selected=-1
	elif paused:paused=false
	else:show_page("pause")
func request_confirm(msg):
	confirm=msg
	show_page("confirm")
func fresh():
	selected=-1
	target=-1
	paused=false
	speed=1
	hold=""
	old_page=""
	reset_field()
	clear_art()
	page="won" if d.complete else ""
	notice_t=0
func next_wave():
	if d.complete:
		d.complete=false
		d.endless=true
		d.map=-1
	fresh()
	save_now()
func start_battle():
	if visiting:
		toast("Der Gastgeber gibt das Startsignal.")
		return
	if b.phase!="prep":return
	save_now()
	selected=-1
	target=-1
	initial_men=b.roster()
	b.start()
	sound.play("horn")
	if b.blood:sound.play("bloodmoon")
	if b.blood:toast("Blutmond · Mutanten greifen von den Flanken an!",3.0)
	handle_fx(b.events)
	b.events.clear()
func issue(op,i=0,p=Vector2.ZERO):
	if visiting:
		if b.phase!="fight" or op=="buy":toast("Der Gastgeber bereitet die Truppen vor.")
		elif host_wait:toast("Der Gastgeber hat pausiert.")
		else:coop.send_order(op,i,p)
		return
	var error=b.order(op,i,p)
	if error:
		toast(error)
		return
	if op=="buy":sound.play("coin")
	if op=="form":
		toast("Formation · "+FORM[i])
		page=""
	if op=="gate":toast("Tor geöffnet   ·   6 s" if b.gate else "Tor geschlossen")
	if op=="reserve":toast("Reserve im Anmarsch · Tor offen")
	if b.phase=="prep":save_now()
	if b.events:
		handle_fx(b.events)
		b.events.clear()
func trigger(index):
	if b.phase!="fight":return
	selected=-1
	if index in [2,3] and b.cool[index]<=0.0:
		target=-1 if target==index else index
	else:
		target=-1
		issue("power",index)
func apply_zoom(factor,p=Vector2(800,450)):
	var at=ground(p)
	zoom=clampf(zoom*factor,1.0,2.4)
	camera=at-(p-Vector2(800,450))/zoom
func action(id):
	if !id:return
	sound.play("click")
	if visiting and id.begins_with("ch/"):return
	if champion_click(id):return
	var a=id.get_slice(":",0)
	var v=id.get_slice(":",1)
	var i=int(v) if v.is_valid_int() else 0
	match a:
		"close":close_page()
		"page":show_page(v)
		"option":
			if v=="detail":
				opts.detail=(opts.detail+1)%3
				Engine.max_fps=[30,50,60][opts.detail]
			else:opts[v]=!opts[v]
			sound.config(opts)
			save_opts()
		"pause":show_page("pause")
		"tactical":
			if visiting:toast("Nur der Gastgeber kann pausieren.")
			else:
				paused=!paused
				target=-1
		"start":start_battle()
		"buy":issue("buy",i)
		"speed":
			if visiting:toast("Das Tempo legt der Gastgeber fest.")
			else:speed=2 if speed==1 else 1
		"form":issue("form",i)
		"gate","reserve":issue(a)
		"power":trigger(i)
		"cancel":
			target=-1
			selected=-1
		"pet":
			pet_t=1.6
			sound.play("bark")
			toast("Theo genießt die Streicheleinheit.")
		"help":help_index=i
		"zoom":apply_zoom([1.25,0.8,0.1][i])
		"region":region=i
		"travel":
			if d.endless:
				d.map=region
				fresh()
				save_now()
			elif region==zone():close_page()
			else:toast("Die Kampagne folgt dem Weg der schwarzen Rosen.")
		"building":card_idx=i
		"tech","build","study","promote","repair":
			if !visiting and b.phase=="prep":toast(purchase(a,i),1.2)
		"slot":
			if !visiting:
				choose_slot(i)
				fresh()
				toast("Spielstand "+num(i)+" geladen")
		"transfer":
			if !visiting:transfer.open(d,slot,validate)
		"reset":request_confirm("endless" if i else "campaign")
		"retryask":
			if !visiting:request_confirm("retry")
		"exitask":request_confirm("exit")
		"accept":
			if confirm=="exit":get_tree().quit()
			elif !visiting:
				if confirm!="retry":
					var v0=d
					d=blank_profile(confirm=="endless")
					for key in ["level","hero","earned","research","gems","best","kills","gazes","gear","skill","bag","quest","blueprints","unlocked","attuned","fort","medals4","prestige","prestige_ready","promo_ids","last_find","walks","finds","gift_theo_2021","realm","empire"]:
						if v0.has(key):d[key]=v0[key]
				fresh()
				save_now()
		"retry":fresh()
		"next":next_wave()
		"full":
			var mode=DisplayServer.window_get_mode()
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if mode==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		"host":
			var err=coop.host()
			if err:toast(err)
		"join":
			var err=coop.join(invitation.text)
			if err:toast(err)
		"copyroom":
			DisplayServer.clipboard_set(coop.invitation)
			toast("Einladung kopiert")
		"disconnect":
			coop.stop()
			return_home()
func tap_world(point):
	if page or b.phase not in ["prep","fight"]:return
	var p=ground(point)
	var foe=find_unit(b.enemies,p)
	if target>=0:
		var goal=foe.pos if foe else Vector2(clampf(p.x,0,1600),clampf(p.y+45,458,670))
		issue("power",target,goal)
		target=-1
		return
	if selected>=0:
		issue("move",selected,p)
		selected=-1
		return
	if foe:
		if b.phase=="fight":issue("focus",foe.id)
		else:toast("%s   ·   %d Leben   ·   %d Schaden"%[Sim.TITANS[b.titan] if foe.get("titan",-1)>=0 else FOES[foe.kind],foe.max_hp,foe.dmg])
	elif b.theo.distance_to(p+Vector2(0,29))<44:
		if b.phase=="prep":show_page("theo")
		else:trigger(0)
	else:
		var ally=find_unit(b.units,p)
		if ally:
			if ally.kind==3:toast("Schütze · "+num(ally.dmg)+" Schaden")
			else:selected=ally.id
func _input(e):
	if !is_up:return
	if transfer.active:
		if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:transfer.close()
		return
	if invitation.visible and e is InputEventMouseButton and invitation.get_rect().has_point(e.position):return
	if e is InputEventKey and e.pressed and !e.echo:
		if e.keycode==KEY_ESCAPE:back()
		elif page=="coop" and e.keycode==KEY_ENTER and invitation.visible:action("join")
		elif !page:
			match e.keycode:
				KEY_SPACE:
					if b.phase=="prep":start_battle()
					elif b.phase=="fight":action("tactical")
				KEY_T:trigger(0)
				KEY_E:trigger(1)
				KEY_Q:trigger(2)
				KEY_W:trigger(3)
				KEY_P:show_page("pause")
				KEY_F11:action("full")
				_:
					if e.keycode>=KEY_1 and e.keycode<=KEY_7:issue("buy",e.keycode-KEY_1)
		return
	if b.phase in ["win","loss"] and !page and !visiting:return
	if e is InputEventMouseMotion:
		cursor=e.position
		if swipe and point_start.distance_to(cursor)>12:
			dragged=true
			if dragging>=0:selected=dragging
			elif zoom>1:camera=camera_start-(cursor-point_start)/zoom
	if !(e is InputEventMouseButton):return
	cursor=e.position
	if !page and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
		apply_zoom(1.15 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 0.87,cursor)
		return
	if e.button_index==MOUSE_BUTTON_RIGHT and e.pressed:
		back()
		return
	if e.button_index!=MOUSE_BUTTON_LEFT:return
	if e.pressed:
		hold=find_hit(cursor)
		swipe=!page and !hold
		point_start=cursor
		dragged=false
		dragging=-1
		camera_start=camera
		if swipe and target<0:
			var ally=find_unit(b.units,ground(cursor))
			if ally and ally.kind!=3:dragging=ally.id
	else:
		var id=hold
		hold=""
		if id!="" and id==find_hit(cursor):action(id)
		elif swipe and dragged and dragging>=0:
			issue("move",dragging,ground(cursor))
			selected=-1
		elif swipe and !dragged:tap_world(cursor)
		dragging=-1
		swipe=false
func _notification(what):
	if !is_up:return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:back()
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		if !page and b.phase=="fight" and !visiting and !coop.ready_peer:paused=true
func _process(real):
	if !is_up:return
	real=minf(real,0.16)
	tm+=real
	notice_t=maxf(0,notice_t-real)
	pet_t=maxf(0,pet_t-real)
	session()
	invitation.visible=page=="coop" and coop.role==""
	if !visiting and !page and !paused:
		var dt=real*(speed if b.phase=="fight" else 1.0)*(0.26 if target>=0 or noise>0 else 1.0)
		tick_effects(dt,real)
		if b.phase in ["prep","fight"]:
			b.step(dt)
			handle_fx(b.events)
			b.events.clear()
			if b.phase in ["win","loss"]:
				target=-1
				selected=-1
		else:
			end_delay-=real
			if end_delay<=0:
				if b.phase=="win":
					reward()
					page="won" if d.complete else "victory"
				else:page="lost"
	elif visiting and !host_wait:tick_effects(real*speed,real)
	if coop.role=="host" and coop.ready_peer:
		send_time-=real
		if send_time<=0:
			send_time=0.085
			send_world()
	sound.mood(b.phase=="fight" and !paused and !page)
	queue_redraw()
func _draw():
	if !is_up:return
	clickareas.clear()
	field()
	hud()
	if page:overlay()
	if page=="theo" and pet_t>0:
		for j in 9:draw_heart(Vector2(299+sin(j*3.1+tm*2)*111+23*j,481-fmod((1.6-pet_t)*199+j*57,300)),8+j%5)
	notice()

