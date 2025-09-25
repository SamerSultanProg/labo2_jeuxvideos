extends CharacterBody2D
class_name Boid

@export var max_speed: float = 140.0
@export var max_force: float = 220.0
@export var neighbor_radius: float = 110.0
@export var separation_radius: float = 38.0
@export var weight_separation: float = 1.5
@export var weight_alignment: float = 1.0
@export var weight_cohesion: float = 1.0
@export var rail_y: float = 640.0
@export var floor_repulsion: float = 800.0
@export var world_min := Vector2(32, 32)
@export var world_max := Vector2(1248, 680)

var vel: Vector2 = Vector2(randf_range(-1,1), randf_range(-1,0)).normalized() * 100.0

func _ready() -> void:
	add_to_group("agent")

func _physics_process(dt: float) -> void:
	var agents: Array = get_tree().get_nodes_in_group("agent")
	var steer_sep: Vector2 = Vector2.ZERO
	var steer_align: Vector2 = Vector2.ZERO
	var steer_coh: Vector2 = Vector2.ZERO
	var c_sep := 0
	var c_align := 0
	var c_coh := 0
	for n in agents:
		if n == self: continue
		var n2 := n as Node2D
		if n2 == null: continue
		var to: Vector2 = n2.global_position - global_position
		var d: float = to.length()
		if d < 0.001: continue
		if d < separation_radius:
			steer_sep -= to.normalized() / max(d, 1.0); c_sep += 1
		if d < neighbor_radius:
			var b := n as Boid
			if b != null: steer_align += b.vel
			steer_coh += n2.global_position
			c_align += 1; c_coh += 1
	if c_sep > 0:
		steer_sep = (steer_sep / c_sep).normalized() * max_speed - vel
	if c_align > 0:
		steer_align = ((steer_align / c_align).limit_length(max_speed)) - vel
	if c_coh > 0:
		var target: Vector2 = (steer_coh / c_coh) - global_position
		steer_coh = target.normalized() * max_speed - vel

	var force: Vector2 = steer_sep * weight_separation + steer_align * weight_alignment + steer_coh * weight_cohesion

	var d_floor := rail_y - global_position.y
	if d_floor < 120.0:
		force.y -= floor_repulsion * (1.0 - clamp(d_floor / 120.0, 0.0, 1.0)) * dt

	force = force.limit_length(max_force)
	vel = (vel + force * dt).limit_length(max_speed)
	velocity = vel
	move_and_slide()

	if global_position.x < world_min.x:
		global_position.x = world_min.x; vel.x = abs(vel.x)
	elif global_position.x > world_max.x:
		global_position.x = world_max.x; vel.x = -abs(vel.x)
	if global_position.y > rail_y - 8.0:
		global_position.y = rail_y - 8.0; vel.y = min(vel.y, -40.0)
