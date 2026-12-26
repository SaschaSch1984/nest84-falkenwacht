extends Node
## Optional manual transfer of a single validated profile. No automatic network
## access, disk writes or account storage. Credentials exist only in the open form.

signal imported(data: Dictionary)
signal closed()

const LORA = preload("res://art/lora.ttf")
const INTER = preload("res://art/inter.ttf")
const CREST = preload("res://art/icon192.png")
const MAX_JSON := 180000
const MAX_TEXT := 245000
const GOLD := Color("ebc179")
const CREAM := Color("fff1d2")
const MUTED := Color("c2b9ae")
const MESSAGE := Color("a6e2ca")
const FAIL := Color("ffac98")
const DARK := Color("141622")
const INK := Color("0d0e17")
const BORDER := Color("69533e")
const W := 1160
const SIDE := 50
const BODY := W - SIDE * 2

var active: bool = false
var _layer: CanvasLayer
var _modal: Panel
var _notice: Label
var _tabs: Array = []
var _views: Array = []
var _page := 0
var _slot := 1
var _validate := Callable()
var _local: Dictionary
var _pending: Dictionary
var _out: TextEdit
var _inbox: TextEdit
var _url: LineEdit
var _user: LineEdit
var _pass: LineEdit
var _question: Label
var _detail: Label
var _confirm: Button
var _http: HTTPRequest
var _busy := false
var _to_cloud := false
var _cloud_buttons := []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_process(false)

func _exit_tree() -> void:
	if active:
		_clear()

func _skin(bg: Color, edge: Color, radius: int = 9, border: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(border)
	s.set_corner_radius_all(radius)
	return s

func _place(parent: Node, c: Control, x: int, y: int, w: int, h: int) -> void:
	parent.add_child(c)
	c.position = Vector2(x, y)
	c.size = Vector2(w, h)

func _label(parent: Node, value: String, x: int, y: int, w: int, h: int, px: int = 24, ink: Color = CREAM, serif: bool = false) -> Label:
	var l := Label.new()
	l.text = value
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_color", ink)
	l.add_theme_font_override("font", LORA if serif else INTER)
	l.add_theme_font_size_override("font_size", px)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.clip_text = true
	_place(parent, l, x, y, w, h)
	return l

func _button(parent: Node, title: String, x: int, y: int, w: int, h: int, fn: Callable, strong: bool = false) -> Button:
	var b := Button.new()
	b.text = title
	b.add_theme_font_override("font", INTER)
	b.add_theme_font_size_override("font_size", 25)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_stylebox_override("normal", _skin(Color("883321"), GOLD) if strong else _skin(Color("252837"), BORDER))
	b.add_theme_stylebox_override("hover", _skin(Color("a24429") if strong else Color("374052"), GOLD))
	b.add_theme_stylebox_override("pressed", _skin(Color("5b3820"), GOLD))
	b.add_theme_stylebox_override("disabled", _skin(Color("20202b"), BORDER))
	b.add_theme_stylebox_override("focus", _skin(Color.TRANSPARENT, GOLD, 10))
	b.pressed.connect(fn)
	_place(parent, b, x, y, w, h)
	return b

func _input_style(c: Control) -> void:
	c.add_theme_font_override("font", INTER)
	c.add_theme_font_size_override("font_size", 24)
	c.add_theme_color_override("font_color", CREAM)
	c.add_theme_color_override("font_placeholder_color", Color("aba6a0"))
	for style in ["normal", "read_only", "focus"]:
		var box := _skin(INK, GOLD if style == "focus" else BORDER, 8)
		box.content_margin_left = 18
		box.content_margin_right = 18
		box.content_margin_top = 9
		box.content_margin_bottom = 9
		c.add_theme_stylebox_override(style, box)

func _line(parent: Node, hint: String, x: int, y: int, w: int, max_len: int) -> LineEdit:
	var input := LineEdit.new()
	input.max_length = max_len
	input.placeholder_text = hint
	input.clear_button_enabled = true
	input.virtual_keyboard_enabled = true
	input.text_submitted.connect(func(_value): input.release_focus())
	_input_style(input)
	_place(parent, input, x, y, w, 62)
	return input

func _codebox(parent: Node, editable: bool) -> TextEdit:
	var box := TextEdit.new()
	box.editable = editable
	box.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	box.placeholder_text = "FW3-… oder JSON hier einfügen" if editable else ""
	box.virtual_keyboard_enabled = editable
	_input_style(box)
	box.add_theme_font_size_override("font_size", 21)
	box.add_theme_color_override("font_readonly_color", Color("e6d3ad"))
	_place(parent, box, 0, 76, BODY, 194)
	return box

func _speak(note: String, color: Color = MUTED) -> void:
	_notice.text = note
	_notice.add_theme_color_override("font_color", color)

func _summary(profile: Dictionary) -> String:
	var mode := "Endlos" if profile.get("endless", false) else "Kampagne"
	return "%s   ·   Welle %d   ·   %d Gold" % [mode, int(profile.get("wave", 1)), int(profile.get("gold", 0))]

func open(data: Dictionary, slot: int, validate: Callable) -> void:
	if active:
		return
	_local = data.duplicate(true)
	_slot = slot
	_validate = validate
	_pending = {}
	_busy = false
	_layer = CanvasLayer.new()
	_layer.layer = 118
	add_child(_layer)
	var shade := ColorRect.new()
	shade.color = Color("04050cdb")
	_place(_layer, shade, 0, 0, 1600, 900)
	_modal = Panel.new()
	var bg := _skin(DARK, GOLD, 18)
	bg.shadow_color = Color("000000a6")
	bg.shadow_size = 34
	_modal.add_theme_stylebox_override("panel", bg)
	_place(shade, _modal, 220, 54, W, 792)
	var crest := TextureRect.new()
	crest.texture = CREST
	crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_place(_modal, crest, SIDE-6, 32, 113, 113)
	_label(_modal, "Spielstand übertragen", 177, 27, 752, 67, 45, CREAM, true)
	_label(_modal, "Platz %d   ·   " % _slot + _summary(_local), 179, 90, 735, 48, 23, GOLD)
	_button(_modal, "Schließen", W-228, 51, 178, 70, close)
	for k in 3:
		var tab := _button(_modal, ["Code sichern", "Code laden", "NEST84  ·  WebDAV"][k], SIDE+358*k, 170, 344, 74, _show.bind(k))
		tab.toggle_mode = true
		_tabs.append(tab)
	for k in 4:
		var view := Control.new()
		_place(_modal, view, SIDE, 268, BODY, 392)
		_views.append(view)
	var save: Control = _views[0]
	_label(save, "Kopiere den Spielcode und füge ihn auf dem anderen Gerät unter „Code laden“ ein.", 0, 0, BODY, 64, 23)
	_out = _codebox(save, false)
	_out.text = "FW3-" + Marshalls.raw_to_base64(JSON.stringify(_local).to_utf8_buffer())
	_button(save, "Alles markieren", 0, 298, 345, 80, _mark)
	_button(save, "Spielcode kopieren", 361, 298, BODY-361, 80, _copy, true)
	var receive: Control = _views[1]
	_label(receive, "Füge deinen Spielcode ein. Vor dem Ersetzen siehst du beide Spielstände im Vergleich.", 0, 0, BODY, 64, 23)
	_inbox = _codebox(receive, true)
	_button(receive, "Einfügen", 0, 298, 300, 80, _paste)
	_button(receive, "Leeren", 316, 298, 250, 80, _inbox.clear)
	_button(receive, "Spielcode prüfen", 582, 298, BODY-582, 80, _inspect_code, true)
	_cloud_ui(_views[2])
	var ask: Control = _views[3]
	_question = _label(ask, "", 0, 14, BODY, 76, 35, GOLD, true)
	_detail = _label(ask, "", 0, 96, BODY, 176, 25)
	_button(ask, "Abbrechen", 0, 298, 345, 80, _cancel_confirm)
	_confirm = _button(ask, "Jetzt ersetzen", 361, 298, BODY-361, 80, _apply, true)
	var seam := ColorRect.new()
	seam.color = BORDER
	_place(_modal, seam, SIDE, 677, BODY, 2)
	_notice = _label(_modal, "", SIDE, 688, BODY, 83, 22, MUTED)
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_show(0)
	active = true
	set_process(true)

func _cloud_ui(page: Control) -> void:
	_label(page, "Direkte HTTPS-Adresse einer JSON-Datei im vorhandenen WebDAV-Ordner", 0, 0, BODY, 48, 23)
	_url = _line(page, "https://…/remote.php/dav/files/name/Falkenwacht3.json", 0, 56, BODY, 2048)
	_url.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_URL
	_label(page, "Benutzername", 0, 130, 500, 48, 23)
	_label(page, "App-Passwort", 540, 130, 515, 48, 23)
	_user = _line(page, "Optional", 0, 182, 520, 200)
	_pass = _line(page, "Wird nicht gespeichert", 540, 182, 520, 512)
	_pass.secret = true
	_pass.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_PASSWORD
	_cloud_buttons = [
		_button(page, "Vom Server laden", 0, 298, 520, 80, _cloud.bind(false)),
		_button(page, "Auf Server sichern", 540, 298, 520, 80, _cloud.bind(true), true)
	]

func _process(_delta: float) -> void:
	if not active:
		return
	var y := 54.0
	var focused := get_viewport().gui_get_focus_owner()
	if focused and (focused is LineEdit or focused is TextEdit) and _modal.is_ancestor_of(focused):
		var kb := DisplayServer.virtual_keyboard_get_height()
		if kb > 0:
			var free := 900.0 - 900.0 * float(kb) / maxf(get_window().size.y, 1)
			var relative := focused.get_global_rect().end.y - _modal.position.y
			y = minf(y, free - relative - 16.0)
	_modal.position.y = roundf(y)

func _show(which: int) -> void:
	if _busy:
		return
	if which < 3:
		_page = which
	for i in _tabs.size():
		_tabs[i].disabled = which == 3
		_tabs[i].set_pressed_no_signal(i == _page)
	for i in _views.size():
		_views[i].visible = i == which
	if which == 2:
		_speak("Nur auf Tastendruck über HTTPS. Die Zugangsdaten werden beim Schließen verworfen.")
	elif which < 2:
		_speak("Der Spielcode enthält nur diesen Speicherplatz. Die Übertragung funktioniert offline.")

func _mark() -> void:
	_out.grab_focus()
	_out.select_all()
	_speak("Markiert. Kopiere mit Strg + C oder über das Textmenü.", MESSAGE)

func _copy() -> void:
	_mark()
	if DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		DisplayServer.clipboard_set(_out.text)
		_speak("Spielcode in die Zwischenablage kopiert.", MESSAGE)

func _paste() -> void:
	if not DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
		_speak("Füge den Code direkt in das Textfeld ein.", FAIL)
		return
	var s := DisplayServer.clipboard_get()
	if s.length() > MAX_TEXT or s.strip_edges().is_empty():
		_speak("Die Zwischenablage ist leer oder der Text ist zu lang.", FAIL)
		return
	_inbox.text = s
	_speak("Prüfe den Code, bevor du den Spielstand übernimmst.")

func _inspect_code() -> void:
	var s := _inbox.text.strip_edges()
	if s.length() > MAX_TEXT or s.is_empty():
		_speak("Der Spielcode fehlt oder ist zu lang.", FAIL)
		return
	if s.begins_with("FW3-"):
		var encoded := s.substr(4).replace("\n", "").replace("\r", "").replace(" ", "").replace("\t", "")
		if encoded.length() % 4 != 0:
			_speak("Bitte kopiere den vollständigen Spielcode.", FAIL)
			return
		s = Marshalls.base64_to_raw(encoded).get_string_from_utf8()
	_decode(s)

func _decode(s: String) -> void:
	var doc := JSON.new()
	if s.is_empty() or s.length() > MAX_JSON or not s.begins_with("{") or doc.parse(s) != OK or not doc.data is Dictionary:
		_speak("Ungültige Spieldaten. Bitte verwende einen vollständigen Spielcode aus Falkenwacht 3.0 bis 5.0.", FAIL)
		return
	var v = _validate.call(doc.data)
	if not v is Dictionary or v.is_empty():
		_speak("Dieser Spielstand ist beschädigt oder stammt aus einer anderen Version.", FAIL)
		return
	_pending = v
	_to_cloud = false
	_question.text = "Spielstand auf Platz %d ersetzen?" % _slot
	_detail.text = "Bisher   ·   " + _summary(_local) + "\n\nNeu   ·   " + _summary(v)
	_confirm.text = "Platz %d ersetzen" % _slot
	_show(3)
	_speak("Nur der ausgewählte lokale Speicherplatz wird überschrieben.", GOLD)

func _cancel_confirm() -> void:
	_pending = {}
	_show(_page)

func _apply() -> void:
	if _busy or not _views[3].visible:
		return
	if _to_cloud:
		_show(2)
		_request(true)
	elif not _pending.is_empty():
		var result := _pending
		_clear()
		imported.emit(result)
		closed.emit()

# Only direct HTTPS file URLs. No redirects, URL-embedded credentials, query
# parameters or tokens. The user explicitly initiates each GET and each PUT.
static func _url_ok(s: String) -> bool:
	if not s.begins_with("https://") or not s.to_lower().ends_with(".json"):
		return false
	for bad in ["@", "?", "#", "\\", " ", "\t", "\n", "\r", "/../", "/./"]:
		if s.contains(bad):
			return false
	var host := s.substr(8).get_slice("/", 0)
	return not host.is_empty() and s.substr(8).contains("/") and not host.begins_with(":")

func _cloud(upload: bool) -> void:
	if _busy:
		return
	var url := _url.text.strip_edges()
	if not _url_ok(url):
		_speak("Bitte eine vollständige HTTPS-Adresse mit Dateinamen und Endung .json eintragen.", FAIL)
		return
	if (_user.text.strip_edges().is_empty() != _pass.text.is_empty()) or _user.text.contains(":"):
		_speak("Benutzername und App-Passwort zusammen eintragen oder beide Felder leeren.", FAIL)
		return
	if upload:
		_to_cloud = true
		_question.text = "Spielstand auf NEST84 sichern?"
		_detail.text = _summary(_local) + "\n\n" + url
		_confirm.text = "Datei speichern und ggf. ersetzen"
		_show(3)
		_speak("Eine vorhandene Datei an diesem Ziel wird überschrieben. Dein lokaler Stand bleibt erhalten.", GOLD)
	else:
		_request(false)

func _set_busy(value: bool) -> void:
	_busy = value
	for b in _tabs + _cloud_buttons:
		b.disabled = value
	for field in [_url, _user, _pass]:
		field.editable = not value

func _request(upload: bool) -> void:
	var url := _url.text.strip_edges()
	if _busy or not _url_ok(url):
		return
	_set_busy(true)
	_speak("Übertragung läuft …")
	_http = HTTPRequest.new()
	_http.timeout = 20.0
	_http.max_redirects = 0
	_http.accept_gzip = false
	_http.body_size_limit = MAX_JSON
	_layer.add_child(_http)
	_http.set_tls_options(TLSOptions.client())
	_http.request_completed.connect(_response.bind(upload), CONNECT_ONE_SHOT)
	var headers := PackedStringArray(["Accept: application/json", "Cache-Control: no-store"])
	if not _user.text.strip_edges().is_empty():
		var token := Marshalls.raw_to_base64((_user.text.strip_edges() + ":" + _pass.text).to_utf8_buffer())
		headers.append("Authorization: Basic " + token)
	if upload:
		headers.append("Content-Type: application/json; charset=utf-8")
	var method := HTTPClient.METHOD_PUT if upload else HTTPClient.METHOD_GET
	var error := _http.request(url, headers, method, JSON.stringify(_local) if upload else "")
	if error != OK and _busy:
		_finish()
		_speak("Übertragung konnte nicht gestartet werden. Prüfe die Adresse.", FAIL)

func _finish() -> void:
	_set_busy(false)
	if is_instance_valid(_http):
		_http.queue_free()
	_http = null

func _response(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray, upload: bool) -> void:
	if not active or not _busy:
		return
	_finish()
	if code in [401, 403]:
		_speak("Zugriff verweigert. Prüfe App-Passwort und Dateirechte.", FAIL)
	elif code == 404:
		_speak("Datei oder Ordner nicht gefunden. Prüfe den vollständigen WebDAV-Pfad.", FAIL)
	elif code in [301, 302, 303, 307, 308] or result == HTTPRequest.RESULT_REDIRECT_LIMIT_REACHED:
		_speak("Weiterleitung gesperrt. Bitte die direkte Adresse der JSON-Datei angeben.", FAIL)
	elif result == HTTPRequest.RESULT_TLS_HANDSHAKE_ERROR:
		_speak("Die sichere Verbindung ist fehlgeschlagen. Prüfe das Serverzertifikat.", FAIL)
	elif result != HTTPRequest.RESULT_SUCCESS:
		_speak("Übertragung unterbrochen. Prüfe Adresse und Netzwerk.", FAIL)
	elif code not in [200, 201, 204]:
		_speak("WebDAV meldet HTTP %d. Prüfe Pfad, Speicherplatz und Dateirechte." % code, FAIL)
	elif upload:
		_speak("Der Server hat die Sicherung von Platz %d bestätigt." % _slot, MESSAGE)
	else:
		_decode(body.get_string_from_utf8().strip_edges())

func _clear() -> void:
	active = false
	set_process(false)
	if is_instance_valid(_http):
		_http.cancel_request()
		_http = null
	if is_instance_valid(_pass):
		_pass.clear()
		_user.clear()
		_url.clear()
	if is_instance_valid(_layer):
		_layer.visible = false
		_layer.queue_free()
	_layer = null
	_validate = Callable()
	_tabs.clear()
	_views.clear()
	_cloud_buttons.clear()
	_pending = {}
	_local = {}
	_busy = false

func close() -> void:
	if active:
		_clear()
		closed.emit()

