class_name FlashComponent
extends Node

@export var mesh_instance: MeshInstance3D
@export var hurt_component_path: NodePath = NodePath("../HurtComponent")
@export var flash_duration: float = 0.1

var _flash_material: ShaderMaterial
var _hurt_component: HurtComponent
var _flash_tween: Tween

func _ready() -> void:
	_hurt_component = get_node_or_null(hurt_component_path) as HurtComponent

	if _hurt_component == null:
		push_warning("FlashComponent on '%s' could not find its HurtComponent." % name)

	if mesh_instance == null:
		push_warning("FlashComponent on '%s' has no MeshInstance3D assigned." % name)
		return

	_flash_material = mesh_instance.material_override as ShaderMaterial

	if _flash_material == null:
		push_warning("FlashComponent on '%s' needs a ShaderMaterial override on its mesh." % name)
		return

	_set_flash_amount(0.0)

	if _hurt_component != null:
		_hurt_component.hurt.connect(_on_hurt)

func flash() -> void:
	if _flash_material == null:
		return

	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()

	_flash_tween = create_tween()
	_flash_tween.tween_method(_set_flash_amount, 0.0, 1, flash_duration/2)
	await _flash_tween.finished
	_end_flash()

func _on_hurt(_amount: float, _source: Node) -> void:
	flash()

func _end_flash() -> void:
	if _flash_tween and _flash_tween.is_valid():
		_flash_tween.kill()

	_flash_tween = create_tween()
	_flash_tween.tween_method(_set_flash_amount, 1, 0.0, flash_duration/2)

func _set_flash_amount(amount: float) -> void:
	if _flash_material:
		_flash_material.set_shader_parameter("flash_amount", amount)
