extends SceneTree
func _initialize(): call_deferred("run")
func run():
	var w = load("res://main.tscn").instantiate()
	w.save_path="user://screens.cfg"
	root.add_child(w)
	w.settings.quality=3
	w.settings.fps=false
	w.apply_options()
	await physics_frame
	if not w.course.has_node("Beacon"):
		print("FAIL navigation landmark missing")
		quit(1)
		return
	var p=w.player
	for shot in ["Start","Lookout","Court","Settings"]:
		if shot=="Lookout":
			p.position=Vector3(1,3.03,-9)
			p.rotation.y=-1.57
			p.eye.rotation.x=-0.055
		if shot=="Court":
			p.position=Vector3(6,0.03,18)
			p.rotation.y=0.58
		if shot=="Settings":
			if not w.has_method("pause_game"): break
			w.pause_game(true)
		p.reset_physics_interpolation()
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var img=root.get_texture().get_image()
		print(shot," ",img.get_size()," ",img.save_png(ProjectSettings.globalize_path("res://../"+shot+".png")))
	quit()
