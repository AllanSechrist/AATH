class_name Enemy
extends CharacterBody2D

@export var data: EnemyData

@onready var sprite: Sprite2D = $Sprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var anim_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	if data == null:
		push_warning("%s has no EnemyData assigned" % name)
		return
	_apply_collision()
	_build_animations()
	play_anim(data.default_animation)


func play_anim(anim_name: StringName) -> void:
	if not anim_player.has_animation(anim_name):
		push_warning("%s: no animation '%s'" % [data.display_name, anim_name])
		return
	if anim_player.current_animation != anim_name:
		anim_player.play(anim_name)


func _apply_collision() -> void:
	# New shape per instance so enemies never share (and resize) one shape.
	var shape := RectangleShape2D.new()
	shape.size = data.collision_size
	collision.shape = shape


#func _build_animations() -> void:
#	var library := AnimationLibrary.new()
#	for a in data.animations:
#		if a == null or a.texture == null:
#			continue
#		library.add_animation(a.anim_name, _make_animation(a))
#
#	if anim_player.has_animation_library(&""):
#		anim_player.remove_animation_library(&"")
#	anim_player.add_animation_library(&"", library)

func _build_animations() -> void:
	var library := AnimationLibrary.new()
	for a in data.animations:
		if a == null or a.texture == null:
			continue
		library.add_animation(a.anim_name, _make_animation(a))

	# Keep animations keyed by hand in this scene (bosses). They win over generated ones.
	if anim_player.has_animation_library(&""):
		var keyed := anim_player.get_animation_library(&"")
		for anim_name in keyed.get_animation_list():
			var anim := keyed.get_animation(anim_name)
			if anim.get_track_count() == 0:
				continue  # empty leftover, ignore it
			if library.has_animation(anim_name):
				library.remove_animation(anim_name)
			library.add_animation(anim_name, anim)
		anim_player.remove_animation_library(&"")

	anim_player.add_animation_library(&"", library)
		
func _make_animation(a: EnemyAnimData) -> Animation:
	var count := a.frame_count if a.frame_count > 0 else a.hframes * a.vframes
	var step := 1.0 / maxf(a.fps, 0.001)

	var anim := Animation.new()
	anim.length = count * step
	anim.loop_mode = Animation.LOOP_LINEAR if a.loop else Animation.LOOP_NONE

	# Same tracks you key by hand on the player, all Discrete.
	_add_track(anim, "Sprite2D:texture", [[0.0, a.texture]])
	_add_track(anim, "Sprite2D:hframes", [[0.0, a.hframes]])
	_add_track(anim, "Sprite2D:vframes", [[0.0, a.vframes]])

	var frame_keys: Array = []
	for i in count:
		frame_keys.append([i * step, i])
	_add_track(anim, "Sprite2D:frame", frame_keys)

	return anim


func _add_track(anim: Animation, path: String, keys: Array) -> void:
	var t := anim.add_track(Animation.TYPE_VALUE)
	anim.track_set_path(t, NodePath(path))
	anim.value_track_set_update_mode(t, Animation.UPDATE_DISCRETE)
	for k in keys:
		anim.track_insert_key(t, k[0], k[1])
