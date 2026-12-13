extends SceneTree
var failed := 0
var count := 0
func check(ok, label):
	count += 1
	if not ok:
		failed += 1
	print("PASS " if ok else "FAIL ",label)
func frames(n):
	for i in n: await physics_frame
func _initialize(): call_deferred("run")
func run():
	if not ResourceLoader.exists("res://main.tscn"):
		check(false,"playable scene exists")
		quit(1)
		return
	var world = load("res://main.tscn").instantiate()
	world.save_path="user://course-test.cfg"
	root.add_child(world)
	await frames(20)
	var p = world.get_node("Player")
	check(p.is_on_floor(),"grounded spawn")
	var start = p.position
	Input.action_press("forward")
	await frames(45)
	check(p.position.distance_to(start)>2,"walk")
	Input.action_press("sprint")
	await frames(30)
	check(p.velocity.length()>6,"sprint")
	Input.action_release("forward")
	Input.action_release("sprint")
	Input.action_press("jump")
	await frames(14)
	Input.action_release("jump")
	check(p.position.y>0.65,"jump")
	await frames(65)
	check(p.is_on_floor(),"gravity")
	Input.action_press("duck")
	await frames(15)
	check(p.eye.position.y<1.2,"crouch")
	Input.action_release("duck")
	await frames(18)
	check(p.eye.position.y>1.5,"stand")
	p.look(Vector2(100,10000))
	check(p.rotation.y<0 and abs(p.eye.rotation.x)<PI/2,"camera rotation and clamp")
	for x in [4.81,-3.0]:
		var ray=PhysicsRayQueryParameters3D.create(Vector3(x,4,2),Vector3(x,-1,2))
		var surface=p.get_world_3d().direct_space_state.intersect_ray(ray)
		check(abs(surface.position.y-3.0/7.0)<0.04,"correct incline at "+str(x))
	for x in [-3,3]:
		p.position=Vector3(x,0.05,4)
		p.rotation=Vector3.ZERO
		Input.action_press("forward")
		await frames(145)
		Input.action_release("forward")
		check(p.position.y>2.8 and p.is_on_floor(),"climb lane "+str(x))
	p.position=Vector3(0,0.05,10)
	p.rotation.y=PI/2
	Input.action_press("forward")
	await frames(240)
	Input.action_release("forward")
	check(p.position.x > -14.0 and p.position.x < -5.0,"building blocks player")
	p.position.y=-20
	await frames(15)
	check(p.position.distance_to(start)<0.2,"fall recovery")
	print(count-failed,"/",count)
	quit(int(failed>0))
