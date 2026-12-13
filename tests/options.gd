extends SceneTree
var failures=0
var count=0
func check(ok,label):
	count+=1
	if not ok: failures+=1
	print("PASS " if ok else "FAIL ",label)
func _initialize(): call_deferred("run")
func run():
	var w = load("res://main.tscn").instantiate()
	if not w.has_method("pause_game"):
		check(false,"pause controls exist")
		w.free()
		quit(1)
		return
	w.save_path="user://test-options.cfg"
	root.add_child(w)
	w.defaults()
	w.pause_game(true)
	check(paused and w.panel.visible,"pause")
	check(w.rebind("forward",KEY_P),"remap")
	check(not w.rebind("back",KEY_P),"reject conflict")
	check(not w.rebind("left",KEY_ESCAPE),"reserve Escape")
	w.settings.sensitivity=1.6
	w.settings.quality=1
	w.settings.fps=true
	w.save_options()
	w.settings={}
	w.load_options()
	w.apply_options()
	check(w.keys.forward==KEY_P and InputMap.action_get_events("forward")[0].physical_keycode==KEY_P,"key persistence")
	check(is_equal_approx(w.player.sensitivity,0.0032),"mouse sensitivity persistence")
	check(w.settings.fps and w.settings.quality==1,"graphics persistence")
	check(w.auto_level(15,16)==1 and w.auto_level(70,4)==1,"conservative selection")
	check(w.auto_level(70,12)==3 and w.auto_level(45,8)==2,"quality selection")
	check(not w.course.sun.shadow_enabled,"very low shadows off")
	w.defaults()
	check(w.keys.forward==KEY_W,"restore default")
	w.pause_game(false)
	check(not paused and not w.panel.visible,"resume")
	var toggle=InputEventKey.new()
	toggle.pressed=true
	toggle.physical_keycode=KEY_F3
	w._input(toggle)
	check(not w.settings.fps,"F3 hides counter")
	w._input(toggle)
	check(w.settings.fps,"F3 restores counter")
	w.player.position=Vector3(21.5,0.05,7)
	Input.action_press("duck")
	Input.action_press("forward")
	for i in 80: await physics_frame
	Input.action_release("duck")
	Input.action_release("forward")
	for i in 20: await physics_frame
	check(w.player.crouched and w.player.position.z<5,"ceiling prevents standing")
	var stable=true
	for i in 20:
		w.player.position=Vector3(3,4,1)
		w.player.velocity=Vector3(0,-6,1)
		w.player.reset()
		stable=stable and not w.player.crouched and is_equal_approx(w.player.eye.position.y,1.62) and w.player.position.is_equal_approx(w.player.SPAWN) and w.player.velocity==Vector3.ZERO
		await physics_frame
	check(stable and w.player.position.distance_to(w.player.SPAWN)<0.1,"20 resets")
	print(count-failures,"/",count)
	quit(int(failures>0))
