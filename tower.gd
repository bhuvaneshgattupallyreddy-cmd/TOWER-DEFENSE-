extends Node2D

@export var tower_name: String = "Mage"
@export var cost: int = 20
@export var damage: int = 1
@export var splash_radius: float = 0.0
@export var bullet_scene: PackedScene
@export var attack_range: float = 70.0
@export var fire_rate: float = 1.0
const SFX := {
	"Mage": preload("res://audio/mage.ogg"),
	"Archer": preload("res://audio/archer.ogg"),
	"Bomber": preload("res://audio/bomber_shot.ogg"),
}
var cooldown: float = 0.0
var is_ghost: bool = false
var show_range: bool = false

func _process(delta: float) -> void:
	if is_ghost:
		if not show_range:
			show_range = true
			queue_redraw()
		return
	var hovering: bool = get_global_mouse_position().distance_to(global_position) < 9.0
	if hovering != show_range:
		show_range = hovering
		queue_redraw()
	cooldown -= delta
	if cooldown > 0.0:
		return
	var target: Node2D = _find_target()
	if target != null:
		_shoot(target)
		cooldown = 1.0 / fire_rate

func _find_target() -> Node2D:
	var best: Node2D = null
	var best_dist: float = attack_range
	for e in get_tree().get_nodes_in_group("enemies"):
		var d: float = global_position.distance_to(e.global_position)
		if d <= best_dist:
			best = e
			best_dist = d
	return best

func _shoot(target: Node2D) -> void:
	var b: Node2D = bullet_scene.instantiate()
	b.target = target
	b.damage = damage
	b.splash_radius = splash_radius
	get_tree().current_scene.add_child(b)
	b.global_position = global_position
	if SFX.has(tower_name):
		get_tree().current_scene.play_sfx(SFX[tower_name], -10.0)

func _draw() -> void:
	if show_range:
		draw_circle(Vector2.ZERO, attack_range, Color(1, 1, 1, 0.12))
		draw_arc(Vector2.ZERO, attack_range, 0.0, TAU, 48, Color(1, 1, 1, 0.5), 1.0)
