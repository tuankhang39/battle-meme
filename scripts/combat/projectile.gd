class_name Projectile
extends Area2D

@export var speed: float = 420.0
@export var lifetime: float = 2.0
@export var damage: float = 10.0

var _direction := Vector2.RIGHT
var _owner_node: Node2D


func setup(owner_node: Node2D, facing: Vector2, custom_damage: float = -1.0) -> void:
	_owner_node = owner_node
	_direction = facing.normalized()
	rotation = _direction.angle()
	if custom_damage >= 0.0:
		damage = custom_damage
	collision_layer = 1 << 6
	collision_mask = 1 << 4


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)
	await get_tree().create_timer(lifetime).timeout
	queue_free()


func _physics_process(delta: float) -> void:
	position += _direction * speed * delta


func get_damage() -> float:
	return damage


func on_hit_confirmed(_target: Node) -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body == _owner_node:
		return
	queue_free()


func _on_area_entered(area: Area2D) -> void:
	var parent := area.get_parent()
	if parent == _owner_node:
		return
	queue_free()
