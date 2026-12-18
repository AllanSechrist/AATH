extends CharacterBody2D
class_name Player

@export var speed: float = 200.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $AnimationPlayer

#var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")
var gravity := 0.0 #DEBUG

var is_attacking := false

func _ready() -> void:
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
		anim.play("attack_one")

func _update_animation(direction: float) -> void:
	if is_attacking:
		return
	var next_anim := "run" if direction != 0.0 else "idle"
	if anim.current_animation != next_anim:
		anim.play(next_anim)
		
func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == "attack_one":
		is_attacking = false
