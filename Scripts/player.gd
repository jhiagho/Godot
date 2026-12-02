extends CharacterBody2D

@export var speed: float = 300.0
@export var invulnerability_time: float = 0.6

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var hurtbox: Area2D = get_node_or_null("Hurtbox")
@onready var damage_numbers_origin = $DamegeNumber

var invulnerable_timer: float = 0.0


func _ready() -> void:
	add_to_group("player")
	GameState.player_died.connect(_on_player_died)
	if hurtbox == null:
		push_warning("Player: nó 'Hurtbox' (Area2D) não encontrado, o jogador não levará dano.")


func _physics_process(delta: float) -> void:
	# Movimento em 8 direções (WASD / setas)
	var direction := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = direction * speed
	move_and_slide()

	_update_animation(direction)
	_check_contact_damage(delta)


func _update_animation(direction: Vector2) -> void:
	var target := "walk" if direction != Vector2.ZERO else "idle"

	if direction.x != 0:
		anim.flip_h = direction.x < 0

	if anim.animation != target and anim.sprite_frames.has_animation(target):
		anim.play(target)


func _check_contact_damage(delta: float) -> void:
	invulnerable_timer -= delta
	if hurtbox == null or invulnerable_timer > 0.0:
		return

	for body in hurtbox.get_overlapping_bodies():
		if body.is_in_group("enemies"):
			take_damage(body.contact_damage)
			break


func take_damage(amount: int) -> void:
	GameState.damage(amount)
	DamageNumbers.display_number(amount, damage_numbers_origin.global_position,0)
	invulnerable_timer = invulnerability_time
	# Pisca em vermelho
	anim.modulate = Color(1, 0.4, 0.4)
	var tween := create_tween()
	tween.tween_property(anim, "modulate", Color.WHITE, invulnerability_time)


func _on_player_died() -> void:
	# Game over simples: zera tudo e reinicia a cena
	GameState.reset()
	get_tree().reload_current_scene.call_deferred()
