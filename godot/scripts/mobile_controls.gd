extends Control

var move_vector := Vector2.ZERO
var active_touch := -1
var origin := Vector2.ZERO
var knob := Vector2.ZERO
const RADIUS := 76.0
var player: Node3D

func _ready() -> void:
	add_to_group("mobile_controls")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	player = get_tree().get_first_node_in_group("player_character")

func get_move_vector() -> Vector2:
	return move_vector

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < get_viewport_rect().size.x * 0.25 and active_touch == -1:
			active_touch = event.index
			origin = event.position
			knob = origin
			queue_redraw()
		elif not event.pressed and event.index == active_touch:
			active_touch = -1
			move_vector = Vector2.ZERO
			queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index == active_touch:
			var offset: Vector2 = event.position - origin
			knob = origin + offset.limit_length(RADIUS)
			move_vector = Vector2(offset.x / RADIUS, offset.y / RADIUS).limit_length(1.0)
			queue_redraw()
		elif event.position.x >= get_viewport_rect().size.x * 0.45 and player and player.has_method("rotate_camera"):
			player.rotate_camera(event.relative)

func _draw() -> void:
	if active_touch == -1:
		var base := Vector2(120, size.y - 125)
		draw_circle(base, RADIUS, Color(0.05, 0.08, 0.06, 0.18))
		draw_arc(base, RADIUS, 0, TAU, 48, Color(0.8, 0.9, 0.7, 0.45), 3.0)
	else:
		draw_circle(origin, RADIUS, Color(0.05, 0.08, 0.06, 0.28))
		draw_arc(origin, RADIUS, 0, TAU, 48, Color(0.8, 0.9, 0.7, 0.7), 3.0)
		draw_circle(knob, 28, Color(0.8, 0.9, 0.7, 0.8))
