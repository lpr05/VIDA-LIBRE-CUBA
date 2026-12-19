extends CanvasLayer
## Mobile HUD: accelerated clock, blackout state and building interaction.

var clock_label: Label
var power_label: Label
var message_label: Label
var interact_button: Button
var run_button: Button
var simulation: Node
var player: Node3D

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

	message_label = Label.new()
	message_label.position = Vector2(20, 78)
	message_label.add_theme_font_size_override("font_size", 15)
	message_label.add_theme_color_override("font_color", Color("#fff2d5"))
	message_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	message_label.add_theme_constant_override("shadow_offset_x", 2)
	message_label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(message_label)

	interact_button = Button.new()
	interact_button.text = "INTERACTUAR"
	interact_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact_button.offset_left = -220
	interact_button.offset_top = -92
	interact_button.offset_right = -24
	interact_button.offset_bottom = -28
	interact_button.add_theme_font_size_override("font_size", 18)
	add_child(interact_button)
	interact_button.pressed.connect(_on_interact_pressed)

	run_button = Button.new()
	run_button.text = "CORRER"
	run_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	run_button.offset_left = 215
	run_button.offset_top = -92
	run_button.offset_right = 365
	run_button.offset_bottom = -28
	run_button.add_theme_font_size_override("font_size", 18)
	add_child(run_button)
	run_button.button_down.connect(_on_run_pressed)
	run_button.button_up.connect(_on_run_released)

	player = get_tree().current_scene.get_node_or_null("Player")
	simulation = get_tree().current_scene.get_node_or_null("WorldSimulation")
	if simulation:
		simulation.clock_changed.connect(_on_clock_changed)
		_refresh(simulation.world_day, int(simulation.world_minutes / 60), simulation.world_minutes % 60, simulation.power_on)

func _on_run_pressed() -> void:
	if player and player.has_method("set_mobile_running"):
		player.set_mobile_running(true)

func _on_run_released() -> void:
	if player and player.has_method("set_mobile_running"):
		player.set_mobile_running(false)

func _on_interact_pressed() -> void:
	if player and player.has_method("interact_nearby"):
		message_label.text = player.interact_nearby()

func _on_clock_changed(day: int, hour: int, minute: int, power_on: bool) -> void:
	_refresh(day, hour, minute, power_on)

func _refresh(day: int, hour: int, minute: int, power_on: bool) -> void:
	clock_label.text = "DÍA %d  ·  %02d:%02d" % [day, hour, minute]
	power_label.text = "⚡ CORRIENTE" if power_on else "🔌 APAGÓN"
	power_label.add_theme_color_override("font_color", Color("#d8f0b0") if power_on else Color("#ffbd8a"))
