extends CharacterBody2D

@export var speed: float = 100.0
@export var max_health: int = 3
@export var contact_damage: int = 1

@export_group("Recompensas")
@export var xp_reward: int = 1
@export var coin_scene: PackedScene
@export var coin_value: int = 1
@export var heal_scene: PackedScene
@export_range(0.0, 1.0) var heal_drop_chance: float = 0.1

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var damage_numbers_origin = $DamageNumbersOrigin

var health: int
var dead: bool = false
var player: Node2D


func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")
	if anim.sprite_frames and anim.sprite_frames.has_animation("walk"):
		anim.play("walk")


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(player):
		return

	var direction := global_position.direction_to(player.global_position)
	velocity = direction * speed
	move_and_slide()

	if direction.x != 0:
		anim.flip_h = direction.x < 0


func take_damage(amount: int) -> void:
	if dead:
		return
	health -= amount
	DamageNumbers.display_number(amount,damage_numbers_origin.global_position,1)
	_flash()
	if health <= 0:
		die()


func die() -> void:
	dead = true
	GameState.add_xp(xp_reward)  # XP vem direto da morte do inimigo
	_drop(coin_scene, coin_value)
	if randf() < heal_drop_chance:
		_drop(heal_scene)
	queue_free()


func _drop(scene: PackedScene, value: int = 0) -> void:
	if scene == null:
		return
	var item := scene.instantiate()
	# Pequeno desvio para itens não nascerem empilhados
	item.position = global_position + Vector2(randf_range(-12, 12), randf_range(-12, 12))
	if value > 0:
		item.value = value
	# Adiciona de forma adiada: estamos dentro de um callback de física
	get_tree().current_scene.add_child.call_deferred(item)


func _flash() -> void:
	anim.modulate = Color(1, 0.4, 0.4)
	var tween := create_tween()
	tween.tween_property(anim, "modulate", Color.WHITE, 0.1)
