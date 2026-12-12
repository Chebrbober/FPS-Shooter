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

@export_group("Combat")
@export var bullet_scene: PackedScene
@export var shoot_range: float = 12.0
@export var shoot_cooldown: float = 0.5

var is_moving: bool = false
var is_sprinting: bool = false
var is_aiming: bool = false
var can_shoot: bool = true

@onready var nav_agent: NavigationAgent3D = $NavigationAgent3D
@onready var gun_anim: AnimationPlayer = get_node_or_null("Rifle/AnimationPlayer")
@onready var gun_barrel: RayCast3D = get_node_or_null("Rifle/RayCast3D")
@onready var state_machine: StateMachine = $StateMachine

func _ready() -> void:
	add_to_group("enemy")
	_actor_setup()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	if not is_aiming:
		_chase_target(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
		_face_target()

	move_and_slide()

	stamina = clamp(stamina, 0.0, 100.0)
	stamina_changed.emit(stamina)

func wants_to_shoot() -> bool:
	if not target or not can_shoot or not bullet_scene:
		return false
	return global_position.distance_to(target.global_position) <= shoot_range

func _face_target() -> void:
	if not target:
		return
	var direction: Vector3 = target.global_position - global_position
	direction.y = 0.0
	if direction.length() > 0.001:
		look_at(global_position + direction.normalized(), Vector3.UP)

func shoot() -> void:
	if not can_shoot or not bullet_scene or not gun_barrel:
		return
	can_shoot = false
	if gun_anim and not gun_anim.is_playing():
		gun_anim.play("Shoot")
	var bullet_instance: Node3D = bullet_scene.instantiate() as Node3D
	if bullet_instance == null:
		can_shoot = true
		return
	get_tree().current_scene.add_child(bullet_instance)
	bullet_instance.global_position = gun_barrel.global_position -gun_barrel.global_transform.basis.z
	bullet_instance.global_transform.basis = gun_barrel.global_transform.basis
	var shape_cast: ShapeCast3D = bullet_instance.get_node_or_null("ShapeCast3D") as ShapeCast3D
	if shape_cast:
		shape_cast.add_exception(self)
		var hurt: CollisionObject3D = get_node_or_null("HurtComponent") as CollisionObject3D
		if hurt:
			shape_cast.add_exception(hurt)
	_start_shoot_cooldown()

func _start_shoot_cooldown() -> void:
	var tree: SceneTree = get_tree()
	if tree == null:
		can_shoot = true
		return
	await tree.create_timer(shoot_cooldown).timeout
	can_shoot = true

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
