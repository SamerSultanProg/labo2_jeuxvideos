extends CharacterBody2D
class_name Player

@export var accel: float = 2400.0
@export var max_speed: float = 600.0
@export var decel: float = 3000.0
@export var rail_y: float = 640.0
@export var x_min: float = 32.0
@export var x_max: float = 1248.0
@export var edge_margin: float = 32.0
@export var collide_radius: float = 24.0

@export var bullet_scene: PackedScene
var shoot_interval: float = 1.0 / 5.0
var last_shot: float = 0.0

func _ready() -> void:
	var hb := get_node_or_null("Hurtbox")
	if hb:
		hb.body_entered.connect(Callable(self, "_on_hurtbox_body_entered"))


@onready var muzzle: Node2D = $Muzzle

func get_input(delta: float) -> void:
	var dir := Input.get_axis("back","forward")
	if dir != 0:
		velocity.x = clamp(velocity.x + dir * accel * delta, -max_speed, max_speed)
	else:
		velocity.x = move_toward(velocity.x, 0.0, decel * delta)
	velocity.y = 0.0

	if Input.is_action_just_pressed("shoot") and last_shot >= shoot_interval:
		var bullets := get_tree().get_first_node_in_group("bullets")
		if bullets == null or bullets.get_child_count() < 10:
			shoot()
			last_shot = 0.0

func _physics_process(delta: float) -> void:
	last_shot += delta
	rotation = 0.0
	get_input(delta)
	move_and_slide()
	global_position.y = rail_y
	var vw: float = get_viewport_rect().size.x
	var left: float = max(x_min, edge_margin)
	var right: float = min(x_max, vw - edge_margin)
	global_position.x = clamp(global_position.x, left, right)
	if Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()
	_check_agent_collision()

func _check_agent_collision() -> void:
	# Cannon dies if touching an agent, then respawns safely
	var agents := get_tree().get_nodes_in_group("agent")
	for a in agents:
		var n := a as Node2D
		if n and n.global_position.distance_to(global_position) < collide_radius + 12.0:
			_respawn_safe()
			return

func _respawn_safe() -> void:
	var widths: float = x_max - x_min
	var candidates: Array = [0.25, 0.5, 0.75]
	for f in candidates:
		var px: float = x_min + widths * float(f)
		if _is_safe_x(px):
			global_position.x = px
			velocity = Vector2.ZERO
			return
	global_position.x = (x_min + x_max) / 2.0
	velocity = Vector2.ZERO

func _is_safe_x(px: float) -> bool:
	var agents := get_tree().get_nodes_in_group("agent")
	for a in agents:
		var n := a as Node2D
		if n and abs(n.global_position.x - px) < 140.0:
			return false
	return true

func shoot() -> void:
	if bullet_scene == null: return
	var bullet = bullet_scene.instantiate()
	var bullets := get_tree().get_first_node_in_group("bullets")
	if bullets == null:
		bullets = Node2D.new()
		bullets.name = "Bullets"
		bullets.add_to_group("bullets")
		get_tree().current_scene.add_child(bullets)
	bullets.add_child(bullet)
	bullet.global_position = muzzle.global_position
