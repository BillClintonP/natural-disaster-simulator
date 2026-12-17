extends SceneTree
var failures=0
func check(ok,label):
	print("PASS " if ok else "FAIL ",label)
	if not ok: failures+=1

func _initialize(): call_deferred("run")
func run():
	var w=load("res://main.tscn").instantiate()
	w.save_path="user://test-speed.cfg"
	root.add_child(w)
	w.defaults()
	check(Engine.max_fps==60,"60 FPS desktop target")
	check(Engine.physics_ticks_per_second==60,"60 Hz physics")
	if not w.has_method("sample_rate"):
		check(false,"adaptive quality")
		quit(1)
		return
	w.sample_rate(54.0)
	check(w.scale_factor<1 and w.detected==1,"54 FPS triggers lighter rendering")
	for i in 10: w.sample_rate(12.0)
	check(w.scale_factor>=0.5,"lower bound on image quality")
	var low=w.scale_factor
	w.sample_rate(58.0)
	check(w.scale_factor==low,"avoid rapid changes near target")
	for i in 5: w.sample_rate(60.0)
	check(w.scale_factor>low,"recover quality with sustained speed")
	w.settings.quality=3
	w.apply_options()
	w.sample_rate(18.0)
	check(w.course.sun.shadow_enabled and root.scaling_3d_scale==1.0,"manual override")
	quit(int(failures>0))
