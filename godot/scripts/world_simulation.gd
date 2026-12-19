extends Node
## Game time: 8 in-game work hours take about 5 real minutes.
## Electricity cycle: 3 in-game hours on, followed by a 4–12 hour blackout.
signal clock_changed(day: int, hour: int, minute: int, power_on: bool)

const GAME_MINUTES_PER_REAL_SECOND := 1.6
const POWER_ON_DURATION := 3 * 60
var world_day := 1
var world_minutes := 8 * 60
var power_on := true
var power_minutes_left := POWER_ON_DURATION
var outage_minutes_left := 0
var _minute_accumulator := 0.0

func _process(delta: float) -> void:
	_minute_accumulator += delta * GAME_MINUTES_PER_REAL_SECOND
	while _minute_accumulator >= 1.0:
		_minute_accumulator -= 1.0
		_tick_minute()

func _tick_minute() -> void:
	world_minutes += 1
	if power_on:
		power_minutes_left -= 1
		if power_minutes_left <= 0:
			_start_outage()
	else:
		outage_minutes_left -= 1
		if outage_minutes_left <= 0:
			power_on = true
			power_minutes_left = POWER_ON_DURATION

	if world_minutes >= 1440:
		world_minutes = 0
		world_day += 1
	clock_changed.emit(world_day, int(world_minutes / 60), world_minutes % 60, power_on)

func _start_outage() -> void:
	outage_minutes_left = randi_range(4 * 60, 12 * 60)
	power_on = false

func get_clock_text() -> String:
	return "DÍA %d · %02d:%02d" % [world_day, int(world_minutes / 60), world_minutes % 60]
