extends Node3D
## First playable blockout: a small Cuban neighborhood built from reusable primitives.
## Art assets will replace these placeholders as the project grows.

const ROAD_WIDTH := 12.0
const BLOCK_SIZE := 34.0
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

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material

func _box(parent: Node3D, label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var item := MeshInstance3D.new()
	item.name = label
	item.mesh = mesh
	item.position = pos
	item.material_override = _mat(color)
	parent.add_child(item)
	return item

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
		var height := rng.randf_range(5.0, 8.0)
		var house := Node3D.new()
		house.name = "Casa_%02d" % (seed * 4 + i + 1)
		house.position = Vector3(x, 0, z)
		add_child(house)
		_box(house, "Fachada", Vector3(0, height / 2.0 + 0.25, 0), Vector3(width, height, depth), HOUSE_COLORS[(seed + i) % HOUSE_COLORS.size()])
		_box(house, "Techo", Vector3(0, height + 0.5, 0), Vector3(width + 0.4, 0.5, depth + 0.4), Color("#8b5544"))
		_box(house, "Puerta", Vector3(0, 1.25, depth / 2.0 + 0.012), Vector3(1.15, 2.5, 0.08), Color("#5a392b"))
		for window_x in [-2.5, 2.5]:
			_box(house, "Ventana", Vector3(window_x, 2.7, depth / 2.0 + 0.02), Vector3(1.6, 1.25, 0.09), Color("#6f9eaa"))
		house.add_to_group("enterable_buildings")

func _build_bodega(pos: Vector3) -> void:
	var shop := Node3D.new()
	shop.name = "Bodega"
	shop.position = pos
	add_child(shop)
	_box(shop, "Local", Vector3(0, 3.0, 0), Vector3(10, 6, 8), Color("#d9c49b"))
	_box(shop, "Techo", Vector3(0, 6.2, 0), Vector3(10.4, 0.4, 8.4), Color("#9a5545"))
	_box(shop, "Mostrador", Vector3(0, 1.0, 4.05), Vector3(5, 1.5, 0.5), Color("#76513b"))
	_box(shop, "Letrero", Vector3(0, 5.0, 4.08), Vector3(5.5, 0.8, 0.15), Color("#f0dfb4"))
	shop.add_to_group("enterable_buildings")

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
