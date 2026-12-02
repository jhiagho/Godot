extends CanvasLayer

# Arraste os nós para estes campos no Inspector
@export var health_bar: TextureProgressBar
@export var xp_bar: TextureProgressBar
@export var coin_label: Label
@export var level_label: Label
@export var health_label: Label  # opcional (ex.: "7 / 10")


func _ready() -> void:
	GameState.health_changed.connect(_on_health_changed)
	GameState.coins_changed.connect(_on_coins_changed)
	GameState.xp_changed.connect(_on_xp_changed)
	GameState.emit_all()  # atualiza a tela com os valores atuais


func _on_health_changed(current: int, maximum: int) -> void:
	if health_bar:
		health_bar.max_value = maximum
		health_bar.value = current
	if health_label:
		health_label.text = "%d / %d" % [current, maximum]


func _on_coins_changed(total: int) -> void:
	if coin_label:
		coin_label.text = str(total)


func _on_xp_changed(current: int, needed: int, level: int) -> void:
	if xp_bar:
		xp_bar.max_value = needed
		xp_bar.value = current
	if level_label:
		level_label.text = "LV %d" % level
