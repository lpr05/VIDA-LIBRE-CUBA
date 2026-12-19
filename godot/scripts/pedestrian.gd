extends CharacterBody3D
## Lightweight pedestrian that walks a short loop around the neighborhood.

@export var patrol_points: Array[Vector3] = []
@export var walk_speed := 1.25
@export var gravity := 22.0
var target_index := 0
var pause_left := 0.0
@onready var visual: Node3D = $Visual

func _physics_process(delta: float) -> void:
	if pause_left > 0.0:
		pause_left -= delta
		velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
		if not is_on_floor():
			velocity.y -= gravity * delta
		move_and_slide()
		if visual.has_method("animate_motion"):
			visual.animate_motion(false, delta, false)
		return
	if patrol_points.is_empty():
		return
	var target := patrol_points[target_index]
	var direction := target - global_position
	direction.y = 0.0
	if direction.length() < 0.7:
		target_index = (target_index + 1) % patrol_points.size()
		pause_left = randf_range(0.8, 2.5)
		return
	direction = direction.normalized()
	velocity.x = direction.x * walk_speed
	velocity.z = direction.z * walk_speed
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()
	visual.rotation.y = lerp_angle(visual.rotation.y, atan2(direction.x, direction.z), 7.0 * delta)
	if visual.has_method("animate_motion"):
		visual.animate_motion(true, delta, false)
