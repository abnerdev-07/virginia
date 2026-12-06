extends AnimatedSprite2D

signal chegou_na_casa

@export var speed = 30.0

const LIMITE_X = 288.0

var fileira = 0
var vida = 100.0
var bloqueado = false


func _ready():
	add_to_group("vampiros")
	play("walk")


func _process(delta):
	if bloqueado:
		return
	global_position.x -= speed * delta

	# entrou na casa: avisa o jogo e some
	if global_position.x <= LIMITE_X:
		chegou_na_casa.emit()
		queue_free()


func levar_dano(dano):
	vida -= dano
	if vida <= 0:
		queue_free()
