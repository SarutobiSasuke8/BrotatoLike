extends Node2D

# Rapid-fire bullet hose. Trades per-shot damage for a high rate of fire
# and a little spray inaccuracy.

const BULLET_SCENE = preload("res://scenes/weapons/Bullet.tscn")

const FIRE_RATE_FACTOR  := 2.4   # much faster than default weapon
const DAMAGE_MULTIPLIER := 0.45  # per bullet
const SPRAY_RADIANS     := deg_to_rad(7.0)  # random aim wobble per shot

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

	var dir := (target.global_position - global_position).normalized()
	dir = dir.rotated(randf_range(-SPRAY_RADIANS, SPRAY_RADIANS))

	var bullet := BULLET_SCENE.instantiate()
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = global_position
	bullet.setup(
		dir,
		float(GameState.stats.bullet_speed),
		int(maxf(1.0, float(GameState.stats.damage) * DAMAGE_MULTIPLIER))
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
