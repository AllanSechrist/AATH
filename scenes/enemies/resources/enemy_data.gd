class_name EnemyData
extends Resource

@export var display_name: String = "Enemy"
@export var max_health: int = 3
@export var collision_size: Vector2 = Vector2(24, 40)
@export var default_animation: StringName = &"idle"
@export var animations: Array[EnemyAnimData] = []
