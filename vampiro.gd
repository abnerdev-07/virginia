extends AnimatedSprite2D

@export var speed = 30.0

const LIMITE_X = 288.0

var parado = false


func _ready():
	play("walk")


func _process(delta):
	if parado:
		return

	global_position.x -= speed * delta

	if global_position.x <= LIMITE_X:
		parado = true
		# TODO: tirar vida da casa (issue #17)
