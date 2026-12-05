class_name ShadowDecoy
extends Node3D
## Damageable, expiring lure used by the Shadow Assassin's decoy mastery.
@export_range(0.1, 10.0, 0.1) var lifetime_seconds: float = 1.5
@export_range(1.0, 1000.0, 1.0) var max_health: float = 15.0
var _remaining: float
var _health: HealthComponent
func _ready() -> void:
	add_to_group("decoys")
	_remaining = lifetime_seconds
	_health = HealthComponent.new()
	_health.name = "HealthComponent"
	_health.max_health = max_health
	add_child(_health)
	_health.died.connect(_on_died)
	var visual := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.35
	mesh.height = 0.7
	visual.mesh = mesh
	visual.position.y = 0.4
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.28, 0.12, 0.48, 0.65)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true
	material.emission = Color(0.2, 0.08, 0.4, 1.0)
	visual.material_override = material
	add_child(visual)
func _process(delta: float) -> void:
	_remaining -= delta
	if _remaining <= 0.0:
		queue_free()
func _on_died(_source: Node) -> void:
	queue_free()
