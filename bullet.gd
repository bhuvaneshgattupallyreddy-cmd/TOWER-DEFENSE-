extends Node2D

var target: Node2D = null
var speed: float = 240.0
var damage: int = 1
var splash_radius: float = 0.0
const SFX_BOOM = preload("res://audio/explosion.ogg")

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	var dir: Vector2 = target.global_position - global_position
	if dir.length() < speed * delta + 2.0:
		_hit()
	else:
		global_position += dir.normalized() * speed * delta

func _hit() -> void:
	if splash_radius > 0.0:
		get_tree().current_scene.play_sfx(SFX_BOOM, -4.0)
		var center: Vector2 = target.global_position
		for e in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(e) and e.global_position.distance_to(center) <= splash_radius:
				e.take_damage(damage)
	else:
		target.take_damage(damage)
	queue_free()

func _draw() -> void:
	if splash_radius > 0.0:
		draw_circle(Vector2.ZERO, 4.0, Color(1, 0.5, 0.1))
	else:
		draw_circle(Vector2.ZERO, 2.5, Color(1, 0.9, 0.2))
