extends Node
# Autoload "GameState": guarda vida, moedas, XP e nível do jogador.

signal health_changed(current: int, maximum: int)
signal coins_changed(total: int)
signal xp_changed(current: int, needed: int, level: int)
signal leveled_up(level: int)
signal player_died

const START_MAX_HEALTH := 10
const START_XP_TO_NEXT := 5

var max_health: int = START_MAX_HEALTH
var health: int = START_MAX_HEALTH
var coins: int = 0
var xp: int = 0
var xp_to_next: int = START_XP_TO_NEXT
var level: int = 1


func reset() -> void:
	max_health = START_MAX_HEALTH
	health = max_health
	coins = 0
	xp = 0
	xp_to_next = START_XP_TO_NEXT
	level = 1
	emit_all()


func emit_all() -> void:
	health_changed.emit(health, max_health)
	coins_changed.emit(coins)
	xp_changed.emit(xp, xp_to_next, level)


func damage(amount: int) -> void:
	if health <= 0:
		return
	health = max(health - amount, 0)
	health_changed.emit(health, max_health)
	if health == 0:
		player_died.emit()


func heal(amount: int) -> void:
	health = min(health + amount, max_health)
	health_changed.emit(health, max_health)


# Moedas e XP são separados: a moeda só soma moedas
func add_coin(value: int) -> void:
	coins += value
	coins_changed.emit(coins)


func add_xp(amount: int) -> void:
	xp += amount
	while xp >= xp_to_next:
		xp -= xp_to_next
		level += 1
		xp_to_next = int(xp_to_next * 1.4) + 2
		# Bônus de nível: +1 de vida máxima e cura 1
		max_health += 1
		health = min(health + 1, max_health)
		health_changed.emit(health, max_health)
		leveled_up.emit(level)
	xp_changed.emit(xp, xp_to_next, level)
