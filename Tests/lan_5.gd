extends SceneTree
# Isolated test of the eight seats. Run with godot --headless --path game --script "$PWD/netcup/test/lan_5.gd".
const Coop = preload("res://game/coop.gd")
var received=[0,0,0,0,0,0,0,0]
var orders=[]
var failures=0
func _initialize():
	call_deferred("go")
func check(y, item):
	if not y:
		failures+=1
		printerr("ERROR test: ",item)
func frame_to(d, i):
	if d.has("rally") and d.rally=="Rose":received[i]+=1
func command_to(k, n, p):
	if k=="focus" and p==Vector2(7,33):orders.append(n)
func go():
	var host=Coop.new()
	root.add_child(host)
	host.command.connect(command_to)
	check(Coop._lan("127.0.0.1") and not Coop._lan("10.example.org"),"local only")
	var err=host.host()
	if err:
		printerr(err)
		quit(2)
		return
	var room="127.0.0.1#"+host.code
	var guests=[]
	for j in 8:
		var g=Coop.new()
		root.add_child(g)
		guests.append(g)
		g.frame.connect(frame_to.bind(j))
		if j<7: check(not g.join(room),"request invite")
	await create_timer(.48).timeout
	check(host.guest_count==7 and host.ready_peer and host.role=="host","7 signed in")
	for i in 7:
		check(guests[i].ready_peer,"guest connected")
		guests[i].send_order("focus",10+i,Vector2(7,33))
		guests[i].send_order("focus",1000000,Vector2(7,33))
	host.send_frame({"rally":"Rose"})
	await create_timer(.3).timeout
	orders.sort()
	check(orders==[10,11,12,13,14,15,16] and received==[1,1,1,1,1,1,1,0],"seven commands and snapshots")
	guests[1].stop()
	await create_timer(.25).timeout
	check(host.ready_peer and host.guest_count==6,"room survives departure")
	check(not guests[7].join(room),"invitation reusable")
	await create_timer(.5).timeout
	check(host.guest_count==7 and guests[7].ready_peer,"new player joins")
	host._until=0
	await process_frame
	await process_frame
	host.send_frame({"rally":"Rose"})
	await create_timer(.3).timeout
	check(host.invitation=="" and received==[2,1,2,2,2,2,2,1],"room sealed, players still receive frames")
	host.stop()
	await create_timer(.3).timeout
	for g in guests:
		check(not g.ready_peer,"host departure")
		g.queue_free()
	host.queue_free()
	print("LAN results: ", failures, " failures; frame counts ",received,"; commands ",orders)
	quit(1 if failures>0 else 0)
