extends Node2D

@export var SPEED = 60
@export var direction = 1
var speed_mult: float = 1.0


@onready var castRight: RayCast2D = $rightCast
@onready var castLeft: RayCast2D = $leftCast
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var castRightDown: RayCast2D = $rightBottomCast
@onready var castLeftDown: RayCast2D = $leftBottomCast



func set_speed_multiplier(multiplier: float) -> void:
	speed_mult = multiplier	
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !castRight.is_colliding():
		if !castRightDown.is_colliding():
			direction = -1
			sprite.flip_h=true		
	else:
		direction = -1
		sprite.flip_h=true
		
	if !castLeft.is_colliding():
		if !castLeftDown.is_colliding():
			direction = 1
			sprite.flip_h=false		
	else:
		direction = 1
		sprite.flip_h=false
	
	position.x += direction * SPEED * speed_mult * delta
