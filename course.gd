extends Node3D
var solid = StaticBody3D.new()
var sun = DirectionalLight3D.new()
var mats = {}

func paint(c):
	if not mats.has(c):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(c)
		m.roughness = 0.88
		mats[c] = m
	return mats[c]

func block(x,y,z,w,h,d,c,hit=false,tilt=0.0):
	var part = MeshInstance3D.new()
	part.mesh = BoxMesh.new()
	part.mesh.size = Vector3(w,h,d)
	part.material_override = paint(c)
	part.position = Vector3(x,y,z)
	part.rotation.x = tilt
	add_child(part)
	if hit: collider(part.position,part.mesh.size,tilt)
	return part

func collider(pos,size,tilt=0.0):
	var s = CollisionShape3D.new()
	s.shape = BoxShape3D.new()
	s.shape.size = size
	s.position = pos
	s.rotation.x = tilt
	solid.add_child(s)

func _ready():
	add_child(solid)
	add_child(sun)
	sun.rotation_degrees=Vector3(-44,38,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=65
	block(0,-0.25,0,60,0.5,60,"b4b8b6",true)
	block(-17,4,10,10,8,15,"eee7dd",true)
	block(0,1.5,-9,14,3,10,"e4ded2",true)
	for x in [-3,3]:
		var center = Vector3(x,1.4,-0.04)
		var angle = atan(3.0/7)
		if x==3:
			block(x,center.y,center.z,4,0.2,sqrt(58),"a7b3b7",true,angle)
		else:
			collider(center,Vector3(4,0.2,sqrt(58)),angle)
			for i in 16:
				var h = (i+1)*3.0/16
				block(x,h/2,3-(i+0.5)*7/16,4,h,7.0/16,"d9d5c8")
