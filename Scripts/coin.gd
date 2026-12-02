extends Area2D

@export var value: int = 1
@export var magnet_range: float = 120.0
@export var magnet_speed: float = 450.0

var player: Node2D


func _ready() -> void:
	player = get_tree().get_first_node_in_group("player")
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	# Ímã: a moeda voa até o jogador quando ele chega perto
	if global_position.distance_to(player.global_position) <= magnet_range:
		global_position = global_position.move_toward(player.global_position, magnet_speed * delta)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		GameState.add_coin(value)
		queue_free()
