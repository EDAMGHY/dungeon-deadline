extends StaticBody2D


@onready var key_sprite: AnimatedSprite2D = $KeySprite
@onready var proximity: Area2D = $Proximity

func _ready() -> void:
	key_sprite.visible = false
	proximity.body_entered.connect(_on_enter)

func _on_enter(body: Node) -> void:
	print("enter body",body)
	if body is Player:        # type check, no group needed
		key_sprite.visible = true
		%GameManager/ColorRect/WinAudio.play()
		%GameManager/ColorRect.visible = true
		%GameManager.pause_countdown()
		%GameManager/TimerLabel.visible = false
		# WIN AUDIO HERE 
