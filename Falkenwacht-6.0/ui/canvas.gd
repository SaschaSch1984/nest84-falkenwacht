extends "res://game/order.gd"

const GOLD=Color("#efc477")
const LINEN=Color("#ffefd2")
const MUTE=Color("#cec4b5")
const INK=Color("#10101b")
const LINE=Color("#806748")
const RUBY=Color("#a83222")
const GREEN=Color("#97e6ae")
const ICE=Color("#8cdfff")
const PURPLE=Color("#d3a6ff")
const QC=[Color("#d6cec2"),GREEN,ICE,PURPLE,Color("#ffc354"),Color("#ff7989")]
const DIM=Color(1,1,1,0.22)
const FONT=preload("res://art/lora.ttf")
const SANS=preload("res://art/inter.ttf")
const HEROES=["legend0","legend1","legend2","h0","h1","h2","h3"]
var pictures={}
var clickareas=[]
var shades={}
var cursor=Vector2(-1,-1)
var hold=""
var last_notice=""
var notice_t=0.0
var tm=0.0
var page=""
var speed=1
var target=-1
var selected=-1
var paused=false
var frame_time=0.0
var gradient=GradientTexture2D.new()
var flare=GradientTexture2D.new()
var coop
var transfer
var visiting=false
var cast=""
var cast_t=0.0
var zoom=1.0
var camera=Vector2(800,450)
var anchor=Vector2.ZERO
var card_idx=0
var member=0
var rack=0
var spread=0
var region=0
var old_page=""
var confirm=""
var choosing=1
var invitation
var hero_hint=true
var prep_pos=Vector2.ZERO
var dragging=-1
func brushes():
	gradient.gradient=Gradient.new()
	gradient.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0)])
	gradient.fill_to=Vector2(0,1)
	flare.gradient=Gradient.new()
	flare.gradient.offsets=PackedFloat32Array([0.0,0.24,0.54,1.0])
	flare.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0.61),Color(1,1,1,0.15),Color(1,1,1,0)])
	flare.fill=GradientTexture2D.FILL_RADIAL
	flare.fill_from=Vector2(0.5,0.5)
	flare.fill_to=Vector2(1.0,0.5)
	flare.width=128
	flare.height=128
func img(key):
	if pictures.has(key):return pictures[key]
	var path="res://art/"+key+".webp"
	if !ResourceLoader.exists(path) and FileAccess.file_exists(path):
		var raw_image=Image.load_from_file(path)
		if raw_image and !raw_image.is_empty():
			pictures[key]=ImageTexture.create_from_image(raw_image)
			return pictures[key]
	if !ResourceLoader.exists(path):
		push_warning("Bild fehlt · "+key)
		return null
	pictures[key]=load(path)
	return pictures[key]
func glow(p,r,c,flatten=1.0):
	if r<0.1:return
	var z=Vector2(r,r*flatten)
	draw_texture_rect(flare,Rect2(p-z,z*2.0),false,c)
func fade(rect,c,inv=false):
	if inv:rect=Rect2(rect.position+Vector2(0,rect.size.y),Vector2(rect.size.x,-rect.size.y))
	draw_texture_rect(gradient,rect,false,c)
func pic(key,rect,col=Color.WHITE):
	var im=img(key)
	if im:draw_texture_rect(im,rect,false,col)
func fit(key,rect,col=Color.WHITE):
	var im=img(key)
	if im:
		var s=im.get_size()
		s*=minf(rect.size.x/s.x,rect.size.y/s.y)
		draw_texture_rect(im,Rect2(rect.get_center()-s*0.5,s),false,col)
func stamp(key,p,h,col=Color.WHITE,flip=false):
	var im=img(key)
	if !im:return
	var w=h*im.get_width()/im.get_height()
	draw_texture_rect(im,Rect2(p.x-w*0.5,p.y-h,-w if flip else w,h),false,col)
func cover(key,rect,col=Color.WHITE):
	var im=img(key)
	if im:
		var size=im.get_size()
		var portion=rect.size/maxf(rect.size.x/size.x,rect.size.y/size.y)
		draw_texture_rect_region(im,rect,Rect2((size-portion)*0.5,portion),col)
func circle_art(key,p,r,edge=GOLD,bright=Color.WHITE):
	var im=img(key)
	if !im:return
	draw_circle(p,r+5,Color("#140e11"),true,-1,true)
	draw_arc(p,r+3,0,TAU,64,edge,2.4,true)
	var pts=PackedVector2Array()
	var uvs=PackedVector2Array()
	for i in 48:
		var a=Vector2.from_angle(i*TAU/48.0)
		pts.append(p+a*r)
		uvs.append(Vector2(0.5,0.5)+a*0.5)
	draw_polygon(pts,PackedColorArray([bright]),uvs,im)
func txt(s,x,y,size=24,color=LINEN,center=false,width=1500,serif=false,outline=4):
	s=str(s)
	var f=FONT if serif else SANS
	var fs=int(size)
	var origin=Vector2(x,y)
	if center or width<1200:
		var l=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		if l>width:
			fs=maxi(10,int(fs*width/l))
			l=f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		if center:origin.x-=l*0.5
	origin=origin.round()
	if outline>0:draw_string_outline(f,origin,s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,outline,Color(0.02,0.012,0.018,0.89*color.a))
	draw_string(f,origin,s,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,color)
func wrap(s,rect,size=23,col=MUTE,center=false):
	var a=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	var fs=int(size)
	while fs>13 and SANS.get_multiline_string_size(s,a,rect.size.x,fs).y>rect.size.y:fs-=1
	draw_multiline_string(SANS,rect.position+Vector2(0,fs),s,a,rect.size.x,fs,-1,col)
func frame(rect,bg=Color("#15151fef"),border=LINE,radius=9,thickness=2,shadow=0):
	var key=hash([bg,border,radius,thickness,shadow])
	if !shades.has(key):
		var s=StyleBoxFlat.new()
		s.bg_color=bg
		s.set_corner_radius_all(radius)
		s.set_border_width_all(thickness)
		s.border_color=border
		s.shadow_size=shadow
		s.shadow_color=Color(0,0,0,0.6)
		shades[key]=s
	draw_style_box(shades[key],rect)
func diamond(p,w=6,col=GOLD):
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-w),p+Vector2(w,0),p+Vector2(0,w),p+Vector2(-w,0)]),col)
func ornament(p,w):
	draw_line(p-Vector2(w,0),p+Vector2(w,0),LINE,1.8,true)
	for j in [-1,1]:diamond(p+Vector2(j*w,0),3)
	diamond(p,7)
	diamond(p,3,INK)
func hit(rect,id):
	clickareas.append([rect,id])
	return rect.has_point(cursor)
func find_hit(p):
	for j in range(clickareas.size()-1,-1,-1):
		if clickareas[j][0].has_point(p):return clickareas[j][1]
	return ""
func panel(rect,on=false,hover=false):
	frame(rect,Color("#38241bec") if on else Color("#141621f2"),GOLD if on or hover else LINE,8,2,4)
	if on or hover:fade(rect.grow(-3),Color(1.0,0.7,0.24,0.17))
func button(rect,id,s,mode=0,icon="",fs=23):
	var h=hit(rect,id)
	var on=mode in [1,2]
	var c=[Color("#171a27"),Color("#761f17"),Color("#51311c"),Color("#18141a"),Color("#103535")][mode]
	var line=LINEN if h or hold==id else GOLD if on else LINE
	frame(rect,Color("#0d0e17"),line,9,2,3)
	var box=rect.grow(-4)
	frame(box,c,line.darkened(0.42),6,1)
	fade(box.grow(-1),[Color("#515d7792"),Color("#ff6b269a"),Color("#e6a54380"),Color("#59433655"),Color("#3bb2a58a")][mode])
	if h or hold==id:draw_rect(box,Color(1,0.82,0.51,0.12))
	var p=rect.get_center()
	var xoff=0
	if icon:
		var sz=mini(55,rect.size.y-10)
		xoff=sz+4
		fit(icon,Rect2(rect.position+Vector2(8,(rect.size.y-sz)*0.5),Vector2(sz,sz)))
	if mode==1:
		diamond(Vector2(rect.position.x+5,p.y),5)
		diamond(Vector2(rect.end.x-5,p.y),5)
	txt(s,p.x+xoff*0.5,p.y+fs*0.33,fs,MUTE if mode==3 else LINEN,true,rect.size.x-xoff-17,on)
func bar(rect,n,col):
	n=clampf(n,0,1)
	frame(rect,Color("#22171a"),Color("#93754c"),4,1)
	var inside=rect.grow(-3)
	inside.size.x*=n
	if inside.size.x>0:
		draw_rect(inside,col)
		fade(inside,Color(1,1,0.93,0.34))
func toast(s,howlong=2.3):
	last_notice=s
	notice_t=howlong
func notice():
	if notice_t>0 and last_notice!="":
		var w=clampf(SANS.get_string_size(last_notice,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x+70,180,1180)
		var y=753 if page else 173
		frame(Rect2(800-w/2,y,w,56),Color("#161421fa"),GOLD,9,2,7)
		txt(last_notice,800,y+37,24,LINEN,true,w-23)

