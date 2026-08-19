class_name BattleHUD
extends CanvasLayer

@onready var health_bar: ProgressBar = $MarginContainer/VBox/HealthRow/HealthBar
@onready var health_value: Label = $MarginContainer/VBox/HealthRow/HealthValue
@onready var storm_warning: Label = $MarginContainer/VBox/StormWarning
@onready var skill_labels: Array = [
	$MarginContainer/VBox/Skills/Skill1,
	$MarginContainer/VBox/Skills/Skill2,
	$MarginContainer/VBox/Skills/Skill3,
]
@onready var status_label: Label = $MarginContainer/VBox/StatusLabel
@onready var storm_overlay: ColorRect = $StormOverlay
@onready var fill_style: StyleBoxFlat = StyleBoxFlat.new()

var _player: Player


func _ready() -> void:
	fill_style.bg_color = Color(0.22, 0.82, 0.36)
	fill_style.set_corner_radius_all(4)
	health_bar.add_theme_stylebox_override("fill", fill_style)
	storm_warning.visible = false
	storm_overlay.visible = false
	storm_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE


func bind_player(player: Player) -> void:
	_player = player
	player.health_component.health_changed.connect(_on_health_changed)
	player.skill_component.skill_used.connect(_on_skill_used)
	player.skill_component.cooldown_updated.connect(_on_cooldown_updated)

	if player.character_data:
		skill_labels[0].text = "%s [J]" % player.character_data.skill_1_name
		skill_labels[1].text = "%s [K]" % player.character_data.skill_2_name
		skill_labels[2].text = "%s [L]" % player.character_data.skill_3_name

	_on_health_changed(player.health_component.current_health, player.health_component.max_health)


func show_match_result(text: String) -> void:
	status_label.text = text


func set_storm_warning(active: bool, damage_per_second: float = 0.0) -> void:
	storm_warning.visible = active
	storm_overlay.visible = active
	if active:
		storm_warning.text = "NGOÀI VÒNG BO  -%.0f HP/giây  (chạy vào vòng xanh!)" % damage_per_second


func _on_health_changed(current: float, max_value: float) -> void:
	health_bar.max_value = max_value
	health_bar.value = current
	health_value.text = "%d / %d" % [roundi(current), roundi(max_value)]
	var ratio: float = 0.0 if max_value <= 0.0 else current / max_value
	if ratio > 0.5:
		fill_style.bg_color = Color(0.22, 0.82, 0.36)
	elif ratio > 0.25:
		fill_style.bg_color = Color(0.95, 0.75, 0.15)
	else:
		fill_style.bg_color = Color(0.9, 0.18, 0.18)


func _on_skill_used(_slot: int, skill_name: String) -> void:
	status_label.text = "Used: %s" % skill_name


func _on_cooldown_updated(slot: int, remaining: float, _total: float) -> void:
	if slot < 0 or slot >= skill_labels.size() or _player == null:
		return
	var base_name := ""
	match slot:
		0: base_name = _player.character_data.skill_1_name
		1: base_name = _player.character_data.skill_2_name
		2: base_name = _player.character_data.skill_3_name
	var key: String = ["J", "K", "L"][slot]
	if remaining > 0.0:
		skill_labels[slot].text = "%s [%s] %.1fs" % [base_name, key, remaining]
	else:
		skill_labels[slot].text = "%s [%s]" % [base_name, key]
