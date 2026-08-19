class_name HitboxComponent
extends Area2D

@export var damage: float = 10.0
@export var lifetime: float = 0.15
@export var knockback: float = 120.0
@export var destroy_on_timeout: bool = true
@export var effect: int = 0
@export var effect_duration: float = 0.0

var _owner_node: Node2D
var _hit_targets: Array[Node] = []


func setup(owner_node: Node2D, facing: Vector2, custom_damage: float = -1.0) -> void:
	_owner_node = owner_node
	if custom_damage >= 0.0:
		damage = custom_damage
	rotation = facing.angle()
	collision_layer = 1 << 3
	collision_mask = 1 << 4  # hurtbox


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	if lifetime > 0.0:
		await get_tree().create_timer(lifetime).timeout
		monitoring = false
		if destroy_on_timeout:
			queue_free()


func get_damage() -> float:
	return damage


func on_hit_confirmed(_target: Node) -> void:
	pass


func _on_body_entered(body: Node2D) -> void:
	_apply_hit(body)


func _on_area_entered(area: Area2D) -> void:
	var parent := area.get_parent()
	if parent:
		_apply_hit(parent)


func _apply_hit(target: Node) -> void:
	if target == _owner_node or target in _hit_targets:
		return
	if target.has_node("HealthComponent"):
		_hit_targets.append(target)
		if target is CharacterBody2D and knockback > 0.0:
			var dir: Vector2 = (target.global_position - global_position).normalized()
			if dir == Vector2.ZERO:
				dir = Vector2.RIGHT.rotated(rotation)
			target.velocity += dir * knockback
		_apply_effect(target)


func _apply_effect(target: Node) -> void:
	if effect == 0 or effect_duration <= 0.0:
		return
	# 1=STUN, 2=SLOW, 4=KNOCKBACK
	match effect:
		1:
			if target.has_method("apply_stun"):
				target.apply_stun(effect_duration)
		2:
			if target.has_method("apply_slow"):
				target.apply_slow(effect_duration)
		4:
			if target is CharacterBody2D:
				var dir: Vector2 = (target.global_position - global_position).normalized()
				target.velocity += dir * knockback * 2.0
