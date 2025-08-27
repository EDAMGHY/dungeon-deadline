extends Node2D

@onready var anim: AnimationPlayer = $Player/Camera2D/CutsceneAnimation
@onready var t: Timer = $Player/Camera2D/CutsceneTimer
@onready var gm := %GameManager

const COUNTDOWN_SECONDS := 90
const SEGMENT := 7.0  # 6s out, 6s back
const CUTSCENE = "cutscene"

var is_playing := true  # 0 = going out, 1 = coming back
var is_backwards := false  # 0 = going out, 1 = coming back

func _ready() -> void:
	add_to_group("cutscene")

	Global.start_cutscene()
	gm.pause_countdown()

	# Connect the Timer with a Callable (Godot 4)
	if not t.timeout.is_connected(Callable(self, "_on_timeout")):
		t.timeout.connect(Callable(self, "_on_timeout"))

	# Listen for global "lost" once
	if not Global.lost.is_connected(Callable(self, "_on_lost")):
		Global.lost.connect(Callable(self, "_on_lost"))

	# Start the cutscene
	anim.play(CUTSCENE)
	t.start(SEGMENT)

func _on_lost() -> void:
	_abort_cutscene()

func _on_timeout() -> void:
	if not is_playing:
		return
	if !is_backwards:
		is_backwards = true
		anim.play_backwards(CUTSCENE)
		t.start(SEGMENT)
	else:
		_finish_cutscene()

func _finish_cutscene() -> void:
	is_playing = false
	# stop & reset; prevents resuming via play_backwards/queue
	anim.stop(true)
	Global.finish_cutscene()
	gm.start_countdown(COUNTDOWN_SECONDS)

func _abort_cutscene() -> void:
	if not is_playing:
		return
	is_playing = false
	# disconnect to avoid late timeouts after abort
	if t.timeout.is_connected(Callable(self, "_on_timeout")):
		t.timeout.disconnect(Callable(self, "_on_timeout"))
	t.stop()
	anim.stop(true) # reset to t=0 and speed=1
	Global.finish_cutscene()
