class_name AimShot extends State

@export var aim_duration: float = 0.35

var _aim_timer: float = 0.0
var _has_shot: bool = false

func enter() -> void:
	_aim_timer = 0.0
	_has_shot = false
	actor.is_aiming = true
	actor.velocity.x = 0.0
	actor.velocity.z = 0.0

func exit() -> void:
	actor.is_aiming = false

func physics_update(delta: float) -> void:
	if not actor.target:
		state_machine.transition_to("Idle")
		return

	var distance_to_target: float = actor.global_position.distance_to(actor.target.global_position)
	if distance_to_target > actor.shoot_range:
		state_machine.transition_to("Walk")
		return

	_aim_timer += delta
	if not _has_shot and _aim_timer >= aim_duration:
		if actor.has_method("shoot"):
			actor.shoot()
		_has_shot = true

	if _has_shot and _aim_timer >= aim_duration:
		if actor.can_shoot:
			_aim_timer = 0.0
			_has_shot = false
