extends CharacterBody2D
class_name Player

@export var speed: float = 200.0
## Animations built from data. Hand-keyed ones in the AnimationPlayer (attack_one) are kept.
@export var anim_data: Array[SpriteAnimData] = []

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: SpriteAnimator = $AnimationPlayer

var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
#var gravity := 0.0 #DEBUG

var is_attacking := false

func _ready() -> void:
	anim.build(anim_data)
	anim.animation_finished.connect(_on_animation_finished)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	var direction := Input.get_axis("move_left", "move_right")
	velocity.x = direction * speed

	if direction != 0.0:
		sprite.flip_h = direction < 0.0

	move_and_slide()
	_update_animation(direction)

	if Input.is_action_just_pressed("attack") and not is_attacking:
		is_attacking = true
		anim.play(&"attack_one")

func _update_animation(direction: float) -> void:
	if is_attacking:
		return
	anim.play_if_new(&"run" if direction != 0.0 else &"idle")

func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == &"attack_one":
		is_attacking = false
