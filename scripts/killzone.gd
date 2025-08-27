extends Area2D

@onready var timer: Timer = $Timer
@onready var hurt_audio: AudioStreamPlayer2D = $HurtAudio


func _on_timer_timeout() -> void:
	Engine.time_scale = 1.0
	get_tree().reload_current_scene();


func _on_body_entered(body: Node2D) -> void:
	print("You died!")
	hurt_audio.play()
	Global.lost.emit()
	get_tree().call_group("cutscene", "abort_cutscene")  # hard stop fallback
	Engine.time_scale = 0.5
	body.get_node("CollisionShape2D").queue_free();
	timer.start()
