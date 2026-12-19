extends CanvasLayer
## Lightweight mobile HUD for the prototype: in-game clock and electricity state.

var clock_label: Label
var power_label: Label
var simulation: Node

func _ready() -> void:
	clock_label = Label.new()
	clock_label.position = Vector2(20, 18)
	clock_label.add_theme_font_size_override("font_size", 22)
	clock_label.add_theme_color_override("font_color", Color.WHITE)
	clock_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	clock_label.add_theme_constant_override("shadow_offset_x", 2)
	clock_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(clock_label)

	power_label = Label.new()
	power_label.position = Vector2(20, 48)
	power_label.add_theme_font_size_override("font_size", 17)
	power_label.add_theme_color_override("font_color", Color("#e8f2d7"))
	add_child(power_label)

	simulation = get_tree().current_scene.get_node_or_null("WorldSimulation")
	if simulation:
		simulation.clock_changed.connect(_on_clock_changed)
		_refresh(simulation.world_day, int(simulation.world_minutes / 60), simulation.world_minutes % 60, simulation.power_on)

func _on_clock_changed(day: int, hour: int, minute: int, power_on: bool) -> void:
	_refresh(day, hour, minute, power_on)

func _refresh(day: int, hour: int, minute: int, power_on: bool) -> void:
	clock_label.text = "DÍA %d  ·  %02d:%02d" % [day, hour, minute]
	power_label.text = "⚡ CORRIENTE" if power_on else "🔌 APAGÓN"
	power_label.add_theme_color_override("font_color", Color("#d8f0b0") if power_on else Color("#ffbd8a"))
