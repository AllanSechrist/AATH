class_name EnemyData
extends Resource

@export var display_name: String = "Enemy"
@export var max_health := 3
@export var collision_shape: Shape2D
@export var collision_offset := Vector2.ZERO
@export var default_animation: StringName = &"idle"
@export var animations: Array[SpriteAnimData] = []
