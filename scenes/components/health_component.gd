class_name HealthComponent
extends Node

signal health_changed(current: float, maximum: float)
signal damaged(amount: float, current: float)
signal healed(amount: float, current: float)
signal died()

@export var max_health: float = 100.0
@export var start_health: float = 100.0

var current_health: float = 0.0

func _ready() -> void:
	current_health = clampf(start_health, 0.0, max_health)
	health_changed.emit(current_health, max_health)
	died.connect(on_died)

func on_died():
	get_parent().queue_free()

func take_damage(amount: float) -> void:
	if amount <= 0.0 or not is_alive():
		return

	var applied: float = minf(amount, current_health)
	current_health -= applied
	damaged.emit(applied, current_health)
	health_changed.emit(current_health, max_health)

	if current_health <= 0.0:
		died.emit()

func heal(amount: float) -> void:
	if amount <= 0.0 or not is_alive():
		return

	var applied: float = minf(amount, max_health - current_health)
	current_health += applied
	healed.emit(applied, current_health)
	health_changed.emit(current_health, max_health)

func set_health(value: float) -> void:
	var previous: float = current_health
	current_health = clampf(value, 0.0, max_health)
	health_changed.emit(current_health, max_health)

	if current_health < previous:
		damaged.emit(previous - current_health, current_health)
	elif current_health > previous:
		healed.emit(current_health - previous, current_health)

	if current_health <= 0.0 and previous > 0.0:
		died.emit()

func reset() -> void:
	set_health(max_health)

func is_alive() -> bool:
	return current_health > 0.0

func get_health_ratio() -> float:
	if max_health <= 0.0:
		return 0.0
	return current_health / max_health
