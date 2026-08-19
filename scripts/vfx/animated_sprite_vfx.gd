class_name AnimatedSpriteVFX
extends AnimatedSprite2D

@export var auto_free: bool = true
@export var frames_folder: String = ""
@export var follow_owner: bool = true
@export var match_owner_size: bool = true
@export var front_offset: float = 46.0
@export var travel_speed: float = 0.0
@export var hitbox_radius: float = 40.0

var _owner_node: Node2D
var _facing := Vector2.RIGHT
var _damage: float = 0.0
var _target_pos := Vector2.ZERO
var _traveling := false
var _start_pos := Vector2.ZERO
var _effect: int = 0
var _effect_duration: float = 0.0
var _hit_targets: Array[Node] = []
var _hitbox_area: Area2D


func setup(owner_node: Node2D, facing: Vector2, damage: float = 0.0) -> void:
	_owner_node = owner_node
	_facing = facing.normalized() if facing != Vector2.ZERO else Vector2.RIGHT
	_damage = damage
	_apply_follow_transform()


func setup_with_target(owner_node: Node2D, target_world_pos: Vector2, damage: float = 0.0) -> void:
	_owner_node = owner_node
	_target_pos = target_world_pos
	_damage = damage
	var dir: Vector2 = (target_world_pos - owner_node.global_position)
	_facing = dir.normalized() if dir != Vector2.ZERO else Vector2.RIGHT
	follow_owner = false
	_traveling = true
	_start_pos = owner_node.global_position
	global_position = _start_pos
	_apply_travel_transform()


func set_effect(effect_type: int, duration: float) -> void:
	_effect = effect_type
	_effect_duration = duration


func _ready() -> void:
	if frames_folder != "" and (sprite_frames == null or sprite_frames.get_animation_names().is_empty()):
		sprite_frames = SpriteFrameLoader.load_vfx(frames_folder)
	if sprite_frames == null or sprite_frames.get_animation_names().is_empty():
		sprite_frames = SpritePlaceholder.build_vfx_frames(Color(1.0, 0.88, 0.15))
	if sprite_frames == null:
		queue_free()
		return
	z_as_relative = not _traveling
	z_index = 2
	var anim_name: String = sprite_frames.get_animation_names()[0]
	animation = anim_name
	play()
	if not _traveling:
		_apply_follow_transform()
	animation_finished.connect(_on_finished)
	_create_hitbox()


func _process(delta: float) -> void:
	if _traveling:
		_process_travel(delta)
		return
	if not follow_owner or not is_instance_valid(_owner_node):
		return
	if "facing" in _owner_node:
		var owner_facing: Vector2 = _owner_node.facing
		if owner_facing != Vector2.ZERO:
			_facing = owner_facing.normalized()
	_apply_follow_transform()


func _process_travel(delta: float) -> void:
	var spd: float = travel_speed if travel_speed > 0.0 else 400.0
	var dir: Vector2 = (_target_pos - global_position)
	if dir.length() < spd * delta:
		global_position = _target_pos
		_traveling = false
		return
	global_position += dir.normalized() * spd * delta
	_apply_travel_transform()


func _apply_travel_transform() -> void:
	var dir := _facing if _facing != Vector2.ZERO else Vector2.RIGHT
	var matched_scale := _matched_scale()
	scale = Vector2(matched_scale, matched_scale)
	rotation = dir.angle()


func _apply_follow_transform() -> void:
	if not is_instance_valid(_owner_node):
		return
	var dir := _facing if _facing != Vector2.ZERO else Vector2.RIGHT
	var matched_scale := _matched_scale()
	scale = Vector2(matched_scale, matched_scale)
	rotation = dir.angle()
	position = dir * front_offset


func _matched_scale() -> float:
	if not match_owner_size or not is_instance_valid(_owner_node) or not _owner_node.has_node("AnimatedSprite2D"):
		return 0.2
	var owner_sprite := _owner_node.get_node("AnimatedSprite2D") as AnimatedSprite2D
	var owner_size := _texture_size(owner_sprite)
	var vfx_size := _texture_size(self)
	if vfx_size.x <= 0.0:
		return absf(owner_sprite.scale.y)
	return absf(owner_sprite.scale.y) * (owner_size.y / vfx_size.y)


func _texture_size(sprite: AnimatedSprite2D) -> Vector2:
	if sprite == null or sprite.sprite_frames == null:
		return Vector2.ZERO
	var names := sprite.sprite_frames.get_animation_names()
	if names.is_empty():
		return Vector2.ZERO
	var anim: String = sprite.animation if sprite.animation != "" else names[0]
	if not sprite.sprite_frames.has_animation(anim):
		anim = names[0]
	var tex := sprite.sprite_frames.get_frame_texture(anim, 0)
	if tex == null:
		return Vector2.ZERO
	return Vector2(tex.get_width(), tex.get_height())


func _create_hitbox() -> void:
	if _damage <= 0.0:
		return
	_hitbox_area = Area2D.new()
	_hitbox_area.collision_layer = 1 << 3  # hitbox layer
	_hitbox_area.collision_mask = 1 << 4   # hurtbox layer
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = hitbox_radius
	shape.shape = circle
	_hitbox_area.add_child(shape)
	add_child(_hitbox_area)
	_hitbox_area.area_entered.connect(_on_hitbox_area_entered)


func get_damage() -> float:
	return _damage


func on_hit_confirmed(_target: Node) -> void:
	pass


func _on_hitbox_area_entered(area: Area2D) -> void:
	var target := area.get_parent()
	if target == null or target == _owner_node or target in _hit_targets:
		return
	if not target.has_node("HealthComponent"):
		return
	_hit_targets.append(target)
	target.get_node("HealthComponent").take_damage(_damage)
	_apply_effect_to(target)


func _apply_effect_to(target: Node) -> void:
	if _effect == 0 or _effect_duration <= 0.0:
		return
	# 1=STUN, 2=SLOW
	match _effect:
		1:
			if target.has_method("apply_stun"):
				target.apply_stun(_effect_duration)
		2:
			if target.has_method("apply_slow"):
				target.apply_slow(_effect_duration)


func _on_finished() -> void:
	if auto_free:
		queue_free()
