extends Node3D
## Procedural Cuban neighborhood blockout with physical walls and enterable interiors.

const ROAD_WIDTH := 12.0
const HOUSE_COLORS := [
	Color("#d6a36f"), Color("#d7c6a4"), Color("#a9c4b2"),
	Color("#d28c83"), Color("#b7b2d0"), Color("#e0cf83")
]

func _ready() -> void:
	_build_roads()
	_build_block(Vector3(-23, 0, -23), 0)
	_build_block(Vector3(23, 0, -23), 1)
	_build_block(Vector3(-23, 0, 23), 2)
	_build_block(Vector3(23, 0, 23), 3)
	_build_bodega(Vector3(0, 0, -22))
	_build_trees()
	_build_pedestrians()

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material

func _box(parent: Node3D, label: String, pos: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var item := MeshInstance3D.new()
	item.name = label
	item.mesh = mesh
	item.position = pos
	item.material_override = _mat(color)
	parent.add_child(item)
	return item

func _solid_wall(parent: Node3D, label: String, pos: Vector3, dimensions: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	body.position = pos
	parent.add_child(body)
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = _mat(color)
	body.add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)

func _build_roads() -> void:
	_box(self, "Calle_Principal", Vector3(0, 0.015, 0), Vector3(120, 0.03, ROAD_WIDTH), Color("#454746"))
	_box(self, "Calle_Cruzada", Vector3(0, 0.02, 0), Vector3(ROAD_WIDTH, 0.04, 120), Color("#454746"))
	for side in [-1.0, 1.0]:
		_box(self, "Acera", Vector3(side * 9.0, 0.12, 0), Vector3(5, 0.24, 120), Color("#b7ad99"))
		_box(self, "Acera", Vector3(0, 0.12, side * 9.0), Vector3(120, 0.24, 5), Color("#b7ad99"))

func _build_block(center: Vector3, seed: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed + 41
	for i in range(4):
		var x := center.x + (i % 2) * 12.0 - 6.0
		var z := center.z + int(i / 2) * 12.0 - 6.0
		var width := rng.randf_range(8.0, 10.0)
		var depth := rng.randf_range(8.0, 10.0)
		var height := rng.randf_range(5.0, 6.0)
		var house := Node3D.new()
		house.name = "Casa_%02d" % (seed * 4 + i + 1)
		house.position = Vector3(x, 0, z)
		house.set_script(load("res://scripts/building.gd"))
		add_child(house)
		var facade_color: Color = HOUSE_COLORS[(seed + i) % HOUSE_COLORS.size()]
		# Floor and a simple interior layout.
		_solid_wall(house, "PisoInterior", Vector3(0, 0.12, 0), Vector3(width - 0.3, 0.24, depth - 0.3), Color("#b9a58a"))
		_solid_wall(house, "ParedTrasera", Vector3(0, height / 2.0, -depth / 2.0), Vector3(width, height, 0.25), facade_color)
		_solid_wall(house, "ParedIzquierda", Vector3(-width / 2.0, height / 2.0, 0), Vector3(0.25, height, depth), facade_color)
		_solid_wall(house, "ParedDerecha", Vector3(width / 2.0, height / 2.0, 0), Vector3(0.25, height, depth), facade_color)
		var side_width := (width - 1.55) / 2.0
		_solid_wall(house, "FachadaIzquierda", Vector3(-(1.55 + side_width) / 2.0, height / 2.0, depth / 2.0), Vector3(side_width, height, 0.25), facade_color)
		_solid_wall(house, "FachadaDerecha", Vector3((1.55 + side_width) / 2.0, height / 2.0, depth / 2.0), Vector3(side_width, height, 0.25), facade_color)
		_solid_wall(house, "Dintel", Vector3(0, height - 0.5, depth / 2.0), Vector3(1.55, 1.0, 0.25), facade_color)
		_box(house, "Techo", Vector3(0, height + 0.3, 0), Vector3(width + 0.4, 0.5, depth + 0.4), Color("#8b5544"))
		var hinge := Node3D.new()
		hinge.name = "DoorPivot"
		hinge.position = Vector3(-0.68, 1.25, depth / 2.0 + 0.04)
		house.add_child(hinge)
		_box(hinge, "Puerta", Vector3(0.68, 0, 0), Vector3(1.36, 2.5, 0.12), Color("#5a392b"))
		house.set("door_path", NodePath("DoorPivot"))
		house.set("interior_position", house.global_position + Vector3(0, 0.2, 0))
		house.set("exit_position", house.global_position + Vector3(0, 0.2, depth / 2.0 + 2.0))
		for window_x in [-2.5, 2.5]:
			_box(house, "Ventana", Vector3(window_x, 2.7, depth / 2.0 + 0.15), Vector3(1.45, 1.2, 0.08), Color("#6f9eaa"))
		_box(house, "Mesa", Vector3(1.7, 0.9, -1.2), Vector3(1.5, 0.12, 0.9), Color("#76513b"))
		_box(house, "Sofa", Vector3(-1.7, 0.55, -1.1), Vector3(2.0, 0.75, 0.85), Color("#54716b"))

func _build_bodega(pos: Vector3) -> void:
	var shop := Node3D.new()
	shop.name = "Bodega"
	shop.position = pos
	shop.set_script(load("res://scripts/building.gd"))
	add_child(shop)
	_solid_wall(shop, "Piso", Vector3(0, 0.12, 0), Vector3(9.5, 0.24, 7.5), Color("#b9a58a"))
	var wall_color := Color("#d9c49b")
	_solid_wall(shop, "ParedTrasera", Vector3(0, 3, -4), Vector3(10, 6, 0.25), wall_color)
	_solid_wall(shop, "ParedIzquierda", Vector3(-5, 3, 0), Vector3(0.25, 6, 8), wall_color)
	_solid_wall(shop, "ParedDerecha", Vector3(5, 3, 0), Vector3(0.25, 6, 8), wall_color)
	_solid_wall(shop, "FachadaIzquierda", Vector3(-3.1, 3, 4), Vector3(3.8, 6, 0.25), wall_color)
	_solid_wall(shop, "FachadaDerecha", Vector3(3.1, 3, 4), Vector3(3.8, 6, 0.25), wall_color)
	_box(shop, "Techo", Vector3(0, 6.2, 0), Vector3(10.4, 0.4, 8.4), Color("#9a5545"))
	var hinge := Node3D.new()
	hinge.name = "DoorPivot"
	hinge.position = Vector3(-0.68, 1.25, 4.05)
	shop.add_child(hinge)
	_box(hinge, "Puerta", Vector3(0.68, 0, 0), Vector3(1.36, 2.5, 0.12), Color("#5a392b"))
	shop.set("door_path", NodePath("DoorPivot"))
	shop.set("interior_position", shop.global_position + Vector3(0, 0.2, 0))
	shop.set("exit_position", shop.global_position + Vector3(0, 0.2, 6.0))
	_box(shop, "Mostrador", Vector3(0, 1.0, 2.2), Vector3(5, 1.5, 0.5), Color("#76513b"))
	_box(shop, "Letrero", Vector3(0, 5.0, 4.18), Vector3(5.5, 0.8, 0.15), Color("#f0dfb4"))

func _build_trees() -> void:
	for pos in [Vector3(-13,0,-14), Vector3(13,0,-14), Vector3(-13,0,14), Vector3(13,0,14), Vector3(-38,0,0), Vector3(38,0,0)]:
		var tree := Node3D.new()
		tree.position = pos
		add_child(tree)
		_box(tree, "Tronco", Vector3(0, 1.5, 0), Vector3(0.55, 3, 0.55), Color("#76513b"))
		var crown := SphereMesh.new()
		crown.radius = 2.2
		crown.height = 4.4
		var leaves := MeshInstance3D.new()
		leaves.mesh = crown
		leaves.position = Vector3(0, 4, 0)
		leaves.material_override = _mat(Color("#47734a"))
		tree.add_child(leaves)

func _build_pedestrians() -> void:
	var shirt_colors := [Color("#b34e42"), Color("#3c7894"), Color("#a58a43"), Color("#567a50")]
	var skin_colors := [Color("#9b6247"), Color("#c58a65"), Color("#714b39"), Color("#d19b73")]
	var routes := [
		[Vector3(-5, 0.2, -7), Vector3(5, 0.2, -7), Vector3(5, 0.2, 7), Vector3(-5, 0.2, 7)],
		[Vector3(-7, 0.2, 5), Vector3(-7, 0.2, -5), Vector3(7, 0.2, -5), Vector3(7, 0.2, 5)],
		[Vector3(-34, 0.2, -8), Vector3(-34, 0.2, 8)],
		[Vector3(34, 0.2, 8), Vector3(34, 0.2, -8)]
	]
	for i in range(routes.size()):
		var pedestrian := CharacterBody3D.new()
		pedestrian.name = "Vecino_%02d" % (i + 1)
		pedestrian.position = routes[i][0]
		pedestrian.set_script(load("res://scripts/pedestrian.gd"))
		pedestrian.set("patrol_points", routes[i])
		var visual := Node3D.new()
		visual.name = "Visual"
		visual.set_script(load("res://scripts/player_visual.gd"))
		visual.scale = Vector3(0.88, 0.88, 0.88)
		visual.set("shirt_color", shirt_colors[i])
		visual.set("skin_color", skin_colors[i])
		pedestrian.add_child(visual)
		var collision := CollisionShape3D.new()
		collision.position = Vector3(0, 0.9, 0)
		var shape := CapsuleShape3D.new()
		shape.radius = 0.3
		shape.height = 1.8
		collision.shape = shape
		pedestrian.add_child(collision)
		add_child(pedestrian)
