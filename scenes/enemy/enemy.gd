class_name Enemy extends CharacterBody3D

signal stamina_changed(current: float)

@export_group("Movement")
@export var speed: float = 2.5
@export var acceleration: float = 25.0
@export var gravity: float = 9.8
@export_range(0, 100) var stamina: float = 100.0
@export var stamina_cost: float = 25.0

@export_group("Targeting")
@export var target: Node3D

@export_group("Camera Compatibility")
@export_range(1, 179) var sprint_FOV: float = 100.0
@export_range(1, 179) var normal_FOV: float = 75.0

var is_moving: bool = false
var is_sprinting: bool = false

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D

func _ready() -> void:
	add_to_group("enemy")
	_actor_setup()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	_chase_target(delta)
	move_and_slide()

	stamina = clamp(stamina, 0.0, 100.0)
	stamina_changed.emit(stamina)

func _actor_setup() -> void:
	await get_tree().physics_frame
	if not target:
		target = get_tree().get_first_node_in_group("player")
		if not target:
			target = get_node_or_null("/root/Game/Player")

func _chase_target(delta: float) -> void:
	if not target:
		target = get_tree().get_first_node_in_group("player")
		if not target:
			target = get_node_or_null("/root/Game/Player")

	if target:
		nav_agent.target_position = target.global_position

		if not nav_agent.is_navigation_finished():
			var next_position: Vector3 = nav_agent.get_next_path_position()
			var direction: Vector3 = (next_position - global_position)
			direction.y = 0.0
			direction = direction.normalized()

			if direction:
				velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
				velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
				look_at(global_position + direction, Vector3.UP)
			else:
				velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
				velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

			is_moving = Vector2(velocity.x, velocity.z).length() > 0.1
			var dist: float = global_position.distance_to(target.global_position)
			is_sprinting = dist > 5.0
		else:
			velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
			velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
			is_moving = false
			is_sprinting = false
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		is_moving = false
		is_sprinting = false
