class_name Player
extends CharacterBody2D

@export var character_data: CharacterData
@export var team_id: int = 0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox: HurtboxComponent = $HurtboxComponent
@onready var skill_component: SkillComponent = $SkillComponent
@onready var melee_hitbox: HitboxComponent = $MeleeHitbox

var facing := Vector2.RIGHT
var is_dead := false
var _hurt_flash_cd := 0.0
var _stun_timer := 0.0
var _slow_timer := 0.0
var _slow_factor := 0.4


func _ready() -> void:
	add_to_group("players")
	collision_layer = 1 << 1
	collision_mask = 1 << 0

	if character_data:
		health_component.max_health = character_data.max_health
		health_component.current_health = character_data.max_health
		skill_component.setup(self, character_data)
		_apply_character_art()

	hurtbox.health_component = health_component
	health_component.died.connect(_on_died)
	health_component.health_changed.connect(_on_health_changed)

	if animated_sprite.sprite_frames == null or animated_sprite.sprite_frames.get_animation_names().is_empty():
		animated_sprite.sprite_frames = SpritePlaceholder.build_character_frames(Color(1.0, 0.85, 0.2))
	if animated_sprite.sprite_frames.has_animation("idle"):
		animated_sprite.play("idle")

	melee_hitbox.destroy_on_timeout = false


func _apply_character_art() -> void:
	if character_data.sprite_folder == "":
		return
	var loaded := SpriteFrameLoader.load_character(character_data.sprite_folder)
	if loaded:
		animated_sprite.sprite_frames = loaded
		animated_sprite.scale = Vector2.ONE * character_data.sprite_scale
		animated_sprite.position = Vector2(0, -18)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_hurt_flash_cd = max(_hurt_flash_cd - delta, 0.0)
	_stun_timer = max(_stun_timer - delta, 0.0)
	_slow_timer = max(_slow_timer - delta, 0.0)

	if _stun_timer > 0.0:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)

	var speed_mult := _slow_factor if _slow_timer > 0.0 else 1.0

	if input_dir != Vector2.ZERO:
		facing = input_dir.normalized()
		velocity = input_dir.normalized() * character_data.move_speed * speed_mult
		if not _is_busy_anim():
			_play_move_anim()
	else:
		velocity = Vector2.ZERO
		if not _is_busy_anim():
			animated_sprite.play("idle")

	move_and_slide()
	animated_sprite.flip_h = facing.x < 0.0

	if Input.is_action_just_pressed("skill_1"):
		_use_skill(0)
	if Input.is_action_just_pressed("skill_2"):
		_use_targeted_skill(1)
	if Input.is_action_just_pressed("skill_3"):
		_use_targeted_skill(2)


func play_melee_attack(attack_facing: Vector2, damage: float) -> void:
	if is_dead:
		return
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


func _use_skill(slot: int) -> void:
	skill_component.try_use_skill(slot, facing)


func _use_targeted_skill(slot: int) -> void:
	var mouse_pos: Vector2 = get_global_mouse_position()
	var dir: Vector2 = (mouse_pos - global_position)
	if dir != Vector2.ZERO:
		facing = dir.normalized()
	skill_component.try_use_skill(slot, facing, mouse_pos)


func _is_busy_anim() -> bool:
	return animated_sprite.animation in ["attack", "die"] and animated_sprite.is_playing()


func _play_move_anim() -> void:
	if animated_sprite.sprite_frames.has_animation("run"):
		animated_sprite.play("run")
	elif animated_sprite.sprite_frames.has_animation("walk"):
		animated_sprite.play("walk")


func _on_health_changed(current: float, max_value: float) -> void:
	if current >= max_value or _hurt_flash_cd > 0.0:
		return
	_hurt_flash_cd = 0.25
	modulate = Color(1.0, 0.45, 0.45)
	var tween := create_tween()
	tween.tween_property(self, "modulate", Color.WHITE, 0.2)
	if animated_sprite.sprite_frames.has_animation("hurt") and animated_sprite.animation != "attack":
		animated_sprite.play("hurt")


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
	else:
		modulate.a = 0.35
	set_physics_process(false)
	GameManager.player_died.emit(self)
