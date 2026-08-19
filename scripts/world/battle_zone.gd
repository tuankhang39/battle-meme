class_name BattleZone
extends Node2D

signal zone_shrank(new_radius: float)
signal player_outside_zone(player: Node2D)

@export var start_radius: float = 500.0
@export var min_radius: float = 80.0
@export var shrink_interval: float = 8.0
@export var shrink_amount: float = 80.0
@export var outside_damage_per_second: float = 8.0

@onready var collision_shape: CollisionShape2D = $Area2D/CollisionShape2D
@onready var safe_area: Area2D = $Area2D

var current_radius: float
var _timer := 0.0


func _ready() -> void:
	current_radius = start_radius
	_update_shape()


func _process(delta: float) -> void:
	_timer += delta
	if _timer >= shrink_interval and current_radius > min_radius:
		_timer = 0.0
		current_radius = max(current_radius - shrink_amount, min_radius)
		_update_shape()
		zone_shrank.emit(current_radius)

	_damage_players_outside(delta)


func is_inside(point: Vector2) -> bool:
	return global_position.distance_to(point) <= current_radius


func _update_shape() -> void:
	var circle := collision_shape.shape as CircleShape2D
	if circle:
		circle.radius = current_radius
	queue_redraw()


func _damage_players_outside(delta: float) -> void:
	for player in get_tree().get_nodes_in_group("players"):
		if player is Node2D and not is_inside(player.global_position):
			player_outside_zone.emit(player)
			if player.has_node("HealthComponent"):
				player.get_node("HealthComponent").take_damage(outside_damage_per_second * delta)


func _draw() -> void:
	draw_circle(Vector2.ZERO, current_radius, Color(0.2, 0.8, 0.3, 0.08))
	draw_arc(Vector2.ZERO, current_radius, 0.0, TAU, 64, Color(0.3, 1.0, 0.4, 0.5), 3.0)
