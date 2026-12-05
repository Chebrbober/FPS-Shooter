class_name HurtComponent
extends Area3D

signal hurt(amount: float, source: Node)

@export var health_component_path: NodePath = NodePath("../HealthComponent")
@export var damage_multiplier: float = 1.0

var _health_component: HealthComponent

func _ready() -> void:
	_health_component = get_node_or_null(health_component_path) as HealthComponent

	if _health_component == null:
		push_warning("HurtComponent on '%s' could not find its HealthComponent." % name)
	else:
		_health_component.died.connect(_on_health_died)

func apply_damage(amount: float, source: Node = null) -> void:
	if _health_component == null or not _health_component.is_alive():
		return

	var final_amount: float = amount * damage_multiplier
	_health_component.take_damage(final_amount)
	hurt.emit(final_amount, source)

func is_alive() -> bool:
	return _health_component != null and _health_component.is_alive()

func _on_health_died() -> void:
	monitorable = false
