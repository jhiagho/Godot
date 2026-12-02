extends Area2D

@export var speed: float = 600.0
@export var lifetime: float = 1.5

var direction: Vector2 = Vector2.RIGHT
var damage: int = 1


func _ready() -> void:
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)
	# Some sozinho depois de um tempo, caso não acerte nada
	get_tree().create_timer(lifetime).timeout.connect(queue_free)


func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		queue_free()
