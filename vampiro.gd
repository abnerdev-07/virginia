extends AnimatedSprite2D

signal chegou_na_casa

@export var speed = 30.0

const LIMITE_X = 288.0

var fileira = 0
var vida = 100.0
var bloqueado = false
var fator_vel = 1.0
var tempo_lento = 0.0


func _ready():
	add_to_group("vampiros")
	play("walk")


func _process(delta):
	# lentidao da cruz (fica azul enquanto dura)
	tempo_lento -= delta
	if tempo_lento <= 0:
		fator_vel = 1.0
		modulate = Color(1, 1, 1)
	else:
		modulate = Color(0.6, 0.75, 1.0)

	if bloqueado:
		return
	position.x -= speed * fator_vel * delta

	# entrou na casa: avisa o jogo e some
	if position.x <= LIMITE_X:
		chegou_na_casa.emit()
		queue_free()


func aplicar_lentidao(fator):
	fator_vel = fator
	tempo_lento = 0.3


func levar_dano(dano):
	vida -= dano
	if vida <= 0:
		queue_free()
