class_name LootItem
extends Area2D

enum LootType { HEALTH, ARMOR, DAMAGE_BOOST, SKILL_CHARGE }

@export var loot_type: LootType = LootType.HEALTH
@export var amount: float = 25.0

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	collision_layer = 1 << 5
	collision_mask = 1 << 1 | 1 << 2
	body_entered.connect(_on_body_entered)
	_setup_visual()


func _setup_visual() -> void:
	var color := Color.GREEN
	match loot_type:
		LootType.HEALTH: color = Color(0.2, 0.9, 0.3)
		LootType.ARMOR: color = Color(0.4, 0.6, 1.0)
		LootType.DAMAGE_BOOST: color = Color(1.0, 0.5, 0.2)
		LootType.SKILL_CHARGE: color = Color(1.0, 0.9, 0.2)

	if sprite.texture == null:
		var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
		img.fill(color)
		sprite.texture = ImageTexture.create_from_image(img)


func _on_body_entered(body: Node2D) -> void:
	if not body.has_node("HealthComponent"):
		return

	match loot_type:
		LootType.HEALTH:
			body.get_node("HealthComponent").heal(amount)
		LootType.ARMOR, LootType.DAMAGE_BOOST, LootType.SKILL_CHARGE:
			if body.has_method("apply_buff"):
				body.apply_buff(loot_type, amount)

	queue_free()
