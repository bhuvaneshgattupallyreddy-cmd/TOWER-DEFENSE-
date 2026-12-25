extends PathFollow2D

signal died(reward: int)
signal reached_end

@export var speed: float = 60.0
@export var max_health: int = 2
@export var health_per_wave: float = 1.0
@export var reward: int = 5
var health: int
var finished: bool = false

func _ready() -> void:
	loop = false
	rotates = false
	health = max_health
	add_to_group("enemies")

func _process(delta: float) -> void:
	if finished:
		return
	progress += speed * delta
	if progress_ratio >= 1.0:
		finished = true
		reached_end.emit()
		queue_free()

func take_damage(amount: int) -> void:
	if finished:
		return
	health -= amount
	queue_redraw()
	if health <= 0:
		finished = true
		died.emit(reward)
		queue_free()

func _draw() -> void:
	if health >= max_health:
		return
	var w: float = 14.0
	var ratio: float = clampf(float(health) / float(max_health), 0.0, 1.0)
	draw_rect(Rect2(-w / 2.0, -12.0, w, 2.0), Color(0.25, 0.0, 0.0))
	draw_rect(Rect2(-w / 2.0, -12.0, w * ratio, 2.0), Color(0.2, 0.9, 0.2))
