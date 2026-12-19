class_name SpriteAnimData
extends Resource

@export var anim_name: StringName = &"idle"
@export var texture: Texture2D
@export var hframes: int = 1
@export var vframes: int = 1
## 0 = use every cell (hframes * vframes)
@export var frame_count: int = 0
@export var fps: float = 10.0
@export var loop: bool = true
