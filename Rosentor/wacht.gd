extends "res://interiors.gd"
# Dedicated 3D garrison. The imported wall and number of regions change its northern rampart.
func setup(g):
	_begin_room("wacht")
	var state=g.s.wacht
	var ruined=state.wall<800
	var number=clampi(1+floori(state.places/100.),1,6)
	stone=Color("63585a") if ruined else Color("556372")
	_shell(15.,14.,9.2,OXBLOOD,true)
	_carpet(0,0,3.8,25.2,OXBLOOD)
	_carpet(0,0,23.,2.55,Color("263951"))
	_space()
	# North wall and battlements. A breached gate leaves stone dust and amber firelight.
	for j in 17:
		var x=(j-8)*1.62
		var breach=ruined and j in [5,6,7,8]
		var ht=(.42+absf(x)*.25) if breach else 3.9
		_b(x,ht*.5,-12.1,1.61,ht,1.85,_tone(stone.lightened(.18)))
		_block(x,-12.1,1.63,1.85)
		if !breach:
			_b(x,ht+.12,-12.1,1.62,.23,1.95,STONE)
			_b(x,ht+.59,-12.1,.94,.87,1.36,_tone(STONE))
		else:
			_torch(Vector3(x,ht,-11.78),.54)
			for i in 8:
				_box(Vector3(x+_r(-.47,.47),.13,_r(-11.,-10.)),Vector3(.34,.24,.31),_tone(STONE),Basis(Y,_r(-1,1)))
	for j in number:
		var px=[2.5,-2.5,6.1,-6.1,10.8,-10.8][j]
		_banner(Vector3(px,8.35,-11.1),2.14,3.87,Color("841736"))
		_rose(Vector3(px,6.53,-10.97),.57,X)
	for side in [-1,1]:
		for z in [-6.,3.8,9.3]:
			_space(side*5.,z)
			_tube(Vector3.ZERO,Vector3(0,8.92,0),.44,.44,stone.lightened(.33),10)
			_block(0,0,1.18,1.18)
			for ht in [.36,7.44]:
				_b(0,ht,0,1.1,.7,1.1,BEAM)
				_b(0,ht+.44,0,1.21,.2,1.21,GOLD)
			_lamp(Vector3(-side*.65,2.4,0))
		_space()
		_shelf(side*13.9,-4.8,-side*PI/2,"archive",5.)
		_plant(side*12.7,10.)
		_plant(side*12.7,-9.)
	_table(0,-8.13,5.3,1.8,"map")
	_table(-10.,-7.5,4.11,1.7,"desk")
	_table(10.3,7.1,4.6,1.6,"meal")
	_hearth(13.45,3.,-PI/2,true)
	_table(9.,-7.,5.1,1.9,"desk")
	_barrel(-12.,4.)
	_barrel(-10.8,4.9)
	_box_loot(-11.9,7.,1.7,BRASS)
	_space()
	_crown(0.,-3.,1.65,2.98)
	_crown(0.,6.,1.65,2.98)
	_runes(0.,9.,2.35,22)
	_light(Vector3(0.,2.45,8.4),Color("70c2ff"),1.7,7.3)
	_light(Vector3(-2.,4.,-8.3),Color("ff7422") if ruined else Color("ffe6a5"),2.,10.4)
	_light(Vector3(-10.,3.,5.),Color("ffcd82"),1.21,6.3)
	_done("Falkenwacht")
	_finish_room()

