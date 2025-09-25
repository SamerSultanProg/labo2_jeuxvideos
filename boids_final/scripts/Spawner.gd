extends Node2D
class_name AgentSpawner

@export var boid_scene: PackedScene
@export var initial_count: int = 12
@export var rail_y: float = 640.0
@export var margin_from_rail: float = 120.0
@export var spawn_interval_sec: float = 0.0
@export var area_min := Vector2(80,80)
@export var area_max := Vector2(1200,440)
@export var agents_path: NodePath = NodePath("../Agents")

var agents_node: Node = null

func _ready() -> void:
	add_to_group("spawner")
	randomize()
	agents_node = get_node_or_null(agents_path)
	if agents_node == null:
		agents_node = get_tree().get_first_node_in_group("agents_container")
	if agents_node == null:
		agents_node = Node2D.new()
		agents_node.name = "Agents"
		agents_node.add_to_group("agents_container")
		get_parent().add_child(agents_node)

	for i in initial_count:
		spawn_one_far_from_rail()
	if spawn_interval_sec > 0.0:
		var t := Timer.new()
		add_child(t)
		t.wait_time = spawn_interval_sec
		t.timeout.connect(spawn_one_far_from_rail)
		t.start()

func spawn_one_far_from_rail() -> void:
	if boid_scene == null: return
	var b = boid_scene.instantiate()
	agents_node.add_child(b)
	var x = randf_range(area_min.x, area_max.x)
	var y = randf_range(area_min.y, min(area_max.y, rail_y - margin_from_rail))
	b.global_position = Vector2(x,y)
	b.modulate = Color.from_hsv(randf(), 0.85, 1.0)
