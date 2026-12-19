extends CharacterBody3D

@export var walk_speed := 5.0
@export var run_speed := 8.0
@export var acceleration := 18.0
@export var gravity := 22.0
@onready var camera_pivot: Node3D = $CameraPivot
@onready var visual: Node3D = $Visual
var mobile_controls: Control
var active_building: Node3D
var mobile_running := false

func _ready() -> void:
	add_to_group("player_character")
	call_deferred("_bind_mobile_controls")

func _bind_mobile_controls() -> void:
	mobile_controls = get_tree().get_first_node_in_group("mobile_controls")

func _physics_process(delta: float) -> void:
	var input_vector := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
	)
	if mobile_controls and mobile_controls.has_method("get_move_vector"):
		var touch_vector: Vector2 = mobile_controls.get_move_vector()
		input_vector += Vector2(touch_vector.x, -touch_vector.y)
	input_vector = input_vector.limit_length(1.0)

	var forward := -camera_pivot.global_basis.z
	var right := camera_pivot.global_basis.x
	forward.y = 0
	right.y = 0
	forward = forward.normalized()
	right = right.normalized()
	var direction := (right * input_vector.x + forward * input_vector.y).normalized()
	var running := Input.is_action_pressed("run") or mobile_running
	var speed := run_speed if running else walk_speed
	if direction.length() > 0.05:
		velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
		visual.rotation.y = lerp_angle(visual.rotation.y, atan2(direction.x, direction.z), 10.0 * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	if visual.has_method("animate_motion"):
		visual.animate_motion(direction.length() > 0.05, delta, running)

func set_mobile_running(enabled: bool) -> void:
	mobile_running = enabled

func rotate_camera(relative: Vector2) -> void:
	camera_pivot.rotate_y(-relative.x * 0.005)
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - relative.y * 0.003, -0.8, 0.25)

func interact_nearby() -> String:
	if active_building and is_instance_valid(active_building):
		var result: String = str(active_building.call("interact", self))
		if active_building.get("occupied_player") != self:
			active_building = null
		return result
	var closest: Node3D
	var closest_distance := 4.5
	for candidate in get_tree().get_nodes_in_group("enterable_buildings"):
		if not is_instance_valid(candidate):
			continue
		var distance: float = global_position.distance_to(candidate.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest = candidate
	if closest:
		active_building = closest
		return str(closest.call("interact", self))
	return "No hay ninguna puerta cerca."

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		interact_nearby()
	elif event is InputEventScreenDrag and event.position.x > get_viewport().size.x * 0.4:
		camera_pivot.rotate_y(-event.relative.x * 0.005)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - event.relative.y * 0.003, -0.8, 0.25)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_pivot.rotate_y(-event.relative.x * 0.005)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - event.relative.y * 0.003, -0.8, 0.25)
