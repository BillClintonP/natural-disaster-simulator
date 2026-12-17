# Real-time rendering benchmark. Run without --fixed-fps on a graphical display.
extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var w = load("res://main.tscn").instantiate()
	w.save_path = "user://benchmark.cfg"
	root.add_child(w)
	w.defaults()
	w.pause_game(false)
	for i in 3:
		var start = Time.get_ticks_usec()
		var frames = 0
		var dt = 0.0
		while dt < 4.0:
			await RenderingServer.frame_post_draw
			frames += 1
			dt = (Time.get_ticks_usec()-start)*0.000001
			w.player.rotation.y = 0.65*sin(dt*PI/2)
		print("Window ",root.size," 3D scale %.2f"%root.scaling_3d_scale," frames ",frames," time %.3f"%dt," FPS %.2f"%(frames/dt)," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		if i==2:
			root.get_texture().get_image().save_png("user://benchmark.png")
	quit()
