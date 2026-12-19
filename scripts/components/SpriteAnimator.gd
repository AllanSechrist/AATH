class_name SpriteAnimator
extends AnimationPlayer

## The Sprite2D these animations drive.
@export var sprite: Sprite2D


func build(anims: Array[SpriteAnimData]) -> void:
	var library := AnimationLibrary.new()
	var sprite_path := String(get_node(root_node).get_path_to(sprite))
	for a in anims:
		if a == null or a.texture == null:
			continue
		library.add_animation(a.anim_name, _make_animation(a, sprite_path))

	# Keep animations keyed by hand in this scene (bosses). They win over generated ones.
	if has_animation_library(&""):
		var keyed := get_animation_library(&"")
		for anim_name in keyed.get_animation_list():
			var anim := keyed.get_animation(anim_name)
			if anim.get_track_count() == 0:
				continue
			if library.has_animation(anim_name):
				library.remove_animation(anim_name)
			library.add_animation(anim_name, anim)
		remove_animation_library(&"")

	add_animation_library(&"", library)


func play_if_new(anim_name: StringName) -> void:
	if not has_animation(anim_name):
		push_warning("%s: no animation '%s'" % [owner.name if owner else name, anim_name])
		return
	if current_animation != anim_name:
		play(anim_name)


func _make_animation(a: SpriteAnimData, sprite_path: String) -> Animation:
	var count := a.frame_count if a.frame_count > 0 else a.hframes * a.vframes
	var step := 1.0 / maxf(a.fps, 0.001)

	var anim := Animation.new()
	anim.length = count * step
	anim.loop_mode = Animation.LOOP_LINEAR if a.loop else Animation.LOOP_NONE

	_add_track(anim, sprite_path + ":texture", [[0.0, a.texture]])
	_add_track(anim, sprite_path + ":hframes", [[0.0, a.hframes]])
	_add_track(anim, sprite_path + ":vframes", [[0.0, a.vframes]])

	var frame_keys: Array = []
	for i in count:
		frame_keys.append([i * step, i])
	_add_track(anim, sprite_path + ":frame", frame_keys)
	return anim


func _add_track(anim: Animation, path: String, keys: Array) -> void:
	var t := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t, NodePath(path))
	anim.value_track_set_update_mode(t, Animation.UPDATE_DISCRETE)
	for k in keys:
		anim.track_insert_key(t, k[0], k[1])
