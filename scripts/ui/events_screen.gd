class_name EventsScreen
extends Control

signal campaign_requested()
signal missions_requested()

@onready var patrol_status: Label = $ScrollContainer/Content/PatrolCard/VBox/PatrolStatus
@onready var patrol_button: Button = $ScrollContainer/Content/PatrolCard/VBox/PatrolButton

var _patrol_refresh_elapsed: float = 0.0

func _ready() -> void:
	_refresh_patrol()
	var tower_button := get_node_or_null("ScrollContainer/Content/TowerCard/VBox/TowerButton") as Button
	var missions_button := get_node_or_null("ScrollContainer/Content/MissionsCard/VBox/MissionsButton") as Button
	if tower_button:
		tower_button.pressed.connect(func(): campaign_requested.emit())
	if missions_button:
		missions_button.pressed.connect(func(): missions_requested.emit())
	if patrol_button:
		patrol_button.pressed.connect(_claim_patrol)
	visibility_changed.connect(func():
		if is_visible_in_tree():
			_refresh_patrol()
	)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_patrol_refresh_elapsed += delta
	if _patrol_refresh_elapsed >= 1.0:
		_patrol_refresh_elapsed = 0.0
		_refresh_patrol()

func _refresh_patrol() -> void:
	if not patrol_status or not patrol_button:
		return
	if not SaveManager:
		patrol_status.text = "Patrol rewards are unavailable."
		patrol_button.text = "UNAVAILABLE"
		patrol_button.disabled = true
		return
	var status: Dictionary = SaveManager.get_patrol_reward_status()
	if bool(status.get("ready", false)):
		patrol_status.text = "Your patrol reward is ready to claim."
		patrol_button.text = "CLAIM GOLD"
		patrol_button.disabled = false
	else:
		var remaining: int = int(status.get("seconds_remaining", 0))
		@warning_ignore("integer_division")
		var hours: int = remaining / 3600
		@warning_ignore("integer_division")
		var minutes: int = (remaining % 3600) / 60
		var seconds: int = remaining % 60
		patrol_status.text = "Next reward in %02d:%02d:%02d" % [hours, minutes, seconds]
		patrol_button.text = "PATROL ACTIVE"
		patrol_button.disabled = true

func _claim_patrol() -> void:
	if not SaveManager or not patrol_button:
		return
	var result: Dictionary = SaveManager.claim_patrol_rewards()
	if bool(result.get("ready", false)):
		var reward_gold := int(result.get("gold", 0))
		patrol_status.text = "Patrol claimed · +%d Gold" % reward_gold
		patrol_button.text = "CLAIMED"
		patrol_button.disabled = true
		if AudioManager:
			AudioManager.play_sfx("shop_buy")
		# Refresh on the next tick to show the newly-started cooldown.
		_patrol_refresh_elapsed = 0.0
	else:
		_refresh_patrol()
