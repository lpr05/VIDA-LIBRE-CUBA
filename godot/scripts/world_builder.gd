extends Node3D
## Primera zona de VIDA LIBRE: CUBA: tramo costero inspirado en el Malecon habanero.
## Blockout optimizado para Android; los modelos fotorealistas se integraran aparte.

const FACADE := [Color("#d8c7a8"), Color("#d7b6a0"), Color("#c7c1a8"), Color("#b8c7c0"), Color("#e0d0ae")]
const CAR_RED := Color("#8f3029")
const ROAD_MIN_X := -73.0
const ROAD_MAX_X := 73.0
var traffic_cars: Array[Node3D] = []
var traffic_speeds: Array[float] = []

func _ready() -> void:
	_build_coast()
	_build_malecon()
	_build_havana_block()
	_build_classic_cars()
	_build_street_details()
	_build_pedestrians()

func _process(delta: float) -> void:
	# Trafico sencillo y continuo: los almendrones recorren la avenida y reaparecen
	# al otro extremo para mantener movimiento sin fisicas costosas en Android.
	for i in range(traffic_cars.size()):
		var car := traffic_cars[i]
		if not is_instance_valid(car):
			continue
		car.position.x += traffic_speeds[i] * delta
		if car.position.x > ROAD_MAX_X:
			car.position.x = ROAD_MIN_X
		elif car.position.x < ROAD_MIN_X:
			car.position.x = ROAD_MAX_X

func _material(color: Color, roughness := 0.88) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var item := MeshInstance3D.new()
	item.name = label
	item.position = pos
	item.mesh = mesh
	item.material_override = _material(color)
	parent.add_child(item)
	return item

func _cylinder(parent: Node3D, label: String, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var item := MeshInstance3D.new()
	item.name = label
	item.position = pos
	item.mesh = mesh
	item.material_override = _material(color)
	parent.add_child(item)
	return item

func _build_coast() -> void:
	_box(self, "Mar_Caribe", Vector3(0, -0.45, -47), Vector3(150, 0.3, 42), Color("#247b9b"))
	_box(self, "Franja_agua_lejana", Vector3(0, -0.55, -68), Vector3(150, 0.2, 18), Color("#185c7d"))
	_box(self, "Paseo_Malecon", Vector3(0, 0.0, -20), Vector3(150, 0.25, 8), Color("#b7aa91"))
	_box(self, "Avenida_Malecon", Vector3(0, 0.02, -7), Vector3(150, 0.12, 15), Color("#3d4140"))
	_box(self, "Acera_ciudad", Vector3(0, 0.12, 4), Vector3(150, 0.24, 7), Color("#b9ad9b"))
	for x in range(-72, 73, 12):
		_box(self, "Linea_carril", Vector3(x, 0.1, -7), Vector3(5, 0.025, 0.13), Color("#e4d9b9"))

func _build_malecon() -> void:
	_box(self, "Muro_del_Malecon", Vector3(0, 1.05, -24.2), Vector3(150, 1.9, 0.8), Color("#c7c0ad"))
	_box(self, "Borde_superior_muro", Vector3(0, 2.05, -24.2), Vector3(150, 0.16, 1.0), Color("#ded5c1"))
	for x in range(-70, 71, 10):
		var lamp := Node3D.new()
		lamp.position = Vector3(x, 0.2, -17.0)
		add_child(lamp)
		_cylinder(lamp, "Farola_base", Vector3(0, 0.7, 0), 0.13, 1.4, Color("#303638"))
		_cylinder(lamp, "Farola_poste", Vector3(0, 2.1, 0), 0.055, 2.8, Color("#303638"))
		_box(lamp, "Farola_brazo", Vector3(0.35, 3.45, 0), Vector3(0.8, 0.07, 0.07), Color("#303638"))
		var bulb := SphereMesh.new()
		bulb.radius = 0.16
		bulb.height = 0.25
		var light := MeshInstance3D.new()
		light.mesh = bulb
		light.position = Vector3(0.7, 3.4, 0)
		light.material_override = _material(Color("#f4e5b5"), 0.35)
		lamp.add_child(light)

func _build_havana_block() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1940
	for i in range(10):
		var x := -63.0 + float(i) * 14.0
		var width := rng.randf_range(10.0, 13.0)
		var floors := rng.randi_range(3, 5)
		var height := float(floors) * 3.1
		var depth := rng.randf_range(10.0, 15.0)
		var building := Node3D.new()
		building.name = "Edificio_habanero_%02d" % (i + 1)
		building.position = Vector3(x, 0, 12)
		add_child(building)
		var facade: Color = FACADE[i % FACADE.size()]
		_box(building, "Fachada", Vector3(0, height / 2.0, 0), Vector3(width, height, depth), facade)
		_box(building, "Cornisa", Vector3(0, height + 0.12, 0), Vector3(width + 0.5, 0.25, depth + 0.4), Color("#e2d5bd"))
		_box(building, "Zocalo", Vector3(0, 0.65, -depth / 2.0 - 0.04), Vector3(width, 1.3, 0.12), Color("#8e8171"))
		for floor in range(floors):
			for col in range(3):
				var wx := -width * 0.32 + float(col) * width * 0.32
				var wy := 1.9 + float(floor) * 3.1
				_box(building, "Hueco_ventana", Vector3(wx, wy, -depth / 2.0 - 0.09), Vector3(1.45, 1.85, 0.12), Color("#3c5960"))
				_box(building, "Marco_ventana", Vector3(wx, wy, -depth / 2.0 - 0.17), Vector3(1.62, 2.02, 0.08), Color("#eee0c6"))
				_box(building, "Balcon", Vector3(wx, wy - 0.15, -depth / 2.0 - 0.55), Vector3(2.0, 0.12, 0.85), Color("#a7a49a"))
				for rail in range(5):
					_cylinder(building, "Baranda", Vector3(wx - 0.75 + rail * 0.375, wy + 0.28, -depth / 2.0 - 0.92), 0.025, 0.65, Color("#343a3b"))
		_box(building, "Portal", Vector3(0, 1.25, -depth / 2.0 - 0.12), Vector3(2.0, 2.5, 0.18), Color("#4e392e"))

func _build_classic_cars() -> void:
	_make_car(Vector3(-24, 0.2, -4.0), 0.0, CAR_RED, "Chevrolet_1950", 7.0)
	_make_car(Vector3(10, 0.2, -10.0), PI, Color("#d6c9a4"), "Almendron_crema", -5.5)
	_make_car(Vector3(43, 0.2, -4.0), 0.0, Color("#315b76"), "Chevrolet_azul", 6.0)

func _make_car(pos: Vector3, turn: float, paint: Color, label: String, speed: float) -> void:
	var car := Node3D.new()
	car.name = label
	car.position = pos
	car.rotation.y = turn
	add_child(car)
	traffic_cars.append(car)
	traffic_speeds.append(speed)
	_box(car, "Carroceria", Vector3(0, 0.85, 0), Vector3(4.5, 1.0, 2.0), paint)
	_box(car, "Capo", Vector3(1.35, 1.28, 0), Vector3(1.55, 0.22, 1.9), paint)
	_box(car, "Cabina", Vector3(-0.45, 1.55, 0), Vector3(2.2, 0.85, 1.72), paint)
	_box(car, "Cristal_delantero", Vector3(0.67, 1.58, 0), Vector3(0.04, 0.65, 1.42), Color("#83b5c1"))
	_box(car, "Cristal_trasero", Vector3(-1.55, 1.58, 0), Vector3(0.04, 0.62, 1.42), Color("#83b5c1"))
	for side in [-1.0, 1.0]:
		_box(car, "Ventana_lateral", Vector3(-0.45, 1.58, side * 0.88), Vector3(1.65, 0.58, 0.04), Color("#719eaa"))
		for axle in [-1.45, 1.45]:
			var wheel := CylinderMesh.new()
			wheel.top_radius = 0.42
			wheel.bottom_radius = 0.42
			wheel.height = 0.22
			var w := MeshInstance3D.new()
			w.mesh = wheel
			w.rotation.z = PI / 2.0
			w.position = Vector3(axle, 0.48, side * 1.0)
			w.material_override = _material(Color("#202326"))
			car.add_child(w)
	_box(car, "Parachoques_delantero", Vector3(2.28, 0.65, 0), Vector3(0.15, 0.18, 2.1), Color("#b7b7ae"))
	_box(car, "Parachoques_trasero", Vector3(-2.28, 0.65, 0), Vector3(0.15, 0.18, 2.1), Color("#b7b7ae"))

func _build_street_details() -> void:
	for x in range(-60, 61, 18):
		var bench := Node3D.new()
		bench.position = Vector3(x, 0.25, -18.0)
		add_child(bench)
		_box(bench, "Asiento", Vector3(0, 0.55, 0), Vector3(2.2, 0.12, 0.55), Color("#76513b"))
		_box(bench, "Respaldo", Vector3(0, 0.95, -0.22), Vector3(2.2, 0.65, 0.12), Color("#76513b"))
	for x in range(-55, 56, 22):
		_cylinder(self, "Palmera_tronco", Vector3(x, 2.0, 6.0), 0.28, 4.0, Color("#806044"))
		var crown := SphereMesh.new()
		crown.radius = 1.7
		crown.height = 1.0
		var leaves := MeshInstance3D.new()
		leaves.mesh = crown
		leaves.position = Vector3(x, 4.2, 6.0)
		leaves.material_override = _material(Color("#47734a"))
		add_child(leaves)

func _build_pedestrians() -> void:
	var shirts := [Color("#b34e42"), Color("#3c7894"), Color("#a58a43"), Color("#567a50")]
	var skins := [Color("#9b6247"), Color("#c58a65"), Color("#714b39"), Color("#d19b73")]
	# Ocho vecinos con recorridos cortos por el paseo; sus pausas y giros
	# evitan que todos parezcan caminar en fila.
	for i in range(8):
		var p := CharacterBody3D.new()
		p.name = "Peaton_%02d" % (i + 1)
		var start := Vector3(-31.0 + float(i) * 9.0, 0.2, -17.0 if i % 2 == 0 else -21.0)
		p.position = start
		p.set_script(load("res://scripts/pedestrian.gd"))
		var side_step := 3.0 if i % 2 == 0 else -3.0
		p.set("patrol_points", [start, start + Vector3(3.0, 0, 0), start + Vector3(3.0, 0, side_step), start + Vector3(-2.0, 0, side_step)])
		var visual := Node3D.new()
		visual.name = "Visual"
		visual.set_script(load("res://scripts/player_visual.gd"))
		visual.set("shirt_color", shirts[i % shirts.size()])
		visual.set("skin_color", skins[i % skins.size()])
		p.add_child(visual)
		var collision := CollisionShape3D.new()
		collision.position = Vector3(0, 0.9, 0)
		var shape := CapsuleShape3D.new()
		shape.radius = 0.3
		shape.height = 1.8
		collision.shape = shape
		p.add_child(collision)
		add_child(p)
