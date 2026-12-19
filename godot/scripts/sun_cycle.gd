extends DirectionalLight3D
## Sun direction and intensity follow the accelerated in-game clock.\n## This remains deliberately lightweight for Android Compatibility rendering.

@export var simulation_path: NodePath = NodePath("../WorldSimulation")
var simulation: Node

func _ready() -> void:
	simulation = get_node_or_null(simulation_path)

func _process(_delta: float) -> void:
	if simulation == null:
		return
	var phase: float = float(simulation.get("world_minutes")) / 1440.0
	var daylight: float = clamp(sin((phase - 0.25) * TAU), 0.0, 1.0)
	rotation.x = deg_to_rad(90.0 - phase * 360.0)
	light_energy = lerp(0.12, 1.15, daylight)
	light_color = Color(0.48, 0.55, 0.78).lerp(Color(1.0, 0.98, 0.92), daylight)
	shadow_enabled = daylight > 0.08
