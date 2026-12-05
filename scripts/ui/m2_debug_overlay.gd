extends CanvasLayer
## Compact combat diagnostics for the M2 greybox arena.

@export var player_path: NodePath
@export var enemy_path: NodePath

@onready var _label: Label = $Panel/Label
var _player: Node3D
var _enemy: EnemyController


func _ready() -> void:
	_player = get_node_or_null(player_path) as Node3D
	_enemy = get_node_or_null(enemy_path) as EnemyController


func _process(_delta: float) -> void:
	if _player == null or _enemy == null:
		return
	var hp := _player.get_node_or_null("HealthComponent") as HealthComponent
	var combat := _player.get_node_or_null("PlayerCombatController") as PlayerCombatController
	var enemy_hp := _enemy.get_node_or_null("HealthComponent") as HealthComponent
	var dodge := _player.get_node_or_null("DodgeController") as DodgeController
	_label.text = "M2 COMBAT DEBUG\nPlayer HP: %.0f / %.0f\nTarget: %s | Attack CD: %.2fs\nEnemy: %s | HP: %.0f / %.0f\nDodge: %s | Protected: %s" % [
		hp.current_health if hp else 0.0, hp.max_health if hp else 0.0,
		combat.current_target.name if combat and is_instance_valid(combat.current_target) else "None",
		combat.cooldown_remaining if combat else 0.0,
		_enemy.get_state_name() if _enemy.has_method("get_state_name") else str(_enemy.state),
		enemy_hp.current_health if enemy_hp else 0.0, enemy_hp.max_health if enemy_hp else 0.0,
		dodge.get_state_name() if dodge else "N/A", str(dodge.is_protected_window_active()) if dodge else "false"
	]
