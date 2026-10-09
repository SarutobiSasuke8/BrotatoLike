extends CharacterBody2D

# Wind-up → straight-line charge → recover.
# Locks aim during wind-up and dashes through the locked direction.

enum State { APPROACH, WINDUP, CHARGE, RECOVER }

const APPROACH_SPEED  := 90.0
const CHARGE_SPEED    := 480.0
const WINDUP_TIME     := 0.55
const CHARGE_TIME     := 0.45
const RECOVER_TIME    := 0.40
const CHARGE_RANGE    := 320.0  # distance at which charger commits to wind-up
const CONTACT_RATE    := 0.5

var health:     int   = 25
var damage:     int   = 12
var xp_value:   int   = 6
var gold_value: int   = 3
var body_color: Color = Color(0.95, 0.25, 0.55)
var body_radius: float = 11.0

var state: int = State.APPROACH
var state_timer: float = 0.0
var charge_dir: Vector2 = Vector2.ZERO
var contact_timer: float = 0.0
var player: Node2D = null

func setup_for_wave(wave: int) -> void:
	var hp_scale := 1.0 + wave * 0.15
	var dmg_scale := 1.0 + wave * 0.10
	health = int(25 * hp_scale)
	damage = int(12 * dmg_scale)
	queue_redraw()

func _ready() -> void:
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		velocity = Vector2.ZERO
		move_and_slide()
		return

	state_timer -= delta
	contact_timer -= delta

	match state:
		State.APPROACH:
			var to_player := player.global_position - global_position
			velocity = to_player.normalized() * APPROACH_SPEED
			if to_player.length() <= CHARGE_RANGE:
				state = State.WINDUP
				state_timer = WINDUP_TIME
				charge_dir = to_player.normalized()
				queue_redraw()
		State.WINDUP:
			velocity = Vector2.ZERO
			# Track aim during wind-up (locks on final tick)
			charge_dir = (player.global_position - global_position).normalized()
			if state_timer <= 0.0:
				state = State.CHARGE
				state_timer = CHARGE_TIME
				queue_redraw()
		State.CHARGE:
			velocity = charge_dir * CHARGE_SPEED
			if state_timer <= 0.0:
				state = State.RECOVER
				state_timer = RECOVER_TIME
				queue_redraw()
		State.RECOVER:
			velocity = velocity.lerp(Vector2.ZERO, delta * 6.0)
			if state_timer <= 0.0:
				state = State.APPROACH
				queue_redraw()

	move_and_slide()

	if contact_timer <= 0.0:
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			if col and col.get_collider() and col.get_collider().is_in_group("player"):
				var dmg := damage
				if state == State.CHARGE:
					dmg = int(float(damage) * 1.5)
				col.get_collider().take_damage(dmg)
				contact_timer = CONTACT_RATE
				break

func _draw() -> void:
	var col := body_color
	if state == State.WINDUP:
		col = body_color.lightened(0.35)
	elif state == State.CHARGE:
		col = Color(1.0, 0.95, 0.30)
	draw_circle(Vector2.ZERO, body_radius, col)
	draw_arc(Vector2.ZERO, body_radius, 0.0, TAU, 32, col.darkened(0.45), 2.5)

	# Wind-up tell: line showing charge direction
	if state == State.WINDUP and charge_dir != Vector2.ZERO:
		var endp := charge_dir * (body_radius + 22.0)
		draw_line(Vector2.ZERO, endp, Color(1.0, 0.95, 0.30, 0.85), 3.0)

	# Eyes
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
	queue_free()

func _spawn_death_particles() -> void:
	var particles := CPUParticles2D.new()
	particles.emitting = false
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.amount = 14
	particles.lifetime = 0.5
	particles.spread = 180.0
	particles.initial_velocity_min = 80.0
	particles.initial_velocity_max = 200.0
	particles.scale_amount_min = 2.0
	particles.scale_amount_max = 4.0
	particles.color = body_color
	particles.global_position = global_position
	get_tree().current_scene.add_child(particles)
	particles.emitting = true
	var timer := get_tree().create_timer(1.0)
	timer.timeout.connect(func(): if is_instance_valid(particles): particles.queue_free())
