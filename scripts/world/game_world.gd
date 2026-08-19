extends Node2D

@export var player_scene: PackedScene
@export var bot_scene: PackedScene
@export var loot_scene: PackedScene
@export var banana_cat_data: CharacterData
@export var knife_cat_data: CharacterData

@onready var spawn_points: Node2D = $SpawnPoints
@onready var loot_spawns: Node2D = $LootSpawns
@onready var battle_zone: BattleZone = $BattleZone
@onready var hud: BattleHUD = $HUD

var _player: Player


func _ready() -> void:
	_spawn_player()
	_spawn_bots(0)
	_spawn_loot(8)
	GameManager.start_match()
	if _player:
		hud.bind_player(_player)
	GameManager.match_ended.connect(_on_match_ended)


func _spawn_player() -> void:
	if player_scene == null:
		return
	var player := player_scene.instantiate() as Player
	player.character_data = knife_cat_data
	player.global_position = spawn_points.get_child(0).global_position
	add_child(player)
	_player = player


func _spawn_bots(count: int) -> void:
	if bot_scene == null:
		return
	var bot_chars: Array[CharacterData] = []
	if banana_cat_data:
		bot_chars.append(banana_cat_data)
	if knife_cat_data:
		bot_chars.append(knife_cat_data)
	for i in range(min(count, spawn_points.get_child_count() - 1)):
		var bot := bot_scene.instantiate() as Bot
		bot.character_data = bot_chars[i % bot_chars.size()] if not bot_chars.is_empty() else banana_cat_data
		bot.global_position = spawn_points.get_child(i + 1).global_position
		add_child(bot)


func _spawn_loot(count: int) -> void:
	if loot_scene == null or loot_spawns.get_child_count() == 0:
		return
	for i in range(count):
		var loot := loot_scene.instantiate()
		var point := loot_spawns.get_child(i % loot_spawns.get_child_count())
		loot.global_position = point.global_position + Vector2(randf_range(-40, 40), randf_range(-40, 40))
		add_child(loot)


func _process(_delta: float) -> void:
	if _player == null or battle_zone == null:
		return
	var outside := not battle_zone.is_inside(_player.global_position)
	hud.set_storm_warning(outside, battle_zone.outside_damage_per_second)


func _on_match_ended(winner_text: String) -> void:
	hud.show_match_result(winner_text)
