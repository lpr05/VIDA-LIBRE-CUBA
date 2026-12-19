extends Node
## 8 in-game work hours pass in about 5 real minutes.
signal clock_changed(day: int, hour: int, minute: int, power_on: bool)

const GAME_MINUTES_PER_REAL_SECOND := 96.0
var world_day := 1
var world_minutes := 8 * 60
var power_on := true
var outage_minutes_left := 0
var _minute_accumulator := 0.0

func _process(delta: float) -> void:
	_minute_accumulator += delta * GAME_MINUTES_PER_REAL_SECOND
	while _minute_accumulator >= 1.0:
		_minute_accumulator -= 1.0
		_tick_minute()

func _tick_minute() -> void:
	world_minutes += 1
	if outage_minutes_left > 0:
		outage_minutes_left -= 1
		if outage_minutes_left == 0:
			power_on = true
	if world_minutes >= 1440:
		world_minutes = 0
		world_day += 1
		_start_daily_outage()
	if world_minutes == 8 * 60 and outage_minutes_left == 0 and randf() < 0.65:
		_start_daily_outage()
	clock_changed.emit(world_day, int(world_minutes / 60), world_minutes % 60, power_on)

func _start_daily_outage() -> void:
	# Outages last 4–12 in-game hours, matching the agreed Cuba-inspired world rules.
	outage_minutes_left = randi_range(4 * 60, 12 * 60)
	power_on = false

func get_clock_text() -> String:
	return "DÍA %d · %02d:%02d" % [world_day, int(world_minutes / 60), world_minutes % 60]
