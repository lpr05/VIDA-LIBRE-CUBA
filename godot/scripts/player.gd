extends CharacterBody3D

@export var walk_speed := 5.0
@export var run_speed := 8.0
@export var acceleration := 18.0
@export var gravity := 22.0
@onready var camera_pivot: Node3D = $CameraPivot
@onready var visual: Node3D = $Visual
var mobile_controls: Control

func _ready() -> void:
	mobile_controls = get_tree().get_first_node_in_group("mobile_controls")

func _physics_process(delta: float) -> void:
	var input_vector := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	if mobile_controls and mobile_controls.has_method("get_move_vector"):
		input_vector += mobile_controls.get_move_vector()
	input_vector = input_vector.limit_length(1.0)

	var forward := -camera_pivot.global_basis.z
	var right := camera_pivot.global_basis.x
	forward.y = 0
	right.y = 0
	forward = forward.normalized()
	right = right.normalized()
	var direction := (right * input_vector.x + forward * input_vector.y).normalized()

	var speed := run_speed if Input.is_action_pressed("run") else walk_speed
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

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag and event.position.x > get_viewport().size.x * 0.4:
		camera_pivot.rotate_y(-event.relative.x * 0.005)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - event.relative.y * 0.003, -0.8, 0.25)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		camera_pivot.rotate_y(-event.relative.x * 0.005)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - event.relative.y * 0.003, -0.8, 0.25)
