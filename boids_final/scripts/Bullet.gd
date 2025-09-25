extends Area2D
@export var speed: float = 900.0
@export var ttl: float = 2.5

func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)
	add_to_group("bullet")

func _process(delta: float) -> void:
	position.y -= speed * delta
	ttl -= delta
	if ttl <= 0.0 or not get_viewport_rect().has_point(global_position):
		queue_free()

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("agent"):
		body.queue_free()
		queue_free()
		get_tree().call_group("spawner", "spawn_one_far_from_rail")
