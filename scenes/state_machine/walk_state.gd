class_name Walk extends State

@export var walk_speed: float = 3.0

func enter() -> void:
	if actor.has_method("tween_fov"):
		actor.tween_fov(actor.normal_FOV)

func physics_update(delta: float) -> void:
	actor.speed = walk_speed
	actor.stamina += actor.stamina_cost * delta

	if actor.has_method("wants_to_shoot") and actor.wants_to_shoot():
		state_machine.transition_to("AimShot")
		return

	if not actor.is_moving:
		state_machine.transition_to("Idle")
		return
	var wants_sprint: bool = actor.is_sprinting if "is_sprinting" in actor else Input.is_action_pressed("sprint")
	if wants_sprint and actor.stamina >= 50.0:
		state_machine.transition_to("Sprint")
