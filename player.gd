extends CharacterBody3D

const SPAWN = Vector3(0,0.08,14)
const STAND = 1.8
const DUCK = 1.15
var eye := Camera3D.new()
var body := CollisionShape3D.new()
var sensitivity := 0.002
var crouched := false

func _ready():
	body.shape = CapsuleShape3D.new()
	body.shape.radius = 0.32
	add_child(body)
	eye.near = 0.045
	eye.far = 650
	eye.fov = 75
	add_child(eye)
	floor_snap_length = 0.32
	floor_constant_speed = true
	reset()

func reset():
	position = SPAWN
	velocity = Vector3.ZERO
	rotation = Vector3.ZERO
	eye.rotation = Vector3.ZERO
	posture(false)
	eye.position.y = 1.62
	reset_physics_interpolation()

func posture(low):
	crouched = low
	body.shape.height = DUCK if low else STAND
	body.position.y = body.shape.height/2

func look(motion: Vector2):
	rotate_y(-motion.x*sensitivity)
	eye.rotation.x = clampf(eye.rotation.x-motion.y*sensitivity,-1.49,1.49)

func _unhandled_input(event):
	if OS.has_feature("web") or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion and not OS.has_feature("web"): look(event.screen_relative)
		if event.is_action_pressed("reset"): reset()

func turn_key(code):
	# Custom bindings take precedence over alternative camera controls.
	return int(Input.is_physical_key_pressed(code) and not code in get_parent().keys.values())

func _physics_process(dt):
	if OS.has_feature("web"):
		var turn = Vector2(turn_key(KEY_RIGHT)-turn_key(KEY_LEFT),turn_key(KEY_DOWN)-turn_key(KEY_UP))
		if turn != Vector2.ZERO: look(turn*dt*920.0)
	if position.y < -6:
		reset()
		return
	var low = Input.is_action_pressed("duck")
	if low != crouched and (low or not test_move(global_transform,Vector3.UP*(STAND-DUCK))):
		posture(low)
	eye.position.y = move_toward(eye.position.y,0.99 if crouched else 1.62,dt*5)
	var move = Input.get_vector("left","right","forward","back")
	var speed = 2.3 if crouched else (7.1 if Input.is_action_pressed("sprint") else 4.4)
	var target = basis * Vector3(move.x,0,move.y) * speed
	var planar = Vector3(velocity.x,0,velocity.z).move_toward(target,dt*(32 if is_on_floor() else 8))
	velocity.x = planar.x
	velocity.z = planar.z
	if is_on_floor():
		velocity.y = 5.3 if Input.is_action_just_pressed("jump") and not crouched else 0.0
	else:
		velocity.y -= 14.0*dt
	move_and_slide()
