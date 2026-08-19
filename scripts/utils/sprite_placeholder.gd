class_name SpritePlaceholder
extends RefCounted

static func build_character_frames(base_color: Color = Color(1.0, 0.85, 0.2)) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.add_animation("idle")
	frames.set_animation_loop("idle", true)
	frames.add_animation("walk")
	frames.set_animation_loop("walk", true)
	frames.add_animation("run")
	frames.set_animation_loop("run", true)
	frames.add_animation("attack")
	frames.set_animation_loop("attack", false)
	frames.add_animation("hurt")
	frames.set_animation_loop("hurt", false)
	frames.add_animation("die")
	frames.set_animation_loop("die", false)

	for i in 4:
		var tex := _make_texture(base_color, Vector2(48, 48), i * 0.05)
		frames.add_frame("idle", tex, 0.15)
	for i in 6:
		var tex := _make_texture(base_color.lightened(0.05 * (i % 2)), Vector2(48, 48), float(i) * 0.08)
		frames.add_frame("walk", tex, 0.1)
		frames.add_frame("run", tex, 0.08)
	var attack_tex := _make_texture(base_color.darkened(0.15), Vector2(56, 48), 0.0, true)
	frames.add_frame("attack", attack_tex, 0.12)
	frames.add_frame("hurt", _make_texture(Color.RED.lerp(base_color, 0.5), Vector2(48, 48)), 0.1)
	frames.add_frame("die", _make_texture(base_color.darkened(0.4), Vector2(48, 32)), 0.2)
	return frames


static func build_vfx_frames(color: Color = Color(1.0, 0.9, 0.2)) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.add_animation("default")
	frames.set_animation_loop("default", false)
	for i in 8:
		var size: float = 32.0 + i * 6.0
		var alpha: float = 1.0 - float(i) / 8.0
		var tex := _make_circle_texture(color, Vector2(size, size), alpha)
		frames.add_frame("default", tex, 0.06)
	return frames


static func _make_texture(color: Color, size: Vector2, bounce: float = 0.0, wide: bool = false) -> Texture2D:
	var img := Image.create(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var body_color := color
	var offset_y := int(sin(bounce * TAU) * 3.0)
	var w := int(size.x * (1.2 if wide else 0.7))
	var h := int(size.y * 0.75)
	var x0 := int((size.x - w) / 2)
	var y0 := int((size.y - h) / 2) + offset_y
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			if x >= 0 and x < size.x and y >= 0 and y < size.y:
				img.set_pixel(x, y, body_color)
	return ImageTexture.create_from_image(img)


static func _make_circle_texture(color: Color, size: Vector2, alpha: float) -> Texture2D:
	var img := Image.create(int(size.x), int(size.y), false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := Vector2(size.x / 2.0, size.y / 2.0)
	var radius: float = minf(size.x, size.y) / 2.0
	for y in int(size.y):
		for x in int(size.x):
			if Vector2(x, y).distance_to(c) <= radius:
				img.set_pixel(x, y, Color(color.r, color.g, color.b, alpha))
	return ImageTexture.create_from_image(img)
