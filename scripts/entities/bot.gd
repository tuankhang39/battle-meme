class_name Bot
extends CharacterBody2D

@export var character_data: CharacterData
@export var team_id: int = 1
@export var attack_interval: float = 2.8
@export var move_speed_scale: float = 0.55

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var skill_component: SkillComponent = $SkillComponent
@onready var melee_hitbox: HitboxComponent = $MeleeHitbox

var facing := Vector2.LEFT
var is_dead := false
var _wander_dir := Vector2.ZERO
var _wander_timer := 0.0
var _attack_cooldown := 0.0
var _skill2_cooldown := 0.0
var _skill3_cooldown := 0.0
var _stun_timer := 0.0
var _slow_timer := 0.0
var _slow_factor := 0.4


func _ready() -> void:
	add_to_group("bots")
	collision_layer = 1 << 2
	collision_mask = 1 << 0

	if character_data:
		health_component.max_health = character_data.max_health
		health_component.current_health = character_data.max_health
		skill_component.setup(self, character_data)
		_apply_character_art()

	hurtbox.health_component = health_component
	health_component.died.connect(_on_died)
	_pick_new_wander_dir()

	if animated_sprite.sprite_frames == null or animated_sprite.sprite_frames.get_animation_names().is_empty():
		animated_sprite.sprite_frames = SpritePlaceholder.build_character_frames(Color(0.9, 0.5, 0.5))
	if animated_sprite.sprite_frames.has_animation("idle"):
		animated_sprite.play("idle")

	melee_hitbox.destroy_on_timeout = false


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	_wander_timer -= delta
	_attack_cooldown = max(_attack_cooldown - delta, 0.0)
	_skill2_cooldown = max(_skill2_cooldown - delta, 0.0)
	_skill3_cooldown = max(_skill3_cooldown - delta, 0.0)
	_stun_timer = max(_stun_timer - delta, 0.0)
	_slow_timer = max(_slow_timer - delta, 0.0)

	if _stun_timer > 0.0:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var speed_mult := _slow_factor if _slow_timer > 0.0 else 1.0
	var attacking := animated_sprite.animation == "attack" and animated_sprite.is_playing()
	var target := _find_nearest_target()
	if target:
		var dir: Vector2 = (target.global_position - global_position).normalized()
		facing = dir
		velocity = dir * character_data.move_speed * move_speed_scale * speed_mult
		if not attacking:
			animated_sprite.play("run" if animated_sprite.sprite_frames.has_animation("run") else "walk")

		var dist_to_target: float = global_position.distance_to(target.global_position)

		if _skill3_cooldown <= 0.0 and character_data and dist_to_target < character_data.skill_3_range:
			skill_component.try_use_skill(2, facing, target.global_position)
			_skill3_cooldown = character_data.skill_3_cooldown + randf_range(2.0, 5.0)
		elif _skill2_cooldown <= 0.0 and character_data and dist_to_target < character_data.skill_2_range:
			skill_component.try_use_skill(1, facing, target.global_position)
			_skill2_cooldown = character_data.skill_2_cooldown + randf_range(1.0, 3.0)
		elif dist_to_target < 70.0 and _attack_cooldown <= 0.0:
			play_melee_attack(facing, character_data.skill_1_damage if character_data else 10.0)
			_attack_cooldown = attack_interval
	else:
		if _wander_timer <= 0.0:
			_pick_new_wander_dir()
		velocity = _wander_dir * character_data.move_speed * 0.5
		facing = _wander_dir
		if not attacking:
			animated_sprite.play("walk" if animated_sprite.sprite_frames.has_animation("walk") else "idle")

	move_and_slide()
	animated_sprite.flip_h = facing.x < 0.0


func play_melee_attack(attack_facing: Vector2, damage: float) -> void:
	facing = attack_facing.normalized()
	animated_sprite.flip_h = facing.x < 0.0
	animated_sprite.play("attack")
	melee_hitbox.setup(self, facing, damage)
	melee_hitbox.lifetime = 0.28
	melee_hitbox.global_position = global_position + facing * 48.0
	melee_hitbox.monitorable = true
	melee_hitbox.monitoring = true
	await animated_sprite.animation_finished
	if not is_dead:
		animated_sprite.play("idle")


func _find_nearest_target() -> Node2D:
	var closest: Node2D = null
	var best_dist := 99999.0
	for node in get_tree().get_nodes_in_group("players"):
		if node == self or not node is Node2D:
			continue
		var dist := global_position.distance_to(node.global_position)
		if dist < best_dist:
			best_dist = dist
			closest = node
	return closest if best_dist < 320.0 else null


func _pick_new_wander_dir() -> void:
	_wander_dir = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	_wander_timer = randf_range(1.0, 3.0)


func _apply_character_art() -> void:
	if character_data == null or character_data.sprite_folder == "":
		return
	var loaded := SpriteFrameLoader.load_character(character_data.sprite_folder)
	if loaded:
		animated_sprite.sprite_frames = loaded
		animated_sprite.scale = Vector2.ONE * character_data.sprite_scale
		animated_sprite.position = Vector2(0, -18)


func apply_stun(duration: float) -> void:
	_stun_timer = maxf(_stun_timer, duration)
	modulate = Color(0.7, 0.7, 1.0)
	var tw := create_tween()
	tw.tween_property(self, "modulate", Color.WHITE, duration)


func apply_slow(duration: float, factor: float = 0.4) -> void:
	_slow_timer = maxf(_slow_timer, duration)
	_slow_factor = factor
	modulate = Color(0.6, 0.85, 1.0)
	var tw := create_tween()
	tw.tween_property(self, "modulate", Color.WHITE, duration)


func _on_died() -> void:
	is_dead = true
	velocity = Vector2.ZERO
	if animated_sprite.sprite_frames.has_animation("die"):
		animated_sprite.play("die")
	set_physics_process(false)
