extends CanvasLayer

signal time_up

@export var starting_seconds: float = 90.0
@export var tick_interval: float = 0.1   # seconds between label updates

@onready var tick_timer: Timer = $Timer
@onready var timer_label: Label = $TimerLabel

var time_left: float = 0.0
var speed: float = 1.0            # 1 = normal, 2 = twice as fast, 0.5 = slower
var running := false

func _ready() -> void:
	$ColorRect.visible = false
	# let HUD keep working when the tree is paused
	process_mode = Node.PROCESS_MODE_PAUSABLE

	# set up the ticking timer
	tick_timer.wait_time = tick_interval
	tick_timer.one_shot = false
	if not tick_timer.timeout.is_connected(_on_tick):
		tick_timer.timeout.connect(_on_tick)

	# optional: auto-start with exported value
	start_countdown(starting_seconds)

# ---- public API -------------------------------------------------------------

func start_countdown(seconds: float) -> void:
	time_left = max(0.0, seconds)
	speed = 1.0
	running = true
	_update_label()
	tick_timer.start()

func pause_countdown() -> void:
	running = false

func resume_countdown() -> void:
	if time_left > 0.0:
		running = true

func set_speed(scale: float) -> void:
	speed = max(0.0, scale) # 0 pauses the countdown without stopping the timer

func add_time(seconds: float) -> void:
	time_left += seconds
	_update_label()

func subtract_time(seconds: float) -> void:
	time_left = max(0.0, time_left - seconds)
	_update_label()
	if time_left == 0.0:
		_finish()

# ---- internals --------------------------------------------------------------

func _on_tick() -> void:
	if not running:
		return
	time_left -= tick_timer.wait_time * speed
	if time_left <= 0.0:
		_finish()
	else:
		_update_label()

func _finish() -> void:
	running = false
	tick_timer.stop()
	time_left = 0.0
	_update_label()
	emit_signal("time_up")
	print("GAME OVER")
	get_tree().paused = true  # freezes everything; keep HUD on PROCESS pause mode

func _update_label() -> void:
	if timer_label:
		timer_label.text ="TIME : "+ _format_time(time_left)

func _format_time(t: float) -> String:
	var total := int(ceil(max(t, 0.0)))
	return "%02d:%02d" % [total / 60, total % 60]
