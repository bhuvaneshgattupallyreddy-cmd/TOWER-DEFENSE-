extends Node2D

@export var tower_scenes: Array[PackedScene] = []
@export var enemy_scene: PackedScene
@export var bat_scene: PackedScene

@onready var enemy_path: Path2D = $EnemyPath
@onready var info_label: Label = $UI/InfoLabel
@onready var restart_button: Button = $UI/RestartButton


const SFX_PLACE = preload("res://audio/place.ogg")
const SFX_ERROR = preload("res://audio/error.ogg")
const SFX_DEATH = preload("res://audio/death.ogg")
const SFX_WIN = preload("res://audio/win.ogg")
const SFX_LOSE = preload("res://audio/lose.ogg")

func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
	var p := AudioStreamPlayer.new()
	p.process_mode = Node.PROCESS_MODE_ALWAYS
	p.stream = stream
	p.volume_db = volume_db
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


var ghost: Node2D
var selected: int = 0

var gold: int = 60
var lives: int = 10
var max_waves: int = 10
var game_over: bool = false

var wave: int = 0
var to_spawn: int = 0
var spawn_index: int = 0
var spawn_timer: float = 0.0
var wave_delay: float = 3.0

func _ready() -> void:
	restart_button.hide()
	restart_button.pressed.connect(_on_restart_pressed)
	_select_tower(0)
	_start_next_wave()

func _process(delta: float) -> void:
	_update_ghost()
	if game_over:
		return
	if to_spawn > 0:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			_spawn_enemy()
			to_spawn -= 1
			spawn_timer = 1.0
	elif get_tree().get_nodes_in_group("enemies").is_empty():
		if wave >= max_waves:
			_end_game("YOU WIN!  click to play again")
			return
		wave_delay -= delta
		if wave_delay <= 0.0:
			wave_delay = 3.0
			_start_next_wave()

func _end_game(message: String) -> void:
	if game_over:
		return
	game_over = true
	play_sfx(SFX_WIN if message.begins_with("YOU WIN") else SFX_LOSE)
	ghost.hide()
	restart_button.text = message
	restart_button.show()
	get_tree().paused = true

func _select_tower(i: int) -> void:
	if i < 0 or i >= tower_scenes.size():
		return
	selected = i
	if is_instance_valid(ghost):
		ghost.queue_free()
	ghost = tower_scenes[i].instantiate()
	ghost.is_ghost = true
	add_child(ghost)
	_update_ui()

func _snap(p: Vector2) -> Vector2:
	return Vector2(floor(p.x / 16.0), floor(p.y / 16.0)) * 16.0 + Vector2(8, 8)

func _update_ghost() -> void:
	ghost.global_position = _snap(get_global_mouse_position())
	if gold >= ghost.cost:
		ghost.modulate = Color(1, 1, 1, 0.5)
	else:
		ghost.modulate = Color(1, 0.3, 0.3, 0.5)

func _start_next_wave() -> void:
	wave += 1
	to_spawn = 4 + wave * 2
	spawn_index = 0
	spawn_timer = 0.0
	_update_ui()

func _spawn_enemy() -> void:
	var use_bat: bool = wave >= 2 and bat_scene != null and spawn_index % 3 == 2
	spawn_index += 1
	var e: PathFollow2D
	if use_bat:
		e = bat_scene.instantiate()
	else:
		e = enemy_scene.instantiate()
	e.max_health += int(wave * e.health_per_wave)
	e.died.connect(_on_enemy_died)
	e.reached_end.connect(_on_enemy_reached_end)
	enemy_path.add_child(e)

func _on_enemy_died(reward: int) -> void:
	play_sfx(SFX_DEATH, -6.0)
	gold += reward
	_update_ui()

func _on_enemy_reached_end() -> void:
	lives -= 1
	_update_ui()
	if lives <= 0:
		_end_game("GAME OVER  click to restart")

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _update_ui() -> void:
	info_label.text = "Gold: %d   Lives: %d   Wave: %d / %d\nPlacing: %s (%d gold)   [1] Mage  [2] Archer  [3] Bomber" % [gold, lives, wave, max_waves, ghost.tower_name, ghost.cost]

func _unhandled_input(event: InputEvent) -> void:
	if game_over:
		return
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			_select_tower(0)
		elif event.keycode == KEY_2:
			_select_tower(1)
		elif event.keycode == KEY_3:
			_select_tower(2)
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if gold < ghost.cost:
			play_sfx(SFX_ERROR, -6.0)
			return
		play_sfx(SFX_PLACE)
		gold -= ghost.cost
		_update_ui()
		var tower: Node2D = tower_scenes[selected].instantiate()
		add_child(tower)
		tower.global_position = _snap(get_global_mouse_position())
