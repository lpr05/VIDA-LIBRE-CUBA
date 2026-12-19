extends Node3D
## Modelo humano provisional con proporciones mas naturales y ropa separada.
## El personaje final con rostro y animacion realistas requiere un modelo 3D riggeado.

@export var shirt_color := Color("#426b8b")
@export var pants_color := Color("#26394d")
@export var skin_color := Color("#b87955")
@export var hair_color := Color("#292522")

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var phase := 0.0

func _ready() -> void:
	_add_capsule("Torso_camiseta", Vector3(0, 1.18, 0), 0.29, 0.78, shirt_color)
	_add_capsule("Cuello", Vector3(0, 1.68, 0), 0.105, 0.22, skin_color)
	_add_sphere("Cabeza", Vector3(0, 1.91, 0), Vector3(0.235, 0.29, 0.22), skin_color)
	_add_sphere("Pelo", Vector3(0, 2.105, -0.025), Vector3(0.245, 0.14, 0.235), hair_color)
	_add_sphere("Oreja_izquierda", Vector3(-0.235, 1.92, 0), Vector3(0.055, 0.085, 0.045), skin_color)
	_add_sphere("Oreja_derecha", Vector3(0.235, 1.92, 0), Vector3(0.055, 0.085, 0.045), skin_color)
	_add_sphere("Nariz", Vector3(0, 1.91, 0.215), Vector3(0.045, 0.065, 0.07), skin_color)
	_add_capsule("Pierna_pantalon_izq", Vector3(-0.14, 0.62, 0), 0.135, 0.78, pants_color)
	_add_capsule("Pierna_pantalon_der", Vector3(0.14, 0.62, 0), 0.135, 0.78, pants_color)
	_add_box("Zapato_izquierdo", Vector3(-0.14, 0.12, 0.09), Vector3(0.25, 0.18, 0.42), Color("#242321"))
	_add_box("Zapato_derecho", Vector3(0.14, 0.12, 0.09), Vector3(0.25, 0.18, 0.42), Color("#242321"))
	left_arm = _limb("BrazoIzquierdo", Vector3(-0.34, 1.43, 0), skin_color)
	right_arm = _limb("BrazoDerecho", Vector3(0.34, 1.43, 0), skin_color)
	_add_capsule("Manga_izquierda", Vector3(-0.34, 1.48, 0), 0.13, 0.32, shirt_color)
	_add_capsule("Manga_derecha", Vector3(0.34, 1.48, 0), 0.13, 0.32, shirt_color)

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_add_mesh(label, pos, mesh, color)

func _add_capsule(label: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	_add_mesh(label, pos, mesh, color)

func _add_sphere(label: String, pos: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	var item := _add_mesh(label, pos, mesh, color)
	item.scale = dimensions

func _add_mesh(label: String, pos: Vector3, mesh: Mesh, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = label
	item.position = pos
	item.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	item.material_override = material
	add_child(item)
	return item

func _limb(label: String, pos: Vector3, color: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = label
	pivot.position = pos
	add_child(pivot)
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.105
	mesh.height = 0.68
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position.y = -0.31
	item.material_override = _material(color)
	pivot.add_child(item)
	return pivot

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	return m

func animate_motion(moving: bool, delta: float, running: bool) -> void:
	if moving:
		phase += delta * (13.0 if running else 8.0)
		var swing := sin(phase) * (0.72 if running else 0.48)
		left_arm.rotation.x = swing
		right_arm.rotation.x = -swing
		position.y = abs(sin(phase * 2.0)) * (0.055 if running else 0.02)
	else:
		left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 5.0)
		right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 5.0)
		position.y = move_toward(position.y, 0.0, delta * 0.2)
