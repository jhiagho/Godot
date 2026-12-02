extends Node2D

@export var enemy_scene: PackedScene
@export var arena_size: Vector2 = Vector2(1280, 720)
@export var margin: float = 40.0
@export var spawn_interval: float = 1.5

var timer: Timer


func _ready() -> void:
	# Cria o Timer por código, sem depender de um nó na cena
	timer = Timer.new()
	timer.wait_time = spawn_interval
	timer.timeout.connect(_spawn_enemy)
	add_child(timer)
	timer.start()


func _spawn_enemy() -> void:
	if enemy_scene == null:
		return

	var enemy := enemy_scene.instantiate()
	enemy.global_position = _random_edge_position()
	get_parent().add_child(enemy)


func _random_edge_position() -> Vector2:
	# Sorteia um dos 4 lados e uma posição ao longo dele
	match randi() % 4:
		0: return Vector2(randf_range(0, arena_size.x), margin)                 # cima
		1: return Vector2(randf_range(0, arena_size.x), arena_size.y - margin)  # baixo
		2: return Vector2(margin, randf_range(0, arena_size.y))                 # esquerda
		_: return Vector2(arena_size.x - margin, randf_range(0, arena_size.y))  # direita
