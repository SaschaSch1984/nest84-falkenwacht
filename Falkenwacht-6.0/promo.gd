extends "res://main.gd"
## Standard gift offline. In the web edition the same dialog accepts NEST84 promos.
const GIFT_GOLD := 5000
const GIFT_GEMS := 50
const THEO_GIFT := "gift_theo_2021"
var gift_layer: CanvasLayer
var gift_card: Panel
var gift_entry: LineEdit
var gift_hint: Label
var gift_showing := false
var gift_slot := 0
var gift_gold := 5000
var gift_crystals := 50
var web_callback
var web_checking=false
var web_slot=-1

func receipt(info):
	if !(info is Dictionary) or !is_same(info.get("ok"),true):return "wrong"
	var marker=info.get("id","")
	var gold=info.get("gold")
	var gems=info.get("gems")
	if !(marker is String) or marker.length()!=32 or !marker.is_valid_hex_number(false):return "wrong"
	if !checked(gold,0) or !checked(gems,0) or gold<0 or gems<0 or gold>1000000 or gems>10000 or gold+gems<1:return "wrong"
	if marker in d.promo_ids:return "used"
	if b.gold>100000000-gold or d.gems>100000000-gems or d.promo_ids.size()>=2048:return "limit"
	var data=d.duplicate(true)
	data.promo_ids.append(marker)
	data.gold=b.gold+int(gold)
	data.gems+=int(gems)
	data.wall=b.wall
	data.men=b.roster()
	data.form=b.formation
	if !write_disk(slpath(slot),data):return "save"
	d=data
	b.gold=d.gold
	slot_data[slot-1]=d.duplicate(true)
	gift_gold=int(gold)
	gift_crystals=int(gems)
	return "ok"

func web_answer(args):
	if !web_checking:return
	web_checking=false
	if !gift_showing or gift_slot!=slot or web_slot!=slot or !can_gift() or !is_instance_valid(gift_entry):return
	var info=JSON.parse_string(str(args[0])) if args.size() else {}
	if info is Dictionary and info.get("error") is String:
		gift_hint.text=info.error.left(95)
		gift_hint.add_theme_color_override("font_color",Color("ffb29c"))
		return
	gift_result(receipt(info))

func validate(x):
	var value = super.validate(x)
	# Saves made before this update don't contain the optional marker.
	if not value.is_empty() and is_same(x.get(THEO_GIFT, false),true):
		value[THEO_GIFT] = true
	return value

func save_now():
	# Starting a new run retains research and crystals in the same slot.
	if slot_data[slot-1].get(THEO_GIFT, false):
		d[THEO_GIFT] = true
	super.save_now()

func can_gift():
	return is_up and page == "pause" and b.phase == "prep" and not get("visiting") and not transfer.active

func settings():
	super.settings()
	if can_gift():
		button(Rect2(672,704,760,68),"promo","Promo-Code",2,"theo",26)

func action(id):
	if id == "promo":
		if can_gift() and not gift_showing:
			sound.play("click")
			gift_slot = slot
			gift_showing = true
			hold = ""
			swipe = false
			_show_gift(false)
		return
	super.action(id)

func try_gift(code: String):
	if not gift_showing or gift_slot != slot or not can_gift():return "locked"
	if code.strip_edges().to_lower() != "theo2021":return "wrong"
	if d.get(THEO_GIFT,false) or slot_data[slot-1].get(THEO_GIFT,false):return "used"
	if b.gold > 100000000 - GIFT_GOLD or d.gems > 100000000 - GIFT_GEMS:return "limit"
	# Write both balances and the receipt in one operation before updating the HUD.
	var reward = d.duplicate(true)
	reward[THEO_GIFT] = true
	reward.gold = b.gold + GIFT_GOLD
	reward.gems += GIFT_GEMS
	reward.wall = b.wall
	reward.men = b.roster()
	reward.form = b.formation
	if not write_disk(slpath(slot),reward):return "save"
	d = reward
	b.gold = d.gold
	slot_data[slot-1] = d.duplicate(true)
	return "ok"

func _gift_submit(_text=""):
	if not gift_showing or not is_instance_valid(gift_entry):return
	if web_checking:return
	gift_gold=GIFT_GOLD
	gift_crystals=GIFT_GEMS
	var result = try_gift(gift_entry.text)
	if result=="wrong" and OS.has_feature("web") and !gift_entry.text.strip_edges().is_empty():
		var adapter=JavaScriptBridge.get_interface("RosenCodes")
		if adapter:
			if web_callback==null:web_callback=JavaScriptBridge.create_callback(web_answer)
			web_slot=slot
			web_checking=true
			gift_hint.text="Theo prüft den Code …"
			adapter.submit(gift_entry.text,"rose"+str(slot),web_callback)
			return
	gift_result(result)

func gift_result(result):
	if result=="ok":
		if result=="ok":sound.play("coin")
		_show_gift(result=="ok")
		return
	var errors = {"used":"Auf diesem Platz schon eingelöst.","save":"Speichern fehlgeschlagen. Bitte erneut versuchen.","locked":"Öffne das Fenster in der Vorbereitung.","limit":"Die Schatzkammer ist voll.","wrong":"Dieser Code ist ungültig. Versuch es noch einmal."}
	gift_hint.text = "Gib zuerst deinen Promo-Code ein." if gift_entry.text.strip_edges().is_empty() else errors[result]
	gift_hint.add_theme_color_override("font_color",Color("ffb29c"))
	gift_entry.grab_focus()
	gift_entry.select_all()

func _gift_image(key, x, y, w, h):
	var icon = TextureRect.new()
	icon.texture = img(key)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	transfer._place(gift_card,icon,x,y,w,h)

func _clear_gift():
	if is_instance_valid(gift_entry):
		gift_entry.release_focus()
		if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD):DisplayServer.virtual_keyboard_hide()
	gift_entry = null
	if is_instance_valid(gift_layer):
		gift_layer.hide()
		gift_layer.queue_free()
	gift_layer = null

func _close_gift(resume=false):
	_clear_gift()
	gift_showing = false
	hold = ""
	cursor = Vector2(-60,-60)
	if resume and page=="pause":close_page()

func _show_gift(just_redeemed):
	_clear_gift()
	gift_layer = CanvasLayer.new()
	gift_layer.layer = 119
	add_child(gift_layer)
	var dim = ColorRect.new()
	dim.color = Color("04050cd9")
	transfer._place(gift_layer,dim,0,0,1600,900)
	gift_card = Panel.new()
	var bg = transfer._skin(Color("171420"),GOLD,16)
	bg.shadow_color = Color("09040fc4")
	bg.shadow_size = 27
	gift_card.add_theme_stylebox_override("panel",bg)
	transfer._place(dim,gift_card,221,222,1158,456)
	_gift_image("theo",23,23,410,410)
	transfer._label(gift_card,"SCHWARZE ROSEN     ·     PLATZ "+str(slot),469,34,548,39,20,GOLD)
	transfer._label(gift_card,"Promo-Code",467,72,640,72,48,LINEN,true)
	transfer._button(gift_card,"×",1053,29,70,64,_close_gift)
	if just_redeemed or (d.get(THEO_GIFT,false) and !OS.has_feature("web")):
		var message = "Theo hat den Schatz gefunden!" if just_redeemed else "Auf diesem Platz schon eingelöst."
		transfer._label(gift_card,message,469,151,648,52,28,Color("afeac1"))
		_gift_image("gold",467,210,75,72)
		_gift_image("gem",801,210,71,72)
		transfer._label(gift_card,("+"+("5.000" if gift_gold==5000 else num(gift_gold))+" Gold"),557,211,243,70,31,GOLD,true)
		transfer._label(gift_card,("+"+num(gift_crystals)+" Kristalle"),884,211,254,70,31,Color("e0bcff"),true)
		transfer._label(gift_card,"%d Gold   ·   %d Kristalle insgesamt" % [b.gold,d.gems],470,283,662,47,23,LINEN)
		transfer._button(gift_card,"Weiterspielen",469,344,646,78,_close_gift.bind(true),true)
	else:
		gift_entry = LineEdit.new()
		gift_entry.placeholder_text = "Code eingeben"
		gift_entry.max_length = 48
		gift_entry.clear_button_enabled = true
		gift_entry.virtual_keyboard_enabled = true
		transfer._input_style(gift_entry)
		gift_entry.add_theme_font_size_override("font_size",32)
		transfer._place(gift_card,gift_entry,469,165,646,81)
		gift_hint = transfer._label(gift_card,"Einmal pro Spielstand einlösbar.",469,250,650,81,23,MUTE)
		gift_entry.text_submitted.connect(_gift_submit)
		transfer._button(gift_card,"Zurück",469,344,247,78,_close_gift)
		transfer._button(gift_card,"Einlösen",736,344,379,78,_gift_submit,true)
		if not OS.has_feature("mobile"):gift_entry.grab_focus()

func _input(e):
	if gift_showing:
		if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
			_close_gift()
			get_viewport().set_input_as_handled()
		return
	super._input(e)

func back():
	if gift_showing:_close_gift()
	else:super.back()

func _process(real):
	super._process(real)
	if gift_showing:
		if not can_gift() or gift_slot != slot:
			_close_gift()
			return
		var kb = DisplayServer.virtual_keyboard_get_height() if DisplayServer.has_feature(DisplayServer.FEATURE_VIRTUAL_KEYBOARD) else 0
		var free = 900.0 - 900.0 * maxf(0,kb) / maxf(1,get_window().size.y)
		gift_card.position.y = roundf(maxf(6.0,(free-456)*0.5))

