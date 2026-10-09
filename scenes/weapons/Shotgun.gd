extends Node2D

const BULLET_SCENE = preload("res://scenes/weapons/Bullet.tscn")

const PELLET_COUNT      := 5
const SPREAD_RADIANS    := deg_to_rad(35.0)
const FIRE_RATE_FACTOR  := 0.45  # slower than default weapon
const DAMAGE_MULTIPLIER := 0.65  # per pellet; total damage = 5 * 0.65 = 3.25x

var fire_timer: float = 0.0

func _process(delta: float) -> void:
	fire_timer -= delta
	if fire_timer <= 0.0:
		_shoot()
		fire_timer = 1.0 / (float(GameState.stats.fire_rate) * FIRE_RATE_FACTOR)

func _shoot() -> void:
	var target := _nearest_enemy()
	if target == null:
		return

	var base_dir := (target.global_position - global_position).normalized()
	var base_angle := base_dir.angle()
	var step := SPREAD_RADIANS / float(PELLET_COUNT - 1)
	var start := base_angle - SPREAD_RADIANS * 0.5

	for i in PELLET_COUNT:
		var angle := start + step * float(i)
		var dir := Vector2.RIGHT.rotated(angle)
		var bullet := BULLET_SCENE.instantiate()
		get_tree().current_scene.add_child(bullet)
		bullet.global_position = global_position
		bullet.setup(
			dir,
			float(GameState.stats.bullet_speed),
			int(float(GameState.stats.damage) * DAMAGE_MULTIPLIER)
		)
	AudioManager.play_sfx("shoot")

func _nearest_enemy() -> Node2D:
	var enemies := get_tree().get_nodes_in_group("enemies")
	var nearest: Node2D = null
	var nearest_dist: float = INF
	for e in enemies:
		var d := global_position.distance_squared_to(e.global_position)
		if d < nearest_dist:
			nearest_dist = d
			nearest = e
	return nearest
