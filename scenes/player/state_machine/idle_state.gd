class_name Idle extends State

func enter() -> void:
	if actor.has_method("tween_fov"):
		actor.tween_fov(actor.normal_FOV)

func physics_update(delta: float) -> void:
	actor.stamina += actor.stamina_cost * delta

	if actor.is_moving:
		var wants_sprint: bool = actor.is_sprinting if "is_sprinting" in actor else Input.is_action_pressed("sprint")
		state_machine.transition_to("Sprint" if wants_sprint and actor.stamina >= 50.0 else "Walk")
