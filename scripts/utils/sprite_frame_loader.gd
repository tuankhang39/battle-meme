class_name SpriteFrameLoader
extends RefCounted

static func load_character(base_folder: String) -> SpriteFrames:
	var frames := SpriteFrames.new()
	_add_animation(frames, "idle", base_folder.path_join("idle"), true, 8.0)
	_add_animation(frames, "walk", base_folder.path_join("walk"), true, 10.0)
	_add_animation(frames, "attack", base_folder.path_join("attack"), false, 12.0)
	_add_animation(frames, "die", base_folder.path_join("die"), false, 10.0)
	if frames.has_animation("walk") and not frames.has_animation("run"):
		frames.add_animation("run")
		frames.set_animation_loop("run", true)
		frames.set_animation_speed("run", 12.0)
		for i in frames.get_frame_count("walk"):
			frames.add_frame("run", frames.get_frame_texture("walk", i))
	return frames if frames.get_animation_names().size() > 0 else null


static func load_vfx(folder: String, fps: float = 8.0) -> SpriteFrames:
	var frames := SpriteFrames.new()
	_add_animation(frames, "default", folder, false, fps)
	return frames if frames.get_frame_count("default") > 0 else null


static func _add_animation(frames: SpriteFrames, anim_name: String, folder: String, loop: bool, fps: float) -> void:
	var textures := _pngs_in(folder)
	if textures.is_empty():
		return
	if not frames.has_animation(anim_name):
		frames.add_animation(anim_name)
	frames.set_animation_loop(anim_name, loop)
	frames.set_animation_speed(anim_name, fps)
	for texture in textures:
		frames.add_frame(anim_name, texture)


static func _pngs_in(folder: String) -> Array[Texture2D]:
	var result: Array[Texture2D] = []
	var dir := DirAccess.open(folder)
	if dir == null:
		push_warning("Sprite folder not found: %s" % folder)
		return result
	var names: Array[String] = []
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.to_lower().ends_with(".png"):
			names.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()
	names.sort()
	for name in names:
		var tex := load(folder.path_join(name)) as Texture2D
		if tex:
			result.append(tex)
	return result
