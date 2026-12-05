extends Node3D

@export var speed: float = 40.0
@export var damage: float = 25.0

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var shape_cast: ShapeCast3D = $ShapeCast3D
@onready var particles: GPUParticles3D = $GPUParticles3D

var _has_hit: bool = false

func _physics_process(delta: float) -> void:
	if _has_hit:
		return

	position += transform.basis * Vector3(0, 0, -speed) * delta

	if shape_cast.is_colliding():
		_has_hit = true
		_apply_damage()
		mesh.visible = false
		particles.emitting = true
		await get_tree().create_timer(1.0).timeout
		queue_free()

func _apply_damage() -> void:
	for index in shape_cast.get_collision_count():
		var collider: Node = shape_cast.get_collider(index) as Node

		if collider == null or not collider.is_in_group("hurtable"):
			continue

		var hurt_component: HurtComponent = collider.get_node_or_null("HurtComponent") as HurtComponent

		if hurt_component:
			hurt_component.apply_damage(damage, self)
			return

func _on_timer_timeout() -> void:
	queue_free()
