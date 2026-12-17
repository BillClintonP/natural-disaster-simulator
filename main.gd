extends Node3D
const KEYS = {"forward":KEY_W,"left":KEY_A,"back":KEY_S,"right":KEY_D,"jump":KEY_SPACE,"duck":KEY_CTRL,"sprint":KEY_SHIFT,"reset":KEY_R,"fps":KEY_F3}
var player = preload("res://player.gd").new()
var course = preload("res://course.gd").new()

const DEFAULTS={"sensitivity":1.0,"quality":0,"fps":true,"fullscreen":false,"resolution":1,"shadows":true}
const SIZES=[Vector2i(960,540),Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080)]
var settings=DEFAULTS.duplicate()
var keys=KEYS.duplicate()
var save_path="user://preferences.cfg"
var panel=Control.new()
var hud=preload("res://hud.gd").new()
var waiting=""
var message=""
var detected=1
var elapsed=0.0
var samples=0
var timer=0.0
var applied_size=-1
var web_start
var web_look
var web_pause
var web_running=false

func _ready():
	process_mode=PROCESS_MODE_ALWAYS
	player.process_mode=PROCESS_MODE_PAUSABLE
	add_child(course)
	player.name="Player"
	add_child(player)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	layer.add_child(panel)
	hud.game=self
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.hide()
	panel.resized.connect(_on_resize)
	load_options()
	apply_options()
	if OS.has_feature("web"):
		web_start=JavaScriptBridge.create_callback(start_browser)
		web_look=JavaScriptBridge.create_callback(browser_look)
		web_pause=JavaScriptBridge.create_callback(pause_browser)
		get_tree().paused=true
		JavaScriptBridge.get_interface("window").gameReady(web_start,web_pause,web_look)
	else:
		Input.mouse_mode=Input.MOUSE_MODE_CAPTURED

func start_browser(_args):
	web_running=true
	timer=0.0
	pause_game(false)

func browser_look(args):
	if web_running and not get_tree().paused:
		player.look(Vector2(args[0],args[1]))

func pause_browser(_args):
	if web_running and not get_tree().paused:
		pause_game(true)

func defaults():
	settings=DEFAULTS.duplicate()
	keys=KEYS.duplicate()
	apply_options()

func save_options():
	var file=ConfigFile.new()
	file.set_value("game","settings",settings)
	file.set_value("game","bindings",keys)
	if file.save(save_path)!=OK: message="Settings could not be saved."

func load_options():
	var file=ConfigFile.new()
	settings=DEFAULTS.duplicate()
	keys=KEYS.duplicate()
	if file.load(save_path)!=OK: return
	var stored=file.get_value("game","settings",{})
	if stored is Dictionary:
		for k in DEFAULTS:
			if typeof(stored.get(k))==typeof(DEFAULTS[k]): settings[k]=stored[k]
	settings.quality=clampi(settings.quality,0,3)
	settings.resolution=clampi(settings.resolution,0,3)
	settings.sensitivity=clampf(settings.sensitivity,0.2,3.0)
	var binds=file.get_value("game","bindings",{})
	if binds is Dictionary:
		var used=[]
		for k in KEYS:
			var v=binds.get(k)
			if not v is int or v<=0 or v==KEY_ESCAPE or v in used: return
			used.append(v)
		for k in KEYS: keys[k]=binds[k]

func rebind(action,code):
	if code<=0 or code==KEY_ESCAPE or (code in keys.values() and keys[action]!=code):
		return false
	keys[action]=code
	apply_options()
	return true

func auto_level(rate,ram):
	if ram<=4 or rate<40: return 1
	return 3 if rate>=58 and ram>=8 else 2

func _process(dt):
	if get_tree().paused: return
	timer+=dt
	if elapsed<3.0 and DisplayServer.get_name()!="headless":
		elapsed+=dt
		if elapsed>0.8: samples+=1
		if elapsed>=3.0:
			var ram=OS.get_memory_info().get("physical",0)
			detected=auto_level(samples/(elapsed-0.8),round(float(ram)/1073741824))
			apply_options()
	hud.queue_redraw()

func apply_options():
	for action in keys:
		if not InputMap.has_action(action): InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var key=InputEventKey.new()
		key.physical_keycode=keys[action]
		InputMap.action_add_event(action,key)
	player.sensitivity=0.002*settings.sensitivity
	var level=detected if settings.quality==0 else settings.quality
	course.sun.shadow_enabled=settings.shadows and level>1
	course.sun.directional_shadow_max_distance=55 if level==3 else 24
	get_viewport().msaa_3d=Viewport.MSAA_2X if level==3 else Viewport.MSAA_DISABLED
	if DisplayServer.get_name()=="headless": return
	var win=get_window()
	var size=SIZES[settings.resolution]
	if OS.has_feature("web"):
		win.scaling_3d_scale=minf(1.0,float(size.y)/maxi(1,win.size.y))
		return
	if settings.fullscreen:
		win.mode=Window.MODE_FULLSCREEN
		win.scaling_3d_scale=minf(1.0,float(size.y)/maxi(1,win.size.y))
		applied_size=-1
	elif applied_size!=settings.resolution:
		win.mode=Window.MODE_WINDOWED
		win.scaling_3d_scale=1.0
		var area=DisplayServer.screen_get_usable_rect()
		var ratio=minf(1.0,minf(float(area.size.x)/size.x,float(area.size.y-48)/size.y))
		win.size=Vector2i(Vector2(size)*ratio)
		win.position=area.position+(area.size-win.size)/2
		applied_size=settings.resolution

func pause_game(state):
	get_tree().paused=state
	panel.visible=state
	hud.visible=not state
	if OS.has_feature("web"):
		JavaScriptBridge.get_interface("window").setPlaying(not state)
	else:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if state else Input.MOUSE_MODE_CAPTURED
	waiting=""
	message=""
	if state: menu()
	else: save_options()

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and (not OS.has_feature("web") or web_running) and is_node_ready() and not get_tree().paused:
		pause_game(true)

func _input(event):
	if OS.has_feature("web") and not web_running: return
	if not event is InputEventKey or not event.pressed or event.echo: return
	if waiting!="":
		if event.keycode==KEY_ESCAPE: message=""
		elif rebind(waiting,event.physical_keycode): message="Binding updated"
		else: message="Key already assigned. Choose another."
		waiting=""
		menu()
	elif event.keycode==KEY_ESCAPE:
		pause_game(not get_tree().paused)
	elif not get_tree().paused and event.is_action_pressed("fps"):
		settings.fps=not settings.fps
		save_options()
	else: return
	get_viewport().set_input_as_handled()

func place(node,x,y,w,h):
	panel.add_child(node)
	node.position=Vector2(x,y)
	node.size=Vector2(w,h)
	return node

func rect(x,y,w,h,col):
	var r=ColorRect.new()
	r.color=Color(col)
	return place(r,x,y,w,h)

func label(line,x,y,px=17,color="e7f1f5",bold=false):
	var l=Label.new()
	l.text=line
	l.add_theme_font_override("font",hud.BOLD if bold else hud.NORMAL)
	l.add_theme_font_size_override("font_size",px)
	l.modulate=Color(color)
	return place(l,x,y,0,0)

func button(line,x,y,w,callback,primary=false):
	var b=Button.new()
	b.text=line
	b.add_theme_font_override("font",hud.BOLD if primary else hud.NORMAL)
	b.add_theme_font_size_override("font_size",16)
	for state in ["normal","hover","pressed"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("ffba49" if primary else "254459")
		if state!="normal": style.bg_color=style.bg_color.lightened(0.23)
		b.add_theme_stylebox_override(state,style)
		b.add_theme_color_override("font_"+state+"_color" if state!="normal" else "font_color",Color("102638" if primary else "ffffff"))
	b.pressed.connect(callback)
	return place(b,x,y,w,36)

func change(k):
	if OS.has_feature("web") and k=="fullscreen":
		JavaScriptBridge.get_interface("window").toggleScreen()
		return
	if settings[k] is bool: settings[k]=not settings[k]
	else: settings[k]=(settings[k]+1)%4
	apply_options()
	menu()

func menu():
	for n in panel.get_children():
		panel.remove_child(n)
		n.queue_free()
	var x=panel.size.x/2-454
	var y=panel.size.y/2-304
	rect(0,0,panel.size.x,panel.size.y,"071627aa")
	rect(x,y,908,608,"102839")
	rect(x,y,908,5,"ffba49")
	label("BREAKWATER    /    TRAINING PAUSED",x+36,y+24,14,"ffba49",true)
	label("Settings",x+34,y+44,34,"ffffff",true)
	label("DISPLAY  &  CAMERA",x+36,y+111,14,"74dcca",true)
	label("KEY BINDINGS",x+510,y+111,14,"74dcca",true)
	rect(x+468,y+112,1,375,"365261")
	var names=["Auto","Very Low","Low","Medium"]
	var q=names[settings.quality]
	if settings.quality==0: q+="  /  "+(names[detected] if elapsed>=3 else "Sampling")
	var dims=SIZES[settings.resolution]
	if OS.has_feature("web"):
		settings.fullscreen=JavaScriptBridge.eval("!!document.fullscreenElement",true)
	var rows=[
		["Graphics",q,"quality"],["Resolution","%d × %d"%[dims.x,dims.y],"resolution"],
		["Fullscreen","On" if settings.fullscreen else "Off","fullscreen"],
		["Shadows",("On" if settings.shadows else "Off") if (detected if settings.quality==0 else settings.quality)>1 else "Off in Very Low","shadows"],
		["FPS counter","On" if settings.fps else "Off","fps"]]
	for i in rows.size():
		var row=rows[i]
		label(row[0],x+36,y+151+i*49)
		var control=button(row[1],x+214,y+145+i*49,210,change.bind(row[2]))
		if i==3 and row[1]=="Off in Very Low": control.disabled=true
	var sens=label("Mouse sensitivity   %.1f×"%settings.sensitivity,x+36,y+406)
	var slider=HSlider.new()
	slider.min_value=0.2
	slider.max_value=3
	slider.step=0.1
	slider.value=settings.sensitivity
	slider.value_changed.connect(func(v):
		settings.sensitivity=v
		player.sensitivity=v*0.002
		sens.text="Mouse sensitivity   %.1f×"%v)
	place(slider,x+36,y+439,387,24)
	var i=0
	for action in keys:
		var title={"duck":"Crouch","fps":"Toggle FPS","reset":"Reset position"}.get(action,action.capitalize())
		label(title,x+510,y+147+i*40)
		button("Press a key…" if action==waiting else OS.get_keycode_string(keys[action]),x+707,y+141+i*40,165,bind_key.bind(action),action==waiting)
		i+=1
	label(message if message else "Select a value to change it.  Esc resumes play.",x+36,y+501,15,"ffcc77")
	button("Resume",x+36,y+543,183,pause_game.bind(false),true)
	button("Reset position",x+231,y+543,180,func(): player.reset(); pause_game(false))
	button("Restore defaults",x+423,y+543,188,func(): defaults(); menu())
	if OS.has_feature("web"):
		button("Save settings",x+706,y+543,166,save_web)
	else:
		button("Save & exit",x+706,y+543,166,func(): save_options(); get_tree().quit())

func save_web():
	message="Saved for this browser if local storage is enabled."
	save_options()
	menu()

func bind_key(action):
	waiting=action
	message="Press a new key or Esc to cancel."
	menu()

func _on_resize():
	if panel.visible: menu()
	if OS.has_feature("web"): apply_options()

func _exit_tree():
	if is_node_ready(): save_options()
