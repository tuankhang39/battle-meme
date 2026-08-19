class_name CharacterData
extends Resource

enum CharacterClass { TANKER, ASSASSIN, SHOOTER, MAGE }
enum SkillEffect { NONE, STUN, SLOW, SHIELD, KNOCKBACK }
enum SkillType { MELEE, PROJECTILE, AREA, TRAP }

const EFFECT_NONE := 0
const EFFECT_STUN := 1
const EFFECT_SLOW := 2
const EFFECT_SHIELD := 3
const EFFECT_KNOCKBACK := 4

@export var id: String = ""
@export var display_name: String = "Meme Hero"
@export var character_class: CharacterClass = CharacterClass.MAGE

@export_group("Art")
@export var sprite_folder: String = ""
@export var sprite_scale: float = 0.38

@export_group("Stats")
@export var max_health: float = 100.0
@export var move_speed: float = 200.0

@export_group("Skill 1 - Basic")
@export var skill_1_name: String = "Attack"
@export var skill_1_cooldown: float = 0.5
@export var skill_1_damage: float = 10.0
@export var skill_1_range: float = 50.0
@export var skill_1_type: SkillType = SkillType.MELEE
@export var skill_1_effect: SkillEffect = SkillEffect.NONE
@export var skill_1_effect_duration: float = 0.0
@export var skill_1_scene: PackedScene

@export_group("Skill 2")
@export var skill_2_name: String = "Skill 2"
@export var skill_2_cooldown: float = 5.0
@export var skill_2_damage: float = 20.0
@export var skill_2_range: float = 200.0
@export var skill_2_type: SkillType = SkillType.PROJECTILE
@export var skill_2_effect: SkillEffect = SkillEffect.NONE
@export var skill_2_effect_duration: float = 0.0
@export var skill_2_scene: PackedScene

@export_group("Skill 3 - Ultimate")
@export var skill_3_name: String = "Ultimate"
@export var skill_3_cooldown: float = 15.0
@export var skill_3_damage: float = 40.0
@export var skill_3_range: float = 350.0
@export var skill_3_type: SkillType = SkillType.AREA
@export var skill_3_effect: SkillEffect = SkillEffect.NONE
@export var skill_3_effect_duration: float = 0.0
@export var skill_3_scene: PackedScene
