extends StaticBody2D

@onready var ray: RayCast2D         = $RayCast       # or $RayCast if that's your node name
@onready var shape: CollisionShape2D = $CollisionShape2D
@onready var anim: AnimatedSprite2D  = $AnimatedSprite2D
@onready var open_door_audio: AudioStreamPlayer2D = $OpenDoorAudio

@onready var timer: Timer = $OpenDoorAudio/Timer

var is_open = false
const TIMER = 1.0
	# Called when the node enters the scene tree for the first time.
func _ready() -> void:          # wait 5s (length of the forward segment)
	anim.play("idle") # or stop() on the last closed frame if you prefer


func _physics_process(_delta: float) -> void:
	# Only react once
	if not is_open and $RayCast.is_colliding():
		_open_door()

func _open():
	is_open = true
	ray.enabled = false               # stop retriggering
	shape.disabled = true             # make the doorway passable
	anim.play("open")
	

func _open_door() -> void:
	open_door_audio.play()
	if not timer.timeout.is_connected(_open):
		timer.timeout.connect(_open)
		timer.start(TIMER)  
	
	



func _on_open_finished() -> void:
	anim.play("open")
	
