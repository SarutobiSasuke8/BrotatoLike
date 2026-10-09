extends CharacterBody2D

@export var speed := 80.0
@export var health := 30
@export var damage := 10
@export var xp_value := 5
@export var gold_value := 2

var body_color := Color(0.85, 0.18, 0.18)
var body_radius := 14.0
var player: Node2D = null
var contact_timer := 0.0
const CONTACT_RATE := 0.5

func setup_type(type: String, wave: int) -> void:
	var hp_scale := 1.0 + wave * 0.15
	var dmg_scale := 1.0 + wave * 0.10
	match type:
		"speeder":
			speed = 160.0
			health = int(15 * hp_scale)
			damage = int(8 * dmg_scale)
			xp_value = 3
			gold_value = 1
			body_color = Color(0.95, 0.55, 0.10)
			body_radius = 10.0
		"tank":
			speed = 45.0
			health = int(80 * hp_scale)
			damage = int(20 * dmg_scale)
			xp_value = 15
			gold_value = 5
			body_color = Color(0.45, 0.10, 0.70)
			body_radius = 20.0
		"brute":
			speed = 30.0
			health = int(160 * hp_scale)
			damage = int(35 * dmg_scale)
			xp_value = 25
			gold_value = 12
			body_color = Color(0.30, 0.30, 0.32)
			body_radius = 26.0
		_:
			health = int(health * hp_scale)
			damage = int(damage * dmg_scale)
	var shape_node := get_node_or_null("CollisionShape2D")
	if shape_node and shape_node.shape is CircleShape2D:
		shape_node.shape = shape_node.shape.duplicate()
		(shape_node.shape as CircleShape2D).radius = body_radius
	queue_redraw()

func _ready() -> void:
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	velocity = (player.global_position - global_position).normalized() * speed
	move_and_slide()

	contact_timer -= delta
	if contact_timer <= 0.0:
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			if col and col.get_collider() and col.get_collider().is_in_group("player"):
				col.get_collider().take_damage(damage)
				contact_timer = CONTACT_RATE
				break

func _draw() -> void:
	draw_circle(Vector2.ZERO, body_radius, body_color)
	draw_arc(Vector2.ZERO, body_radius, 0.0, TAU, 32, body_color.darkened(0.45), 2.5)
	var ex := body_radius * 0.36
	var ey := -body_radius * 0.29
	var er := body_radius * 0.22
	draw_circle(Vector2(-ex, ey), er, Color.WHITE)
	draw_circle(Vector2(ex, ey), er, Color.WHITE)
	draw_circle(Vector2(-ex, ey), er * 0.5, Color.BLACK)
	draw_circle(Vector2(ex, ey), er * 0.5, Color.BLACK)

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		die()

func die() -> void:
	AudioManager.play_sfx("enemy_death")
	AudioManager.play_sfx("pickup")
	GameState.add_xp(xp_value)
	GameState.add_gold(gold_value)
	GameState.add_kill()
	_spawn_death_particles()
	_trigger_hit_stop()
	queue_free()

func _spawn_death_particles() -> void:
	var particles := CPUParticles2D.new()
	particles.emitting = false
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 16
	particles.lifetime = 0.5
	particles.spread = 180.0
	particles.initial_velocity_min = 80.0
	particles.initial_velocity_max = 220.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.5
	particles.color = body_color
	particles.global_position = global_position
	get_tree().current_scene.add_child(particles)
	particles.emitting = true
	var timer := get_tree().create_timer(1.0)
	timer.timeout.connect(func() -> void:
		if is_instance_valid(particles):
			particles.queue_free()
	)

func _trigger_hit_stop() -> void:
	# Brief time-slow for kill impact. Skip if already in hit-stop so
	# many simultaneous kills don't stack into a long freeze.
	if not is_equal_approx(Engine.time_scale, 1.0):
		return
	Engine.time_scale = 0.15
	# Real-time timer (ignore_time_scale = true) so it self-restores.
	var t := get_tree().create_timer(0.06, true, false, true)
	t.timeout.connect(func() -> void: Engine.time_scale = 1.0)
