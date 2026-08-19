class_name HurtboxComponent
extends Area2D

@export var health_component: HealthComponent


func _ready() -> void:
	collision_layer = 1 << 4  # hurtbox
	collision_mask = 1 << 3 | 1 << 6  # hitbox + projectile
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if health_component == null or not health_component.is_alive():
		return
	if area.has_method("get_damage"):
		var damage: float = area.get_damage()
		health_component.take_damage(damage)
		if area.has_method("on_hit_confirmed"):
			area.on_hit_confirmed(self)
