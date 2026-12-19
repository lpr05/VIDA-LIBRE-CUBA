extends Node3D
## Simple enterable building with a visible door and a small interior.

@export var interior_position := Vector3.ZERO
@export var exit_position := Vector3.ZERO
@export var door_path: NodePath
var door: Node3D
var occupied_player: Node3D
var is_open := false

func _ready() -> void:
	add_to_group("enterable_buildings")
	call_deferred("_find_door")

func _find_door() -> void:
	door = get_node_or_null(door_path) as Node3D

func interact(player: Node3D) -> String:
	if occupied_player == player:
		player.global_position = exit_position
		occupied_player = null
		_close_door()
		return "Has salido del edificio."
	if occupied_player != null:
		return "Ahora mismo no puedes entrar."
	if player.global_position.distance_to(global_position) > 4.5:
		return "Acércate a la puerta."
	occupied_player = player
	player.global_position = interior_position
	_open_door()
	return "Has entrado. Pulsa INTERACTUAR para salir."

func _open_door() -> void:
	if door:
		is_open = true
		var tween := create_tween()
		tween.tween_property(door, "rotation:y", -1.35, 0.25)

func _close_door() -> void:
	if door:
		is_open = false
		var tween := create_tween()
		tween.tween_property(door, "rotation:y", 0.0, 0.25)
