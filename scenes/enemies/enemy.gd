class_name Enemy
extends CharacterBody2D

@export var data: EnemyData

@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var animator: SpriteAnimator = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

func _ready() -> void:
	if data == null:
		push_warning("%s has no EnemyData assigned" % name)
		return
	_apply_collision()
	animator.build(data.animations)
	animator.play_if_new(data.default_animation)
	
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta
		
	var direction := 0.0 # PLACEHOLDER
		
	if direction != 0.0:
		sprite.flip_h = direction < 0.0
		
	move_and_slide()

func _apply_collision() -> void:
	var shape := RectangleShape2D.new()
	shape.size = data.collision_size
	collision.shape = shape
