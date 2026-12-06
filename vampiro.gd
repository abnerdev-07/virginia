extends AnimatedSprite2D

@export var speed = 30.0

const LIMITE_X = 288.0

var fileira = 0
var vida = 100.0
var parado = false
var bloqueado = false


func _ready():
	add_to_group("vampiros")
	play("walk")


func _process(delta):
	if parado or bloqueado:
		return

	global_position.x -= speed * delta

	if global_position.x <= LIMITE_X:
		parado = true
		# TODO: tirar vida da casa (issue #17)


func levar_dano(dano):
	vida -= dano
	if vida <= 0:
		queue_free()
