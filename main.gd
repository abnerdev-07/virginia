extends Node2D

const CELL_SIZE = 64
const COLUMNS = 9
const ROWS = 5

const VAMPIRO_CENA = preload("res://vampiro.tscn")

# cachorro de Neville: gera Suprimentos sozinho (só pode ter 1)
# as imagens têm quadros de 100x100 lado a lado
const CAO_TEX_ANDAR = preload("res://assets/dog/dog_walk.png")         # 8 quadros
const CAO_TEX_SENTADO = preload("res://assets/dog/sentado.png")   # 1 ou mais quadros
const CAO_TEX_LATIR = preload("res://assets/dog/latindo.png")          # 3 quadros
const CAO_QUADRO = 100
const CAO_ESCALA = 1.80
const CAO_VELOCIDADE = 28.0
const CAO_PORTA = Vector2(216, 326)     # porta da casa, de onde ele sai
const CAO_DESTINO = Vector2(255, 368)   # onde senta, ao lado do Neville
const CAO_APARECER = 0.7                # segundos que ele leva para surgir da porta
const CAO_CUSTO = 100
const CAO_VALOR = 25
const CAO_INTERVALO = 8.0
const CAO_TEMPO_LATIDO = 0.9

# Neville: sai da porta no começo do jogo e fica na varanda
# as imagens têm quadros de 64x64 em grade de 4 colunas (parado: 5 quadros, andando: 6)
const NEVILLE_TEX_ANDAR = preload("res://assets/neville/_side walk.png")
const NEVILLE_TEX_PARADO = preload("res://assets/neville/_side idle.png")
const NEVILLE_QUADRO = 64
const NEVILLE_COLUNAS = 4
const NEVILLE_ESCALA = 2.0
const NEVILLE_VELOCIDADE = 22.0
const NEVILLE_APARECER = 0.8
const NEVILLE_PORTA = Vector2(216, 314)     # centro do quadro ao sair da porta
const NEVILLE_DESTINO = Vector2(262, 314)   # onde ele fica parado na varanda

# custo, dano e cor provisórios
# efeito: "area" atinge todos da fileira, "lentidao" atinge o mais perto e o atrasa,
# "alvo" atinge só o mais perto com dano alto
const DEFESAS = {
	"alho": {"custo": 50, "dano": 12.0, "efeito": "area",
		"textura": preload("res://assets/defesas/alho.png")},
	"cruz": {"custo": 75, "dano": 8.0, "efeito": "lentidao",
		"textura": preload("res://assets/defesas/cruz.png")},
	"estaca": {"custo": 75, "dano": 30.0, "efeito": "alvo",
		"textura": preload("res://assets/defesas/estaca.png")},
	"estacas": {"custo": 125, "dano": 40.0, "efeito": "triplo",
		"textura": preload("res://assets/defesas/estacas_feixe.png")},
	# o cachorro não vai para a grade: ele aparece sozinho na varanda
	"cao": {"custo": CAO_CUSTO, "dano": 0.0, "efeito": "gerador", "textura": CAO_TEX_SENTADO}
}

# ordem dos cartões na barra de defesas (as teclas 1 a 4 seguem essa ordem)
const ORDEM = ["alho", "cruz", "estaca", "estacas", "cao"]
const CARTA_LARGURA = 72.0
const CARTA_ALTURA = 80.0
const CARTA_ESPACO = 80.0
const CARTA_Y = 40.0

const CAIXA_TEX = preload("res://assets/suprimentos/caixote.png")
const FUNDO = preload("res://assets/cenario/fundo.png")

const VIDA_DEFESA = 100.0
const DANO_VAMPIRO = 15.0

const VIDA_CASA_MAX = 100
const DANO_CASA = 20

# 0 gera mapa aleatório, outro valor repete o mapa
const SEMENTE_FIXA = 0

# caixas de suprimentos
const INTERVALO_CAIXA = 5.0
const DURACAO_CAIXA = 8.0
const VALOR_CAIXA = 25
const QUEDA_CAIXA = 1.5       # segundos que a caixa leva para cair do céu
const ALTURA_QUEDA = 320.0    # de quantos pixels acima ela começa a cair

# as noites: cada uma abre mais fileiras e traz ondas mais fortes
# fileiras: quantas ficam abertas, duracao: segundos até amanhecer,
# vel: velocidade extra dos vampiros, continuo: a última onda se repete sem parar
const NOITES = [
	{"nome": "NOITE 1: ELES CHEGAM", "fileiras": 3, "duracao": 60.0, "vel": 0.0, "continuo": false,
		"texto": "O sol se pôs e eles voltaram.\nSegure a casa até o amanhecer.",
		"ondas": [{"qtd": 3, "intervalo": 6.0}, {"qtd": 5, "intervalo": 4.5}]},
	{"nome": "NOITE 2: O CHEIRO DE ALHO", "fileiras": 3, "duracao": 70.0, "vel": 4.0, "continuo": false,
		"texto": "Eles aprenderam o caminho da casa.\nMais vampiros, mais rápido.",
		"ondas": [{"qtd": 4, "intervalo": 5.0}, {"qtd": 6, "intervalo": 4.0}]},
	{"nome": "NOITE 3: A VOZ DE VIRGÍNIA", "fileiras": 4, "duracao": 80.0, "vel": 8.0, "continuo": false,
		"texto": "Alguém chama seu nome do lado de fora.\nÉ a voz de Virgínia. Não abra a porta.",
		"ondas": [{"qtd": 5, "intervalo": 4.0}, {"qtd": 7, "intervalo": 3.5}, {"qtd": 9, "intervalo": 3.0}]},
	{"nome": "NOITE 4: O RELÓGIO PAROU", "fileiras": 5, "duracao": 90.0, "vel": 14.0, "continuo": true,
		"texto": "O relógio parou e a noite não acaba.\nTodas as fileiras abertas. A horda não para.",
		"ondas": [{"qtd": 6, "intervalo": 3.0}, {"qtd": 10, "intervalo": 2.2}]}
]
const INICIO_PRIMEIRA_ONDA = 1.0
const PAUSA_ENTRE_ONDAS = 8.0
const VELOCIDADE_BASE = 30.0
const ESCALA_VAMPIRO = 2.3    # 1.0 é o tamanho original, aumente ou diminua a gosto
const AUMENTO_POR_ONDA = 6.0

var origem: Vector2
var hover = Vector2i(-1, -1)

var suprimentos = 150
var selecionada = "alho"
var defesas = {}

var vida_casa = VIDA_CASA_MAX
var tempo_noite = 0.0
var acabou = false
var layout = {}

var caixas = {}   # casa -> {"tempo": segundos até sumir, "idade": segundos desde que apareceu}
var prox_caixa = 2.0

# o tutorial aparece só na primeira vez (continua valendo ao apertar R)
static var tutorial_visto = false
# a cena do Neville saindo da casa acontece só uma vez
static var neville_visto = false

var neville: AnimatedSprite2D = null
var neville_estado = ""    # "saindo" ou "parado"

var texto_noite = ""
var mostrando_tutorial = false
# textos "+25" que sobem quando o jogador coleta uma caixa
const DURACAO_TEXTO = 1.0
var textos = []   # cada item: {"pos": Vector2, "valor": int, "tempo": float}

var cao: AnimatedSprite2D = null
var cao_estado = ""        # "andando", "sentado" ou "latindo"
var cao_tempo = 0.0

var noite = 0
var esperando = false
var semente_base = 0
var onda = 0
var restantes = 0
var prox_vampiro = INICIO_PRIMEIRA_ONDA

var tela_fim: CanvasLayer
var msg_fim: Label


func _ready():
	var tela = get_viewport_rect().size
	origem = (tela - Vector2(COLUMNS, ROWS) * CELL_SIZE) / 2
	montar_tela_fim()

	semente_base = SEMENTE_FIXA
	if semente_base == 0:
		semente_base = randi() % 100000
	criar_neville()
	iniciar_noite(0)


# prepara a noite n: mapa novo, tudo zerado, e mostra a tela de abertura
func iniciar_noite(n):
	noite = n
	for v in get_tree().get_nodes_in_group("vampiros"):
		v.queue_free()
	for cel in defesas:
		defesas[cel]["no"].queue_free()
	defesas.clear()
	caixas.clear()
	textos.clear()

	var cfg = NOITES[noite]
	layout = Gerador.gerar(semente_base + noite, COLUMNS, ROWS, cfg["fileiras"])
	vida_casa = VIDA_CASA_MAX
	suprimentos = 150 + noite * 25
	tempo_noite = 0.0
	prox_caixa = 2.0
	onda = 0
	restantes = cfg["ondas"][0]["qtd"]
	prox_vampiro = INICIO_PRIMEIRA_ONDA

	esperando = true
	texto_noite = cfg["nome"] + "\n\n" + cfg["texto"] + "\n\nAperte ESPAÇO para começar"
	msg_fim.text = texto_noite
	# na primeira noite do jogo, o tutorial vem antes
	if noite == 0 and not tutorial_visto:
		mostrando_tutorial = true
		msg_fim.text = texto_tutorial()
	tela_fim.visible = true
	queue_redraw()


func texto_tutorial():
	var t = "COMO JOGAR\n\n"
	t += "Vampiros atravessam a rua e atacam a casa. Não deixe nenhum chegar.\n"
	t += "Clique em uma casa da grade para colocar a defesa escolhida.\n\n"
	t += "1  Alho (%d): fere todos os vampiros da fileira\n" % DEFESAS["alho"]["custo"]
	t += "2  Cruz (%d): fere e deixa o vampiro mais lento\n" % DEFESAS["cruz"]["custo"]
	t += "3  Estaca (%d): dano alto em um vampiro\n" % DEFESAS["estaca"]["custo"]
	t += "4  Estacas (%d): dano alto em até 3 vampiros\n" % DEFESAS["estacas"]["custo"]
	t += "5  Cachorro (%d): gera %d Suprimentos a cada %d s (só 1)\n\n" % [CAO_CUSTO, CAO_VALOR, int(CAO_INTERVALO)]
	t += "Caixas caem do céu. Clique nelas para ganhar %d Suprimentos.\n" % VALOR_CAIXA
	t += "Cada vampiro que chega tira %d de vida da casa.\n" % DANO_CASA
	t += "Sobreviva até o amanhecer. R recomeça.\n\n"
	t += "Aperte ESPAÇO para continuar"
	return t


func _process(delta):
	var m = get_local_mouse_position() - origem
	var c = Vector2i(floori(m.x / CELL_SIZE), floori(m.y / CELL_SIZE))
	if c.x < 0 or c.x >= COLUMNS or c.y < 0 or c.y >= ROWS:
		c = Vector2i(-1, -1)
	hover = c

	if acabou or esperando:
		return

	tempo_noite += delta
	queue_redraw()
	if tempo_noite >= NOITES[noite]["duracao"]:
		fim_da_noite()
		return

	combate(delta)
	atualizar_textos(delta)
	atualizar_neville(delta)
	atualizar_cao(delta)
	atualizar_caixas(delta)
	atualizar_ondas(delta)


func _unhandled_input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()
		return

	# tela de abertura da noite: espaço, enter ou clique começam
	if esperando:
		var comecar = (event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE, KEY_ENTER]) \
			or (event is InputEventMouseButton and event.pressed)
		if comecar:
			if mostrando_tutorial:
				# primeiro o tutorial, depois a abertura da noite
				mostrando_tutorial = false
				tutorial_visto = true
				msg_fim.text = texto_noite
				return
			esperando = false
			tela_fim.visible = false
			# a primeira vez que o jogo começa, o Neville sai de casa
			if neville != null and neville_estado == "oculto":
				neville_estado = "saindo"
				neville.play("andar")
		return

	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			selecionada = "alho"
		elif event.keycode == KEY_2:
			selecionada = "cruz"
		elif event.keycode == KEY_3:
			selecionada = "estaca"
		elif event.keycode == KEY_4:
			selecionada = "estacas"
		elif event.keycode == KEY_5 and not acabou:
			comprar_cao()
		elif event.keycode == KEY_V and not acabou and not layout["fileiras"].is_empty():
			criar_vampiro(layout["fileiras"].pick_random())

	if event is InputEventMouseButton and event.pressed and not acabou:
		if event.button_index == MOUSE_BUTTON_LEFT:
			# clique em um cartão da barra de cima escolhe a defesa
			var i = carta_sob_mouse(get_local_mouse_position())
			if i != -1:
				if ORDEM[i] == "cao":
					comprar_cao()
				else:
					selecionada = ORDEM[i]
				return
			# caixa tem prioridade sobre colocar defesa
			if caixas.has(hover):
				# só coleta depois que a caixa terminou de cair
				if caixas[hover]["idade"] >= QUEDA_CAIXA:
					var base = origem + Vector2(hover) * CELL_SIZE
					textos.append({"pos": base + Vector2(CELL_SIZE / 2.0, 10), "valor": VALOR_CAIXA, "tempo": 0.0})
					caixas.erase(hover)
					suprimentos += VALOR_CAIXA
			else:
				colocar_defesa(hover)


func rect_carta(i):
	return Rect2(origem.x + i * CARTA_ESPACO, CARTA_Y, CARTA_LARGURA, CARTA_ALTURA)


# devolve o índice do cartão que está debaixo do mouse, ou -1
func carta_sob_mouse(pos):
	for i in ORDEM.size():
		if rect_carta(i).has_point(pos):
			return i
	return -1


func colocar_defesa(cel):
	if cel.x == -1 or defesas.has(cel):
		return
	if layout["obstaculos"].has(cel):
		return
	var custo = DEFESAS[selecionada]["custo"]
	if suprimentos < custo:
		return
	suprimentos -= custo

	# a defesa é uma imagem de 32x32 ampliada 2x para ocupar a casa de 64x64
	var d = Sprite2D.new()
	d.texture = DEFESAS[selecionada]["textura"]
	d.scale = Vector2(2, 2)
	d.position = origem + Vector2(cel) * CELL_SIZE + Vector2(CELL_SIZE, CELL_SIZE) / 2.0
	add_child(d)
	defesas[cel] = {"no": d, "tipo": selecionada, "vida": VIDA_DEFESA}


func combate(delta):
	var vampiros = get_tree().get_nodes_in_group("vampiros")

	# vampiro parado em cima de defesa ataca ela
	for v in vampiros:
		var col = floori((v.position.x - origem.x) / CELL_SIZE)
		var cel = Vector2i(col, v.fileira)
		v.bloqueado = defesas.has(cel)
		if v.bloqueado:
			defesas[cel]["vida"] -= DANO_VAMPIRO * delta

	# cada defesa ataca os vampiros da sua fileira que estão na frente dela
	# (pula os que já morreram nesse frame)
	for cel in defesas:
		var tipo = defesas[cel]["tipo"]
		var dano = DEFESAS[tipo]["dano"] * delta
		var efeito = DEFESAS[tipo]["efeito"]
		var inicio = origem.x + cel.x * CELL_SIZE
		var fim_grade = origem.x + COLUMNS * CELL_SIZE

		var na_frente = []
		for v in vampiros:
			# só atinge vampiros que já entraram na grade (na rua ainda estão longe)
			if v.is_queued_for_deletion() or v.fileira != cel.y \
					or v.position.x < inicio or v.position.x > fim_grade:
				continue
			na_frente.append(v)
		if na_frente.is_empty():
			continue

		if efeito == "area":
			# alho: atinge todos os vampiros da fileira
			for v in na_frente:
				v.levar_dano(dano)
		else:
			# ordena do vampiro mais perto para o mais longe
			na_frente.sort_custom(func(a, b): return a.position.x < b.position.x)
			# estacas (conjunto de 3) atingem os 3 mais perto, as outras só o mais perto
			var quantos = 3 if efeito == "triplo" else 1
			for i in min(quantos, na_frente.size()):
				na_frente[i].levar_dano(dano)
			if efeito == "lentidao":
				na_frente[0].aplicar_lentidao(0.4)

	for cel in defesas.keys():
		if defesas[cel]["vida"] <= 0:
			defesas[cel]["no"].queue_free()
			defesas.erase(cel)


func atualizar_ondas(delta):
	var ondas = NOITES[noite]["ondas"]
	if onda >= ondas.size():
		return
	prox_vampiro -= delta
	if prox_vampiro > 0:
		return

	criar_vampiro(layout["fileiras"].pick_random())
	restantes -= 1
	if restantes > 0:
		prox_vampiro = ondas[onda]["intervalo"]
		return

	# acabou a onda, pausa antes da proxima
	onda += 1
	if onda < ondas.size():
		restantes = ondas[onda]["qtd"]
		prox_vampiro = PAUSA_ENTRE_ONDAS
	elif NOITES[noite]["continuo"]:
		# a horda da última noite repete a onda final sem parar
		onda = ondas.size() - 1
		restantes = ondas[onda]["qtd"]
		prox_vampiro = 2.0


# corta uma imagem em grade (colunas) em quadros de tamanho fixo
func _animacao_grade(frames, nome, tex, qtd, fps, quadro, colunas):
	frames.add_animation(nome)
	frames.set_animation_speed(nome, fps)
	frames.set_animation_loop(nome, true)
	for i in qtd:
		var a = AtlasTexture.new()
		a.atlas = tex
		a.region = Rect2((i % colunas) * quadro, (i / colunas) * quadro, quadro, quadro)
		frames.add_frame(nome, a)


func criar_neville():
	var frames = SpriteFrames.new()
	frames.remove_animation("default")
	_animacao_grade(frames, "andar", NEVILLE_TEX_ANDAR, 6, 8.0, NEVILLE_QUADRO, NEVILLE_COLUNAS)
	_animacao_grade(frames, "parado", NEVILLE_TEX_PARADO, 5, 5.0, NEVILLE_QUADRO, NEVILLE_COLUNAS)

	neville = AnimatedSprite2D.new()
	neville.sprite_frames = frames
	neville.scale = Vector2(NEVILLE_ESCALA, NEVILLE_ESCALA)
	neville.flip_h = true     # a imagem olha para a esquerda, ele anda e fica olhando para a rua
	add_child(neville)

	if neville_visto:
		# recomeço (R): ele já está na varanda
		neville.position = NEVILLE_DESTINO
		neville.play("parado")
		neville_estado = "parado"
	else:
		neville.position = NEVILLE_PORTA
		neville.modulate.a = 0.0
		neville.play("parado")
		neville.pause()
		neville_estado = "oculto"


func atualizar_neville(delta):
	if neville == null or neville_estado != "saindo":
		return
	neville.modulate.a = minf(neville.modulate.a + delta / NEVILLE_APARECER, 1.0)
	neville.position = neville.position.move_toward(NEVILLE_DESTINO, NEVILLE_VELOCIDADE * delta)
	if neville.position.is_equal_approx(NEVILLE_DESTINO):
		neville.modulate.a = 1.0
		neville_estado = "parado"
		neville_visto = true
		neville.play("parado")


func _animacao(frames, nome, tex, qtd, fps, repetir):
	frames.add_animation(nome)
	frames.set_animation_speed(nome, fps)
	frames.set_animation_loop(nome, repetir)
	for i in qtd:
		var a = AtlasTexture.new()
		a.atlas = tex
		a.region = Rect2(i * CAO_QUADRO, 0, CAO_QUADRO, CAO_QUADRO)
		frames.add_frame(nome, a)


func comprar_cao():
	if cao != null or suprimentos < CAO_CUSTO:
		return
	suprimentos -= CAO_CUSTO

	var frames = SpriteFrames.new()
	frames.remove_animation("default")
	_animacao(frames, "andar", CAO_TEX_ANDAR, CAO_TEX_ANDAR.get_width() / CAO_QUADRO, 10.0, true)
	_animacao(frames, "sentado", CAO_TEX_SENTADO, CAO_TEX_SENTADO.get_width() / CAO_QUADRO, 5.0, true)
	_animacao(frames, "latir", CAO_TEX_LATIR, CAO_TEX_LATIR.get_width() / CAO_QUADRO, 6.0, true)

	cao = AnimatedSprite2D.new()
	cao.sprite_frames = frames
	cao.scale = Vector2(CAO_ESCALA, CAO_ESCALA)
	cao.position = CAO_PORTA
	cao.modulate.a = 0.0     # começa invisível e vai surgindo da porta
	cao.play("andar")
	add_child(cao)
	cao_estado = "andando"


func atualizar_cao(delta):
	if cao == null:
		return

	if cao_estado == "andando":
		cao.modulate.a = minf(cao.modulate.a + delta / CAO_APARECER, 1.0)
		cao.position = cao.position.move_toward(CAO_DESTINO, CAO_VELOCIDADE * delta)
		if cao.position.is_equal_approx(CAO_DESTINO):
			cao_estado = "sentado"
			cao.play("sentado")
			cao_tempo = CAO_INTERVALO

	elif cao_estado == "sentado":
		cao_tempo -= delta
		if cao_tempo <= 0:
			# levanta e late: é aqui que ele gera os Suprimentos
			cao_estado = "latindo"
			cao.play("latir")
			cao_tempo = CAO_TEMPO_LATIDO
			suprimentos += CAO_VALOR
			textos.append({"pos": cao.position + Vector2(-32, -48), "valor": CAO_VALOR, "tempo": 0.0})

	elif cao_estado == "latindo":
		cao_tempo -= delta
		if cao_tempo <= 0:
			cao_estado = "sentado"
			cao.play("sentado")
			cao_tempo = CAO_INTERVALO


func atualizar_textos(delta):
	for t in textos:
		t["tempo"] += delta
	textos = textos.filter(func(t): return t["tempo"] < DURACAO_TEXTO)


func atualizar_caixas(delta):
	# nova caixa num ponto livre (sem caixa e sem defesa)
	prox_caixa -= delta
	if prox_caixa <= 0:
		prox_caixa = INTERVALO_CAIXA
		var livres = layout["suprimentos"].filter(func(s): return not caixas.has(s) and not defesas.has(s))
		if not livres.is_empty():
			caixas[livres.pick_random()] = {"tempo": DURACAO_CAIXA, "idade": 0.0}

	for cel in caixas.keys():
		caixas[cel]["tempo"] -= delta
		caixas[cel]["idade"] += delta
		if caixas[cel]["tempo"] <= 0:
			caixas.erase(cel)


func criar_vampiro(fileira):
	var v = VAMPIRO_CENA.instantiate()
	var meio = CELL_SIZE / 2.0
	# nasce fora da tela, à direita, e atravessa a rua até chegar na grade
	var x = get_viewport_rect().size.x + CELL_SIZE
	var y = origem.y + fileira * CELL_SIZE + meio
	v.position = Vector2(x, y)
	v.fileira = fileira
	v.scale = Vector2(ESCALA_VAMPIRO, ESCALA_VAMPIRO)
	# fica mais rapido a cada onda
	var n_ondas = NOITES[noite]["ondas"].size()
	v.speed = VELOCIDADE_BASE + NOITES[noite]["vel"] + min(onda, n_ondas - 1) * AUMENTO_POR_ONDA
	v.chegou_na_casa.connect(_on_vampiro_chegou)
	add_child(v)


func _on_vampiro_chegou():
	if acabou:
		return
	vida_casa -= DANO_CASA
	if vida_casa <= 0:
		terminar(false)


# tela que aparece por cima do jogo
func montar_tela_fim():
	tela_fim = CanvasLayer.new()
	var fundo = ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.7)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	tela_fim.add_child(fundo)

	msg_fim = Label.new()
	msg_fim.set_anchors_preset(Control.PRESET_FULL_RECT)
	msg_fim.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_fim.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	msg_fim.add_theme_font_size_override("font_size", 28)
	tela_fim.add_child(msg_fim)

	tela_fim.visible = false
	add_child(tela_fim)


# amanheceu: passa para a próxima noite ou termina o jogo
func fim_da_noite():
	if noite < NOITES.size() - 1:
		iniciar_noite(noite + 1)
	else:
		terminar(true)


func terminar(venceu):
	acabou = true
	for v in get_tree().get_nodes_in_group("vampiros"):
		v.set_process(false)

	if venceu:
		msg_fim.text = "VOCÊ SOBREVIVEU AO AMANHECER"
	else:
		msg_fim.text = "A CASA CAIU"
	msg_fim.text += "\n\nAperte R para recomeçar"
	tela_fim.visible = true
	queue_redraw()


func _draw():
	var w = COLUMNS * CELL_SIZE
	var h = ROWS * CELL_SIZE
	var cinza = Color(1, 1, 1, 0.08)

	# fundo da tela inteira: casa, rua e chão (a imagem é esticada para a janela)
	draw_texture_rect(FUNDO, Rect2(Vector2.ZERO, get_viewport_rect().size), false)

	var f = ThemeDB.fallback_font
	draw_string(f, Vector2(20, 40), "Vida da casa: %d" % max(vida_casa, 0), 0, -1, 24)

	# o tabuleiro já vem desenhado no fundo, então só uma linha bem fraca por cima
	for x in COLUMNS + 1:
		var px = origem.x + x * CELL_SIZE
		draw_line(Vector2(px, origem.y), Vector2(px, origem.y + h), cinza)
	for y in ROWS + 1:
		var py = origem.y + y * CELL_SIZE
		draw_line(Vector2(origem.x, py), Vector2(origem.x + w, py), cinza)

	# obstáculos (fileiras fechadas e pontos de suprimento ficam invisíveis)
	for o in layout["obstaculos"]:
		var p = origem + Vector2(o) * CELL_SIZE
		draw_rect(Rect2(p + Vector2(8, 8), Vector2(48, 48)), Color(0.38, 0.32, 0.26))

	# caixas caindo do céu e prontas pra coletar
	for cel in caixas:
		var info = caixas[cel]
		var base = origem + Vector2(cel) * CELL_SIZE

		# progresso da queda: 0 = acabou de aparecer no céu, 1 = pousou
		var t = clampf(info["idade"] / QUEDA_CAIXA, 0.0, 1.0)
		# cai acelerando: devagar no começo, rápido no fim
		var altura = (1.0 - t) * (1.0 - t) * ALTURA_QUEDA

		# sombra no chão que cresce conforme a caixa chega
		draw_circle(base + Vector2(32, 46), 6.0 + 16.0 * t, Color(0, 0, 0, 0.2 + 0.3 * t))

		# nos últimos 2 segundos a caixa pisca avisando que vai sumir
		var piscando = info["tempo"] < 2.0 and int(info["tempo"] * 6.0) % 2 == 0
		if not piscando:
			var r = Rect2(base - Vector2(0, altura), Vector2(CELL_SIZE, CELL_SIZE))
			draw_texture_rect(CAIXA_TEX, r, false)

	# barra de defesas: clique no cartão ou use as teclas 1 a 4
	for i in ORDEM.size():
		var tipo = ORDEM[i]
		var r = rect_carta(i)
		var custo = DEFESAS[tipo]["custo"]
		var pode = suprimentos >= custo
		if tipo == "cao" and cao != null:
			pode = false
		draw_rect(r, Color(0, 0, 0, 0.6))
		if tipo == selecionada:
			draw_rect(r, Color(1, 0.9, 0.2, 0.25))
		var cor_icone = Color(1, 1, 1, 1) if pode else Color(1, 1, 1, 0.35)
		if tipo == "cao":
			# recorte do cachorro sentado dentro do quadro de 100x100
			draw_texture_rect_region(CAO_TEX_SENTADO, Rect2(r.position + Vector2(12, 10), Vector2(48, 43)), Rect2(30, 34, 36, 32), cor_icone)
		else:
			draw_texture_rect(DEFESAS[tipo]["textura"], Rect2(r.position + Vector2(12, 6), Vector2(48, 48)), false, cor_icone)
		draw_string(f, r.position + Vector2(6, 16), str(i + 1), 0, -1, 14)
		var cor_custo = Color(1, 1, 1) if pode else Color(1, 0.5, 0.5)
		var rotulo = "Em casa" if (tipo == "cao" and cao != null) else str(custo)
		draw_string(f, r.position + Vector2(0, 74), rotulo, HORIZONTAL_ALIGNMENT_CENTER, CARTA_LARGURA, 16, cor_custo)
		if tipo == selecionada:
			draw_rect(r, Color(1, 0.9, 0.2), false, 3.0)
		else:
			draw_rect(r, Color(0.6, 0.6, 0.6, 0.8), false, 1.0)

	# "+25" subindo e sumindo
	for t in textos:
		var p = t["tempo"] / DURACAO_TEXTO
		var pos = t["pos"] - Vector2(0, 40.0 * p)
		draw_string(f, pos + Vector2(1, 1), "+%d" % t["valor"], HORIZONTAL_ALIGNMENT_CENTER, 64, 26, Color(0, 0, 0, 1.0 - p))
		draw_string(f, pos, "+%d" % t["valor"], HORIZONTAL_ALIGNMENT_CENTER, 64, 26, Color(1, 0.9, 0.2, 1.0 - p))

	# contador de Suprimentos: ícone da caixa e o número, ao lado dos cartões
	var rs = Rect2(origem.x + ORDEM.size() * CARTA_ESPACO + 16, CARTA_Y, 130, CARTA_ALTURA)
	draw_rect(rs, Color(0, 0, 0, 0.6))
	draw_rect(rs, Color(0.6, 0.6, 0.6, 0.8), false, 1.0)
	draw_texture_rect(CAIXA_TEX, Rect2(rs.position + Vector2(8, 16), Vector2(48, 48)), false)
	draw_string(f, rs.position + Vector2(60, 50), str(suprimentos), HORIZONTAL_ALIGNMENT_LEFT, -1, 30)
	var n_ondas = NOITES[noite]["ondas"].size()
	var info = "Noite %d / %d   Onda %d / %d   Amanhece em %d s   Semente: %d" % [noite + 1, NOITES.size(), min(onda + 1, n_ondas), n_ondas, max(int(NOITES[noite]["duracao"] - tempo_noite), 0), layout["semente"]]
	draw_string(f, Vector2(origem.x, origem.y + h + 40), info, 0, -1, 22)

#coment
