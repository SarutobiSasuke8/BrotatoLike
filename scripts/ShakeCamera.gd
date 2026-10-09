class_name ShakeCamera
extends Camera2D

var _trauma:   float = 0.0
var _decay:    float = 1.4
var _max_offset := Vector2(12.0, 10.0)
var _max_roll:  float = 0.06

func _ready() -> void:
	add_to_group("shake_camera")
	make_current()

func _process(delta: float) -> void:
	if _trauma <= 0.0:
		offset = Vector2.ZERO
		rotation = 0.0
		return
	_trauma = maxf(_trauma - _decay * delta, 0.0)
	var amount := pow(_trauma, 2.0)
	offset = Vector2(
		_max_offset.x * amount * randf_range(-1.0, 1.0),
		_max_offset.y * amount * randf_range(-1.0, 1.0)
	)
	rotation = _max_roll * amount * randf_range(-1.0, 1.0)

func shake(intensity: float = 0.6) -> void:
	_trauma = minf(_trauma + intensity, 1.0)
