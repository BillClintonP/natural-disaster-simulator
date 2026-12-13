extends Control
const BOLD=preload("res://OpenSans-ExtraBold.ttf")
const NORMAL=preload("res://OpenSans-Semibold.ttf")
const GOLD=Color("ffba49")
const NAVY=Color("0d2334ed")
var game
func words(at,line,px,col=Color.WHITE,font=BOLD):
	draw_string(font,at,line,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)

func _draw():
	if not game: return
	draw_rect(Rect2(30,28,259,69),NAVY)
	draw_rect(Rect2(30,28,5,69),GOLD)
	for i in 3:
		var start=Vector2(50,52+10*i)
		draw_polyline(PackedVector2Array([start,start+Vector2(11,-5),start+Vector2(22,0),start+Vector2(33,-5)]),GOLD,3.0,true)
	words(Vector2(99,59),"BREAKWATER",22)
	words(Vector2(99,80),"TRAINING  /  SECTOR  01",13,GOLD,NORMAL)
	var center=size/2
	draw_circle(center,4,Color("22334499"))
	draw_circle(center,2.4,Color.WHITE)
	if game.settings.fps:
		draw_rect(Rect2(size.x-139,28,109,39),NAVY)
		draw_circle(Vector2(size.x-121,48),4,Color("6ee2c4"))
		words(Vector2(size.x-108,54),str(int(Engine.get_frames_per_second()))+" FPS",17)
	var hints=[["ESC","Settings"]]
	if game.timer<14:
		hints=[[["forward","left","back","right"],"Move"],["sprint","Sprint"],["jump","Jump"],["duck","Crouch"],["reset","Reset"]]+hints
	var x=30
	for pair in hints:
		var key=""
		if pair[0] is Array:
			for a in pair[0]: key+=OS.get_keycode_string(game.keys[a])
		elif pair[0]=="ESC": key="ESC"
		else: key=OS.get_keycode_string(game.keys[pair[0]])
		var dx=BOLD.get_string_size(key,0,-1,14).x
		var width=dx+NORMAL.get_string_size(pair[1],0,-1,15).x+47
		var y=size.y-28
		draw_rect(Rect2(x,y-40,width,40),NAVY)
		words(Vector2(x+14,y-15),key,14,GOLD)
		words(Vector2(x+dx+31,y-15),pair[1],15,Color.WHITE,NORMAL)
		x+=width+5
