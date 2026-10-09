extends CharacterBody2D

signal died

# Starting weapon per character — keys match "weapon" in GameState.CHARACTERS
const WEAPON_SCENES := {
	"pistol":  preload("res://scenes/weapons/Weapon.tscn"),
	"shotgun": preload("res://scenes/weapons/Shotgun.tscn"),
	"smg":     preload("res://scenes/weapons/SMG.tscn"),
}
const DEFAULT_WEAPON := "pistol"

var health: int
var flash_timer := 0.0
var is_dead := false

func _ready() -> void:
	add_to_group("player")
	health = int(GameState.stats.max_health)
	GameState.emit_signal("health_changed", health, int(GameState.stats.max_health))
	GameState.emit_signal("gold_changed", GameState.gold)
	GameState.emit_signal("xp_changed", GameState.xp, GameState.xp_to_next)
	GameState.emit_signal("kills_changed", GameState.kills)
	var weapon_key: String = GameState.selected_character.get("weapon", DEFAULT_WEAPON)
	var weapon_scene: PackedScene = WEAPON_SCENES.get(weapon_key, WEAPON_SCENES[DEFAULT_WEAPON])
	var weapon := weapon_scene.instantiate()
	add_child(weapon)

func _physics_process(delta: float) -> void:
	var dir := Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_up", "move_down")
	)
	velocity = dir.normalized() * float(GameState.stats.speed) if dir != Vector2.ZERO else Vector2.ZERO
	move_and_slide()

	var vp := get_viewport_rect().size
	global_position = global_position.clamp(Vector2(18, 18), vp - Vector2(18, 18))

	if flash_timer > 0.0:
		flash_timer -= delta
		if flash_timer <= 0.0:
			queue_redraw()

func _draw() -> void:
	var col := Color.RED if flash_timer > 0.0 else Color(0.35, 0.75, 0.20)
	draw_circle(Vector2.ZERO, 18.0, col)
	draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 32, col.darkened(0.45), 2.5)
	draw_circle(Vector2(-6, -5), 4.0, Color.WHITE)
	draw_circle(Vector2(6, -5), 4.0, Color.WHITE)
	draw_circle(Vector2(-6, -5), 2.0, Color.BLACK)
	draw_circle(Vector2(6, -5), 2.0, Color.BLACK)

func take_damage(amount: int) -> void:
	if is_dead:
		return
	var actual: int = max(1, amount - int(GameState.stats.armor))
	health -= actual
	GameState.emit_signal("health_changed", health, int(GameState.stats.max_health))
	AudioManager.play_sfx("player_hit")
	flash_timer = 0.15
	queue_redraw()
	_shake_camera(0.55)
	if health <= 0:
		die()

func _shake_camera(intensity: float) -> void:
	var cam := get_tree().get_first_node_in_group("shake_camera")
	if cam and cam.has_method("shake"):
		cam.shake(intensity)

func die() -> void:
	if is_dead:
		return
	is_dead = true
	AudioManager.play_sfx("player_death")
	emit_signal("died")
