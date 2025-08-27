extends CharacterBody2D
class_name Player  # <-- add this


const SPEED = 200.0
@export var SPEED_BUMP : float = 2.0
@export var JUMP_VELOCITY : float = -390.0
const MOVE_LADDER = -200.0
const TIMER = 90.0
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var camera_2d: Camera2D = $Camera2D
@onready var anim: AnimationPlayer = $Camera2D/AnimationPlayer
@onready var jump_audio: AudioStreamPlayer2D = $JumpAudio
@onready var sprint_audio: AudioStreamPlayer2D = $SprintAudio

var was_sprinting := false
const SPRINTING_CAMERA_ZOOM = Vector2(2.4,2.4)
const NORMAL_CAMERA_ZOOM = Vector2(2.275,2.275)

func _ready() -> void:
	%GameManager.start_countdown(TIMER)
	#$GameManager.time_up.connect(_on_time_up)


func _on_time_up():
	print("THIS IS OVER")
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		jump_audio.play()
		velocity.y = JUMP_VELOCITY


	var direction := Input.get_axis("move_left", "move_right")
	# sprint only when moving (and on floor, if you want that rule)
	var sprinting := Input.is_action_pressed("speed_up") and direction != 0 and is_on_floor()
	var final_speed := (SPEED * SPEED_BUMP) if sprinting else SPEED

	# animations
	if direction == 0:
		sprite.play("idle")
	elif direction < 0:
		sprite.play("move_left")
	else:
		sprite.play("move_right")

	# movement
	if direction != 0:
		velocity.x = direction * final_speed
	else:
		# decelerate to 0 when no input (use base SPEED so sprint key doesn't affect braking)
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	move_and_slide()

	 #OPTIONAL: make your countdown drain faster while sprinting
	if %GameManager.has_method("set_speed"):
		%GameManager.set_speed(SPEED_BUMP if sprinting else 1.0)
		
	if sprinting:
		anim.play("zoom")
		sprint_audio.play()
	else:
		anim.stop()
# Broadcast sprint multiplier to all enemies when state changes
	if sprinting != was_sprinting:
		was_sprinting = sprinting
		var mult := SPEED_BUMP if sprinting else 1.0
		get_tree().call_group("enemies", "set_speed_multiplier", mult)		
	
