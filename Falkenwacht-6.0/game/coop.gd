extends Node
## Up to eight players on the same LAN. The host owns the battle and save. No discovery, RPC,
## account, port mapping or background connections. Use only on a trusted LAN.
## The temporary room number prevents accidental joins. It is not encryption.

signal frame(data: Dictionary)
signal command(action: String, i: int, p: Vector2)

const PORT := 45843
const MAX_GUESTS := 7
const CODE_TTL_MS := 300000
const CONNECT_MS := 8500
const HELLO := 0x46360000
const ACK := 0xA3
const ORDER := 0xB3
const SNAP := 0xC3
const LIMIT := 1024 * 1024
const WIRE_LIMIT := 128 * 1024
const ACTIONS := ["move", "focus", "form", "reserve", "gate", "power", "dog6", "rally6"]
const MAX_INDEX := [100000, 100000, 3, 0, 0, 6, 5, 2]

var role: String = ""
var ready_peer: bool = false
var status: String = "Koop aus"
var code: String = ""
var invitation: String = ""
var _net: ENetConnection
var _peer: ENetPacketPeer
var _until: int = 0
var _rejected: int = 0
var _last_frame: int = -1
var _tx: int = 0
# Per-peer command limits; guests only hold a reference to their host.
var _guests: Dictionary = {}
var guest_count: int:
	get: return _guests.size()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _exit_tree() -> void:
	stop()

static func _lan(ip: String) -> bool:
	if not ip.is_valid_ip_address() or ip.contains(":"):
		return false
	var octets := ip.split(".")
	if octets.size() != 4:
		return false
	var a := int(octets[0])
	var b := int(octets[1])
	return a == 10 or a == 127 or (a == 172 and b in range(16, 32)) or (a == 192 and b == 168) or (a == 169 and b == 254)

static func _local_address() -> String:
	var found := "127.0.0.1"
	for ip in IP.get_local_addresses():
		if _lan(ip) and not ip.begins_with("127."):
			if ip.begins_with("192.168."):
				return ip
			found = ip
	return found

func stop() -> void:
	var peer := _peer
	var net := _net
	_peer = null
	_net = null
	ready_peer = false
	role = ""
	code = ""
	invitation = ""
	_until = 0
	_rejected = 0
	_last_frame = -1
	_tx = 0
	for other in _guests:
		if other.is_active():
			other.peer_disconnect_now(1)
	_guests.clear()
	status = "Koop aus"
	if peer and peer.is_active():
		peer.peer_disconnect_now(1)
	if net:
		net.destroy()

func _end(note: String) -> String:
	stop()
	status = note
	return note

func host() -> String:
	stop()
	if OS.has_feature("web"):
		return _end("LAN-Koop gibt es in den installierten Fassungen.")
	var net := ENetConnection.new()
	var err := net.create_host_bound("*", PORT, MAX_GUESTS, 2)
	if err != OK:
		return _end("LAN-Raum nicht verfügbar. Ist UDP-Port %d belegt?" % PORT)
	_net = net
	role = "host"
	code = str(100000 + (Crypto.new().generate_random_bytes(4).decode_u32(0) % 900000))
	invitation = _local_address() + "#" + code
	status = "1 / 8 · Einladung für fünf Minuten geöffnet"
	_until = Time.get_ticks_msec() + CODE_TTL_MS
	return ""

func join(address: String) -> String:
	stop()
	if OS.has_feature("web"):
		return _end("LAN-Koop gibt es in den installierten Fassungen.")
	var parts := address.strip_edges().replace(" ", "").split("#")
	if parts.size() != 2 or not _lan(parts[0]) or parts[1].length() != 6 or not parts[1].is_valid_int() or int(parts[1]) < 100000:
		return _end("LAN-Adresse mit Code eingeben, z. B. 192.168.1.23#123456")
	var net := ENetConnection.new()
	if net.create_host(1, 2) != OK:
		return _end("Der LAN-Zugang konnte nicht geöffnet werden.")
	_net = net
	role = "guest"
	_peer = net.connect_to_host(parts[0], PORT, 2, HELLO + int(parts[1]))
	if not _peer:
		return _end("Keine Verbindung zur Festung.")
	_until = Time.get_ticks_msec() + CONNECT_MS
	status = "Verbindung zur Festung …"
	return ""

func _admit(remote: ENetPacketPeer, ticket: int) -> void:
	if role != "host":
		return
	var address := remote.get_remote_address().trim_prefix("::ffff:")
	if guest_count >= MAX_GUESTS or code.is_empty() or Time.get_ticks_msec() >= _until or not _lan(address) or ticket != HELLO + int(code):
		remote.peer_disconnect_now(2)
		_rejected += 1
		if _rejected >= 8:
			_lock_room("Zu viele Fehlversuche.")
		return
	remote.set_timeout(8, 2400, 8000)
	if remote.send(0, PackedByteArray([ACK]), ENetPacketPeer.FLAG_RELIABLE) != OK:
		remote.peer_disconnect_now(1)
		return
	_guests[remote] = {"ms": Time.get_ticks_msec(), "orders": 0}
	_host_state()

func _lock_room(reason: String) -> void:
	code = ""
	invitation = ""
	if _guests.is_empty():
		_end(reason + " Bitte neuen Raum öffnen.")
		return
	_host_state()

func _host_state() -> void:
	ready_peer = guest_count > 0
	var full := guest_count >= MAX_GUESTS
	_net.refuse_new_connections(full or code.is_empty())
	if code.is_empty():
		status = "%d / 8 · Verbunden · Neue Einladungen gesperrt" % (1 + guest_count)
	elif full:
		status = "8 / 8 · Die Wache ist vollständig"
	else:
		status = "%d / 8 · Einladung noch %d s gültig" % [1 + guest_count, maxi(0, ceili(float(_until - Time.get_ticks_msec())/1000.0))]

func _drop_guest(peer: ENetPacketPeer) -> void:
	if not _guests.erase(peer):
		return
	if _guests.is_empty() and code.is_empty():
		_end("Alle Gäste haben die Wache verlassen.")
		return
	_host_state()

func _process(_delta: float) -> void:
	if not _net:
		return
	if role == "host":
		if not code.is_empty() and Time.get_ticks_msec() >= _until:
			_lock_room("Code abgelaufen.")
		elif not code.is_empty() and guest_count < MAX_GUESTS:
			status = "%d / 8 · Einladung noch %d s gültig" % [1 + guest_count, maxi(0, ceili(float(_until - Time.get_ticks_msec())/1000.0))]
	elif not ready_peer and Time.get_ticks_msec() >= _until:
		_end("Keine Antwort. WLAN, IP, Code und UDP-Port prüfen.")
		return
	for _i in range(64):
		if not _net:
			return
		var event := _net.service(0)
		match event[0]:
			ENetConnection.EVENT_CONNECT:
				_admit(event[1], event[2])
			ENetConnection.EVENT_RECEIVE:
				var sender: ENetPacketPeer = event[1]
				var payload := sender.get_packet()
				if (sender == _peer or _guests.has(sender)) and not payload.is_empty():
					_receive(payload, event[3], sender)
			ENetConnection.EVENT_DISCONNECT:
				if role == "host":
					_drop_guest(event[1])
				elif event[1] == _peer:
					_end("Verbindung beendet." if ready_peer else "Zugang abgelehnt. Bitte Code prüfen.")
					return
			ENetConnection.EVENT_ERROR:
				_end("Die LAN-Verbindung ist unterbrochen.")
				return
			_:
				return

# Reliable commands are small fixed-width data packets, never method names or
# arbitrary variants from the client. The host still checks each game's rules.
static func _valid_order(kind: int, i: int, p: Vector2) -> bool:
	return kind >= 0 and kind < ACTIONS.size() and i >= 0 and i <= MAX_INDEX[kind] and p.is_finite() and p.x >= 0 and p.x <= 1600 and p.y >= 0 and p.y <= 900

func send_order(action: String, i: int, p: Vector2) -> void:
	if role != "guest" or not ready_peer or not _valid_order(ACTIONS.find(action), i, p):
		return
	var packet := PackedByteArray()
	packet.resize(14)
	packet[0] = ORDER
	packet[1] = ACTIONS.find(action)
	packet.encode_s32(2, i)
	packet.encode_float(6, p.x)
	packet.encode_float(10, p.y)
	_peer.send(0, packet, ENetPacketPeer.FLAG_RELIABLE)

# ENet normally upgrades large unreliable packets to reliable sends. Allow
# unreliable fragmentation to avoid building up stale updates on busy Wi-Fi.
func send_frame(data: Dictionary) -> void:
	if role != "host" or not ready_peer:
		return
	var raw := var_to_bytes(data)
	if raw.size() > LIMIT or raw.is_empty():
		_end("Schlacht zu groß für die Übertragung.")
		return
	var packet := PackedByteArray()
	packet.resize(9)
	packet[0] = SNAP
	packet.encode_u32(1, _tx)
	packet.encode_u32(5, raw.size())
	packet.append_array(raw.compress(FileAccess.COMPRESSION_ZSTD))
	if packet.size() > WIRE_LIMIT:
		_end("Schlacht konnte nicht übertragen werden.")
		return
	for guest in _guests.keys():
		if not guest.is_active() or guest.send(1, packet, ENetPacketPeer.FLAG_UNRELIABLE_FRAGMENT) != OK:
			if guest.is_active():
				guest.peer_disconnect_now(1)
			_drop_guest(guest)
	_tx += 1

func _receive(packet: PackedByteArray, channel: int, sender: ENetPacketPeer) -> void:
	if role == "host":
		if not _guests.has(sender) or channel != 0 or packet.size() != 14 or packet[0] != ORDER or packet[1] >= ACTIONS.size():
			return
		var now := Time.get_ticks_msec()
		var rate: Dictionary = _guests[sender]
		if now - rate.ms >= 1000:
			rate.ms = now
			rate.orders = 0
		rate.orders += 1
		if rate.orders > 35:
			return
		var pos := Vector2(packet.decode_float(6), packet.decode_float(10))
		if _valid_order(packet[1], packet.decode_s32(2), pos):
			command.emit(ACTIONS[packet[1]], packet.decode_s32(2), pos)
	elif not ready_peer:
		if channel == 0 and packet.size() == 1 and packet[0] == ACK:
			_peer.set_timeout(8, 2400, 8000)
			ready_peer = true
			status = "Verbunden · Du kämpfst als Gast"
	elif channel == 1 and packet.size() > 9 and packet.size() <= WIRE_LIMIT and packet[0] == SNAP:
		var seq := packet.decode_u32(1)
		var size := packet.decode_u32(5)
		if seq <= _last_frame or size < 4 or size > LIMIT:
			return
		var raw := packet.slice(9).decompress(size, FileAccess.COMPRESSION_ZSTD)
		if raw.size() != size:
			return
		# bytes_to_var (not bytes_to_var_with_objects) cannot instantiate objects.
		var data = bytes_to_var(raw)
		if data is Dictionary:
			_last_frame = seq
			frame.emit(data)

