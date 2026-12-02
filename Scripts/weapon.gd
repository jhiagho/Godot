extends Node2D

@export var projectile_scene: PackedScene
@export var fire_rate: float = 0.5     # segundos entre tiros
@export var attack_range: float = 400.0
@export var damage: int = 1

var cooldown: float = 0.0


func _physics_process(delta: float) -> void:
	cooldown -= delta

	var target := _get_nearest_enemy()
	if target == null:
		return

	# Mira no inimigo mais próximo
	look_at(target.global_position)

	if cooldown <= 0.0:
		_shoot(target)
		cooldown = fire_rate


func _get_nearest_enemy() -> Node2D:
	var nearest: Node2D = null
	var best_dist := attack_range

	for enemy in get_tree().get_nodes_in_group("enemies"):
		var dist := global_position.distance_to(enemy.global_position)
		if dist < best_dist:
			best_dist = dist
			nearest = enemy

	return nearest


func _shoot(target: Node2D) -> void:
	if projectile_scene == null:
		return

	var projectile := projectile_scene.instantiate()
	projectile.global_position = global_position
	projectile.direction = global_position.direction_to(target.global_position)
	projectile.damage = damage
	get_tree().current_scene.add_child(projectile)
