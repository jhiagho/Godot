extends Area2D

@export var heal_amount: int = 3
@export var magnet_range: float = 100.0
@export var magnet_speed: float = 400.0

var player: Node2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	# Só atrai o item se o jogador estiver machucado
	if not is_instance_valid(player) or GameState.health >= GameState.max_health:
		return
	if global_position.distance_to(player.global_position) <= magnet_range:
		global_position = global_position.move_toward(player.global_position, magnet_speed * delta)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	# Com a vida cheia, o item fica no chão para depois
	if GameState.health >= GameState.max_health:
		return
	GameState.heal(heal_amount)
	queue_free()
