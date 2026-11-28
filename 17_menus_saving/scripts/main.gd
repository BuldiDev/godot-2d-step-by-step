extends Node2D

# The board: 17 x 8 cells of 18 x 18 pixels
const CELL_SIZE = 18
const GRID_SIZE = Vector2i(17, 8)
const BOARD_POSITION = Vector2(7, 24)

# Speed: seconds between two steps of the snake
const START_STEP_TIME = 0.16
const MIN_STEP_TIME = 0.06
const SPEED_UP = 0.96

# Screen shake: strength in pixels and how fast it fades (pixels per second)
const SHAKE_STRENGTH = 4.0
const SHAKE_DECAY = 16.0

# The Kenney tile sheet: tiles of 18 x 18 pixels, found by column and row
const TILES = preload("res://assets/tilemap_packed.png")
const TILE_SIZE = 18
const GRASS_TOP_LEFT = Vector2i(17, 0)
const BODY_TILE = Vector2i(9, 0)
const HEAD_TILE = Vector2i(11, 1)
const FOOD_TILE = Vector2i(4, 2)

# Tints multiplied with the tiles
const SHADE = Color(0.9, 0.9, 0.9)
const CORAL = Color("#EF5B5B")

# Juice switches: turn them off in the Inspector to feel the difference
@export var use_squash = true
@export var use_particles = true
@export var use_shake = true
@export var use_hit_stop = true
@export var use_flash = true
@export var use_random_pitch = true

var snake = []
var direction = Vector2i.RIGHT
var next_direction = Vector2i.RIGHT
var food = Vector2i.ZERO
var score = 0
var game_over = false
var food_scale = 1.0
var head_stretch = 0.0
var flash = 0.0
var shake_amount = 0.0

@onready var step_timer = $StepTimer
@onready var camera = $Camera2D
@onready var eat_particles = $EatParticles
@onready var death_particles = $DeathParticles
@onready var eat_sound = $EatSound
@onready var death_sound = $DeathSound
@onready var score_label = $HUD/ScoreLabel
@onready var message_label = $HUD/MessageLabel
@onready var best_label = $HUD/BestLabel
@onready var pause_menu = $PauseMenu


func _ready():
	# The head is the first element of the array, the tail is the last one
	snake = [Vector2i(5, 4), Vector2i(4, 4), Vector2i(3, 4)]
	message_label.hide()
	best_label.text = "Best: " + str(Game.best_score)
	place_food()
	step_timer.wait_time = START_STEP_TIME
	step_timer.start()


func _process(delta):
	update_shake(delta)

	if game_over:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
		elif Input.is_action_just_pressed("pause"):
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
		return

	if Input.is_action_just_pressed("move_up"):
		try_turn(Vector2i.UP)
	elif Input.is_action_just_pressed("move_down"):
		try_turn(Vector2i.DOWN)
	elif Input.is_action_just_pressed("move_left"):
		try_turn(Vector2i.LEFT)
	elif Input.is_action_just_pressed("move_right"):
		try_turn(Vector2i.RIGHT)


func _draw():
	draw_board()
	draw_food()
	draw_snake()


func try_turn(new_direction):
	# The snake can never turn back onto its own neck
	if new_direction != -direction:
		next_direction = new_direction


func step():
	direction = next_direction
	var new_head = snake[0] + direction

	if not is_inside_grid(new_head):
		die()
		return

	var ate_food = new_head == food
	if not ate_food:
		snake.pop_back()  # drop the tail: the length stays the same

	if snake.has(new_head):
		die()
		return

	snake.push_front(new_head)
	if ate_food:
		eat()
	squash_head()
	queue_redraw()


func is_inside_grid(cell):
	return cell.x >= 0 and cell.y >= 0 and cell.x < GRID_SIZE.x and cell.y < GRID_SIZE.y


func cell_to_pixel(cell):
	# The CENTER of a cell, in pixels
	return BOARD_POSITION + Vector2(cell) * CELL_SIZE + Vector2(CELL_SIZE, CELL_SIZE) / 2


func place_food():
	var free_cells = []
	for x in range(GRID_SIZE.x):
		for y in range(GRID_SIZE.y):
			var cell = Vector2i(x, y)
			if not snake.has(cell):
				free_cells.append(cell)
	food = free_cells.pick_random()
	pop_food()


func eat():
	score += 1
	score_label.text = "Score: " + str(score)
	play_sound(eat_sound)
	burst(eat_particles, cell_to_pixel(food))
	pop_score()
	place_food()
	# Every heart makes the next steps a little shorter
	step_timer.wait_time = max(MIN_STEP_TIME, step_timer.wait_time * SPEED_UP)


func die():
	game_over = true
	pause_menu.can_pause = false
	step_timer.stop()
	var is_record = Game.submit_score(score)
	update_message(is_record)
	play_sound(death_sound)
	burst(death_particles, cell_to_pixel(snake[0]))
	flash_snake()
	hit_stop()
	start_shake()
	show_message()
	queue_redraw()


# --- Juice ---------------------------------------------------------------

func play_sound(player):
	player.pitch_scale = 1.0
	if use_random_pitch:
		player.pitch_scale = randf_range(0.9, 1.15)
	player.play()


func burst(particles, where):
	if use_particles:
		particles.position = where
		particles.restart()


func pop_food():
	var tween = create_tween()
	tween.tween_method(set_food_scale, 0.0, 1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func set_food_scale(value):
	food_scale = value
	queue_redraw()


func squash_head():
	if not use_squash:
		return
	var tween = create_tween()
	tween.tween_method(set_head_stretch, 1.0, 0.0, 0.15).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func set_head_stretch(value):
	head_stretch = value
	queue_redraw()


func pop_score():
	score_label.pivot_offset = score_label.size / 2
	score_label.scale = Vector2(1.4, 1.4)
	var tween = create_tween()
	tween.tween_property(score_label, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func flash_snake():
	if not use_flash:
		return
	var tween = create_tween()
	tween.tween_method(set_flash, 1.0, 0.0, 0.3)


func set_flash(value):
	flash = value
	queue_redraw()


func hit_stop():
	if not use_hit_stop:
		return
	# Slow the whole game down for a moment, then restore it
	Engine.time_scale = 0.05
	var timer = get_tree().create_timer(0.08, true, false, true)
	timer.timeout.connect(_on_hit_stop_timeout)


func start_shake():
	if use_shake:
		shake_amount = SHAKE_STRENGTH


func update_shake(delta):
	shake_amount = move_toward(shake_amount, 0.0, SHAKE_DECAY * delta)
	camera.offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amount


func show_message():
	message_label.show()
	message_label.pivot_offset = message_label.size / 2
	message_label.scale = Vector2(0.6, 0.6)
	var tween = create_tween()
	tween.tween_property(message_label, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func update_message(is_record):
	var record_line = "Best: " + str(Game.best_score)
	if is_record:
		record_line = "New best score: " + str(score)
	best_label.text = "Best: " + str(Game.best_score)
	message_label.text = "Game Over\n" + record_line + "\nPress Enter to restart\nPress Esc for the menu"


# --- Drawing -------------------------------------------------------------

func tile_region(atlas_coords):
	# The rectangle of one tile inside the sheet, in pixels
	return Rect2(Vector2(atlas_coords) * TILE_SIZE, Vector2(TILE_SIZE, TILE_SIZE))


func draw_tile(atlas_coords, center, size, tint = Color.WHITE):
	# Draw one tile of the sheet centered on a point; size is a Vector2
	var target = Rect2(center - size / 2, size)
	draw_texture_rect_region(TILES, target, tile_region(atlas_coords), tint)


func grass_tile(cell):
	# Pick a piece of the 3 x 3 hedge block: corner, edge or middle
	var column = 1
	if cell.x == 0:
		column = 0
	elif cell.x == GRID_SIZE.x - 1:
		column = 2
	var row = 1
	if cell.y == 0:
		row = 0
	elif cell.y == GRID_SIZE.y - 1:
		row = 2
	return GRASS_TOP_LEFT + Vector2i(column, row)


func draw_board():
	var cell_size = Vector2(CELL_SIZE, CELL_SIZE)
	for x in range(GRID_SIZE.x):
		for y in range(GRID_SIZE.y):
			var cell = Vector2i(x, y)
			var tint = Color.WHITE
			if (x + y) % 2 == 0:
				tint = SHADE  # a checkerboard helps the eye count cells
			draw_tile(grass_tile(cell), cell_to_pixel(cell), cell_size, tint)


func draw_food():
	var size = CELL_SIZE * food_scale
	draw_tile(FOOD_TILE, cell_to_pixel(food), Vector2(size, size))


func draw_snake():
	var segment = Vector2(CELL_SIZE, CELL_SIZE)
	for i in range(1, snake.size()):
		draw_tile(BODY_TILE, cell_to_pixel(snake[i]), segment)
		draw_flash(cell_to_pixel(snake[i]), segment)
	draw_head()


func draw_head():
	# Stretch the head along the direction of movement, squash it across
	var forward = abs(Vector2(direction))
	var across = Vector2(1, 1) - forward
	var size = Vector2(CELL_SIZE, CELL_SIZE)
	size += forward * size * 0.35 * head_stretch
	size -= across * size * 0.2 * head_stretch
	var tint = Color.WHITE
	if game_over:
		tint = CORAL
	draw_tile(HEAD_TILE, cell_to_pixel(snake[0]), size, tint)
	draw_flash(cell_to_pixel(snake[0]), size)


func draw_flash(center, size):
	# A white square on top of a tile that fades out with "flash"
	if flash > 0.0:
		var target = Rect2(center - size / 2, size).grow(-1)
		draw_rect(target, Color(1, 1, 1, flash))


func _on_step_timer_timeout():
	step()


func _on_hit_stop_timeout():
	Engine.time_scale = 1.0
