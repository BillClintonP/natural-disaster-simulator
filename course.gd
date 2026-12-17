extends Node3D
var solid = StaticBody3D.new()
var sun = DirectionalLight3D.new()
var mats = {}
var batches = []
var cheap = false

func fast_render(enabled):
	if cheap==enabled: return
	cheap=enabled
	for pair in batches:
		pair[0].material_override = pair[1] if enabled else pair[2]
	var env=get_viewport().world_3d.environment
	env.fog_enabled=not enabled
	sun.visible=not enabled


func paint(c):
	if not mats.has(c):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(c)
		m.roughness = 0.92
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
	for x in [-5.12,5.12]:
		for i in 16:
			var wall_h=(i+1)*3.0/16
			block(x,wall_h/2,3-(i+0.5)*7/16,0.24,wall_h,7.0/16,INK,true)
	block(0,-0.25,0,60,0.5,60,"b4b8b6",true)
	
	block(0,1.5,-9,14,3,10,"e4ded2",true)
	for x in [-3,3]:
		var center = Vector3(x,1.4,-0.54)
		var angle = atan(3.0/7)
		if x==3:
			block(x,center.y,center.z,4,0.2,sqrt(58),"a7b3b7",true,angle)
		else:
			collider(center,Vector3(4,0.2,sqrt(58)),angle)
			for i in 16:
				var h = (i+1)*3.0/16
				block(x,h/2,3-(i+0.5)*7/16,4,h,7.0/16,"d9d5c8")
	decorate()
	batch()

const INK="243e50"
const TEAL="138f99"
const ORANGE="f66a2c"
const WHITE="fffae9"

func letter(words,x,y,z,scale_px,color=WHITE):
	var l=Label3D.new()
	l.text=words
	l.font=preload("res://OpenSans-ExtraBold.ttf")
	l.font_size=100
	l.outline_size=0
	l.pixel_size=scale_px/100.0
	l.modulate=Color(color)
	l.position=Vector3(x,y,z)
	add_child(l)

func round_part(pos,r,t,h,c,sides=12):
	var m=MeshInstance3D.new()
	m.mesh=CylinderMesh.new()
	m.mesh.radial_segments=sides
	m.mesh.rings=0
	m.mesh.bottom_radius=r
	m.mesh.top_radius=t
	m.mesh.height=h
	m.material_override=paint(c)
	m.position=pos
	add_child(m)
	return m

func tree(x,z,h):
	round_part(Vector3(x,h*0.29,z),0.21,0.14,h*0.58,"695443",7)
	collider(Vector3(x,h*0.25,z),Vector3(0.36,h*0.5,0.36))
	for i in 6:
		var a=i*2.4
		var pt=Vector3(x+cos(a)*h*0.16,h*(0.58+i*0.065),z+sin(a)*h*0.16)
		var leaf=round_part(pt,h*0.23,h*0.14,h*0.32,["286355","377657","44915a","589544","7cae51","97bd59"][i],7)
		var canopy=SphereMesh.new()
		canopy.radius=h*0.245
		canopy.height=h*0.47
		canopy.radial_segments=6
		canopy.rings=2
		leaf.mesh=canopy
		leaf.rotation=Vector3(cos(a)*0.5,a,sin(a)*0.5)

func building(x,z,w,d,floors):
	var h=floors*3.6
	block(x,h/2,z,w,h,d,"e8e5d9",true)
	for i in floors:
		var y=1.65+i*3.6
		block(x,y,z,w+0.08,2.55,d+0.08,"356379" if i%2 else "2f5366")
		block(x,y+1.45,z,w+0.65,0.38,d+0.65,"fff5db")
		for j in range(0,int(w)+1,2):
			block(x-w/2+j,y,z,0.13,2.7,d+0.25,INK)
		for j in range(0,int(d)+1,2):
			block(x,y,z-d/2+j,w+0.25,2.7,0.13,INK)
	block(x,h+0.7,z,w*0.55,1.4,d*0.5,"c1c9bf")
	block(x+w*0.28,h/2,z,w*0.18,h,d+0.38,ORANGE)
	for j in 4:
		block(x,h/2,z+d*(0.15+j*0.06),w+0.48,h,0.24,"e2a566")

func decorate():
	var env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("185eac")
	sky.sky_horizon_color=Color("c1eafb")
	sky.sky_curve=0.19
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c6def4")
	env.ambient_light_energy=0.35
	env.fog_enabled=true
	env.fog_sky_affect=0.12
	env.fog_density=0.0016
	env.fog_light_color=Color("c5e5f2")
	get_viewport().world_3d.environment=env
	sun.light_color=Color("fff3db")
	sun.light_energy=0.57
	sun.shadow_normal_bias=0.8
	var rng=RandomNumberGenerator.new()
	rng.seed=15
	block(0,-1.6,0,740,0.2,740,"229ab0")
	for i in 30:
		var a=i*2.4
		var dist=rng.randf_range(110,210)
		var h=rng.randf_range(18,65)
		round_part(Vector3(cos(a)*dist,-5,sin(a)*dist),rng.randf_range(42,85),6,h*1.7,["60889a","507f8a","638990"][i%3],8)
	for i in 65:
		block(rng.randf_range(-80,80),-1.48,rng.randf_range(-85,85),rng.randf_range(1,6),0.02,0.18,"91dcd4")
	# East breakwater lighthouse
	round_part(Vector3(48,-1,-9),10,7,4,"596e74")
	for i in 5:
		round_part(Vector3(48,2.5+i*3,-9),3-i*0.3,2.7-i*0.3,3,WHITE if i%2==0 else ORANGE)
	round_part(Vector3(48,16,-9),2.6,2.6,0.55,INK).name="Beacon"
	round_part(Vector3(48,17.3,-9),1.52,1.52,2.2,"ffe295")
	round_part(Vector3(48,19,-9),2,0.15,1.6,ORANGE)
	# Streets and waterfront
	for j in range(-28,30,4):
		block(j,0.002,0,0.025,0.003,60,"919a9b")
		block(0,0.002,j,60,0.003,0.025,"919a9b")
	block(0,0.005,0,14,0.01,60,"50606b")
	for side in [-1,1]:
		block(6.6*side,0.015,0,0.09,0.012,60,WHITE)
		for i in range(-29,30,2):
			block(7*side,0.06,i,0.26,0.12,1.97,"e8e0cd")
		for x in [30*side]:
			block(x,0.56,0,0.14,1.12,60,INK,true)
			block(0,0.56,x,60,1.12,0.14,INK,true)
		for z in [-24,-15,-6,5,15,24]:
			var x=side*7.65
			block(x,2.5,z,0.13,5,0.13,INK,true)
			block(x-side*0.55,5,z,1.22,0.14,0.25,INK)
			block(x-side*0.75,4.91,z,0.78,0.05,0.23,WHITE)
			block(x+side*0.62,3.55,z,1.08,2.48,0.08,TEAL if side==1 else ORANGE)
			letter("B",x+side*0.62,4.23,z+0.05,0.88)
			for i in 3: block(x+side*0.62,2.6+0.14*i,z+0.05,1.08,0.055,0.01,WHITE)
	for z in range(7,30,3): block(0,0.019,z,0.11,0.015,1.6,"ffcf62")
	for x in range(-6,7): block(x,0.018,5.8,0.57,0.01,1.85,"e8e6d7")
	building(-17,10,10,15,3)
	building(-20,-11,16,17,5)
	building(-19,24,15,9,2)
	building(16,-22,13,11,3)
	building(20,23,14,10,2)
	for i in 10:
		var h=14+i%5*4
		block(-42-i%3*12,h/2,-38+i*10,9,h,9,"537484")
		block(-42-i%3*12,h,-38+i*10,9.3,0.6,9.3,WHITE)
	for z in [-23,-14,-6,4,12,21,27]:
		for x in [-9.7,11.3,25]:
			if x>0 and z in [-14,-6]: continue
			if z==21 and x==25: continue
			block(x,0.24,z,2.6,0.48,4.8,"eee8d8",true)
			block(x,0.51,z,2.4,0.08,4.6,"72a44f")
			tree(x,z,rng.randf_range(4.4,7.6))
	for z in [-10,0,8,16]:
		block(18,0.3,z,3.2,0.6,0.85,INK,true)
		for i in 4: block(18,0.63,z-0.36+i*0.24,3.4,0.08,0.21,"d09152")
		block(18,0.99,z-0.39,3.4,0.55,0.12,"c5824c",true)
	# Traversal lanes
	block(0,1.5,-0.46,1.96,3,7.1,INK,true)
	block(0,3.5,2.81,1.96,1.4,0.55,ORANGE,true)
	letter("01",0,3.52,3.1,1.09)
	letter("LOOKOUT",0,2.42,3.1,0.32)
	for i in range(3):
		block(0,1.85-i*0.12,3.1,1.28,0.035,0.02,WHITE)
	for x in [-5.12,5.12]:
		block(x,1.5,-0.53,0.24,0.2,sqrt(58),INK,true,atan(3.0/7))
		block(x,1.62,-0.5,0.27,0.09,sqrt(58),ORANGE,false,atan(3.0/7))
	for i in 16:
		block(-3,(i+1)*3.0/16,3-i*7.0/16,3.99,0.042,0.055,ORANGE)
	for x in [1.19,4.81]: block(x,1.62,-0.5,0.12,0.024,sqrt(58),TEAL,false,atan(3.0/7))
	for x in [-3,3]:
		for side in [-1,1]:
			block(x+side*0.26,0.03,4,0.19,0.01,0.91,WHITE).rotation.y=side*0.77
	for i in range(-7,8,2):
		block(i,3.55,-13.8,0.1,1.1,0.1,INK)
	block(0,4.1,-13.8,14,0.12,0.12,INK)
	collider(Vector3(0,3.55,-13.8),Vector3(14,1.1,0.12))
	# East obstacle lane
	for i in 4:
		var h = 0.3+i*0.14
		block(15,h/2,10-4*i,2.8,h,1.1,TEAL,true)
		block(15,h,10-4*i,2.84,0.08,1.13,WHITE)
	letter("02    /    JUMP",15,0.16,10.56,0.21)
	for x in [20,23]: block(x,0.72,4,0.32,1.44,3,INK,true)
	block(21.5,1.55,4,3.32,0.32,3,ORANGE,true)
	letter("03    /    CROUCH",21.5,1.55,5.52,0.23)

# Merge static geometry per material to keep draw calls independent of prop count.
func batch():
	var groups={}
	for m in get_children():
		if not m is MeshInstance3D or m.name=="Beacon": continue
		var mat=m.material_override
		if not groups.has(mat): groups[mat]=SurfaceTool.new()
		groups[mat].append_from(m.mesh,0,m.transform)
		m.free()
	for mat in groups:
		var mi=MeshInstance3D.new()
		mi.mesh=groups[mat].commit()
		var fast=ShaderMaterial.new()
		fast.shader=preload("res://fast.gdshader")
		fast.set_shader_parameter("base_color",mat.albedo_color)
		batches.append([mi,fast,mat])
		mi.material_override=mat
		add_child(mi)
