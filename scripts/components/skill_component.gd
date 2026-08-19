class_name SkillComponent
extends Node

signal skill_used(slot: int, skill_name: String)
signal cooldown_updated(slot: int, remaining: float, total: float)

@export var character_data: CharacterData

var _cooldowns: Array[float] = [0.0, 0.0, 0.0]
var _owner: Node2D


func setup(owner_node: Node2D, data: CharacterData) -> void:
	_owner = owner_node
	character_data = data


func _process(delta: float) -> void:
	for i in range(3):
		if _cooldowns[i] > 0.0:
			_cooldowns[i] = max(_cooldowns[i] - delta, 0.0)
			var total := _get_cooldown_total(i)
			cooldown_updated.emit(i, _cooldowns[i], total)


func try_use_skill(slot: int, facing: Vector2, target_pos: Vector2 = Vector2.INF) -> bool:
	if character_data == null or slot < 0 or slot > 2:
		return false
	if _cooldowns[slot] > 0.0:
		return false

	var scene := _get_skill_scene(slot)
	var skill_name := _get_skill_name(slot)
	var damage := _get_skill_damage(slot)
	_cooldowns[slot] = _get_cooldown_total(slot)

	var skill_range: float = _get_skill_range(slot)
	var skill_effect: int = _get_skill_effect(slot)
	var effect_dur: float = _get_skill_effect_duration(slot)
	var is_targeted: bool = slot > 0 and target_pos != Vector2.INF

	if scene:
		var instance := scene.instantiate()

		if is_targeted and instance.has_method("setup_with_target"):
			var clamped_pos: Vector2 = _clamp_to_range(target_pos, skill_range)
			_owner.get_parent().add_child(instance)
			instance.setup_with_target(_owner, clamped_pos, damage)
		else:
			_owner.add_child(instance)
			if instance is Node2D:
				if instance.has_method("setup"):
					instance.setup(_owner, facing, damage)
				else:
					instance.position = facing.normalized() * skill_range

		if instance is HitboxComponent:
			instance.effect = skill_effect
			instance.effect_duration = effect_dur
		if instance.has_method("set_effect"):
			instance.set_effect(skill_effect, effect_dur)
		if slot == 0 and _owner.has_method("play_melee_attack"):
			_owner.play_melee_attack(facing, damage)
	elif _owner.has_method("play_melee_attack"):
		_owner.play_melee_attack(facing, damage)

	skill_used.emit(slot, skill_name)
	return true


func _clamp_to_range(target_pos: Vector2, skill_range: float) -> Vector2:
	var offset: Vector2 = target_pos - _owner.global_position
	if offset.length() > skill_range:
		offset = offset.normalized() * skill_range
	return _owner.global_position + offset


func get_cooldown_remaining(slot: int) -> float:
	return _cooldowns[slot]


func _get_cooldown_total(slot: int) -> float:
	match slot:
		0: return character_data.skill_1_cooldown
		1: return character_data.skill_2_cooldown
		2: return character_data.skill_3_cooldown
	return 1.0


func _get_skill_damage(slot: int) -> float:
	match slot:
		0: return character_data.skill_1_damage
		1: return character_data.skill_2_damage
		2: return character_data.skill_3_damage
	return 0.0


func _get_skill_name(slot: int) -> String:
	match slot:
		0: return character_data.skill_1_name
		1: return character_data.skill_2_name
		2: return character_data.skill_3_name
	return ""


func _get_skill_scene(slot: int) -> PackedScene:
	match slot:
		0: return character_data.skill_1_scene
		1: return character_data.skill_2_scene
		2: return character_data.skill_3_scene
	return null


func _get_skill_range(slot: int) -> float:
	match slot:
		0: return character_data.skill_1_range
		1: return character_data.skill_2_range
		2: return character_data.skill_3_range
	return 50.0


func _get_skill_effect(slot: int) -> int:
	match slot:
		0: return character_data.skill_1_effect
		1: return character_data.skill_2_effect
		2: return character_data.skill_3_effect
	return 0


func _get_skill_effect_duration(slot: int) -> float:
	match slot:
		0: return character_data.skill_1_effect_duration
		1: return character_data.skill_2_effect_duration
		2: return character_data.skill_3_effect_duration
	return 0.0
