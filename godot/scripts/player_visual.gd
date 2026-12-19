extends Node3D
## Procedural low-poly human placeholder. Replace with a rigged character asset later.

@export var shirt_color := Color("#426b8b")
@export var pants_color := Color("#26394d")
@export var skin_color := Color("#b87955")
@export var hair_color := Color("#292522")

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var phase := 0.0
var body: MeshInstance3D

func _ready() -> void:
	_add_capsule("Torso", Vector3(0, 1.12, 0), 0.27, 0.72, shirt_color)
	_add_sphere("Cabeza", Vector3(0, 1.83, 0), 0.23, skin_color)
	_add_capsule("Pelo", Vector3(0, 2.00, -0.035), 0.235, 0.18, hair_color)
	left_arm = _limb("BrazoIzquierdo", Vector3(-0.34, 1.42, 0), skin_color)
	right_arm = _limb("BrazoDerecho", Vector3(0.34, 1.42, 0), Color("#b87955"))
	left_leg = _limb("PiernaIzquierda", Vector3(-0.14, 0.62, 0), pants_color)
	right_leg = _limb("PiernaDerecha", Vector3(0.14, 0.62, 0), Color("#26394d"))

func _add_capsule(label: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	_add_mesh(label, pos, mesh, color)

func _add_sphere(label: String, pos: Vector3, radius: float, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	_add_mesh(label, pos, mesh, color)

func _add_mesh(label: String, pos: Vector3, mesh: Mesh, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = label
	item.position = pos
	item.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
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
	mesh.height = 0.72
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.position.y = -0.30
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	item.material_override = material
	pivot.add_child(item)
	return pivot

func animate_motion(moving: bool, delta: float, running: bool) -> void:
	if moving:
		phase += delta * (13.0 if running else 8.0)
		var swing := sin(phase) * (0.72 if running else 0.48)
		left_arm.rotation.x = swing
		right_arm.rotation.x = -swing
		left_leg.rotation.x = -swing
		right_leg.rotation.x = swing
		position.y = abs(sin(phase * 2.0)) * (0.07 if running else 0.025)
	else:
		left_arm.rotation.x = move_toward(left_arm.rotation.x, 0.0, delta * 5.0)
		right_arm.rotation.x = move_toward(right_arm.rotation.x, 0.0, delta * 5.0)
		left_leg.rotation.x = move_toward(left_leg.rotation.x, 0.0, delta * 5.0)
		right_leg.rotation.x = move_toward(right_leg.rotation.x, 0.0, delta * 5.0)
		position.y = move_toward(position.y, 0.0, delta * 0.2)
