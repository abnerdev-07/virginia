extends Node2D

const CELL_SIZE = 64
const COLUMNS = 9
const ROWS = 5

const VAMPIRO_CENA = preload("res://vampiro.tscn")
const CAIXA_TEX = preload("res://assets/suprimentos/caixote.png")
const FUNDO = preload("res://assets/cenario/fundo.png")

# alho pega a fileira toda, cruz deixa lento, estaca bate forte em um, estacas em tres
const DEFESAS = {
	"alho": {"custo": 50, "dano": 12.0, "efeito": "area", "textura": preload("res://assets/defesas/alho.png")},
	"cruz": {"custo": 75, "dano": 8.0, "efeito": "lentidao", "textura": preload("res://assets/defesas/cruz.png")},
	"estaca": {"custo": 75, "dano": 30.0, "efeito": "alvo", "textura": preload("res://assets/defesas/estaca.png")},
	"estacas": {"custo": 150, "dano": 20.0, "efeito": "triplo", "textura": preload("res://assets/defesas/estacas_feixe.png")}
}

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
const QUEDA_CAIXA = 1.5
const ALTURA_QUEDA = 320.0

# cada noite abre mais fileiras e deixa os vampiros mais rapidos
# (continuo = a ultima onda fica repetindo ate amanhecer)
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
const AUMENTO_POR_ONDA = 6.0
# tamanho do vampiro (1 = original)
const ESCALA_VAMPIRO = 2.3

# tutorial so na primeira vez (static pra continuar valendo depois do R)
static var tutorial_visto = false

var origem: Vector2
var hover = Vector2i(-1, -1)

var suprimentos = 150
var selecionada = "alho"
var defesas = {}

var vida_casa = VIDA_CASA_MAX
var tempo_noite = 0.0
var acabou = false
var layout = {}

var caixas = {}
var prox_caixa = 2.0

var noite = 0
var esperando = false
var no_tutorial = false
var texto_noite = ""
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
	iniciar_noite(0)


# limpa tudo, gera o mapa da noite e mostra a abertura
func iniciar_noite(n):
	noite = n
	for v in get_tree().get_nodes_in_group("vampiros"):
		v.queue_free()
	for cel in defesas:
		defesas[cel]["no"].queue_free()
	defesas.clear()
	caixas.clear()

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
	# primeira noite: tutorial antes
	if noite == 0 and not tutorial_visto:
		no_tutorial = true
		msg_fim.text = texto_tutorial()
	tela_fim.visible = true
	queue_redraw()


func texto_tutorial():
	var t = "COMO JOGAR\n\n"
	t += "Os vampiros vem pela rua atras da casa. Nao deixa nenhum chegar.\n"
	t += "Clica numa casa da grade pra colocar a defesa escolhida.\n\n"
	t += "1  Alho (%d): fere todos da fileira\n" % DEFESAS["alho"]["custo"]
	t += "2  Cruz (%d): fere e deixa o vampiro lento\n" % DEFESAS["cruz"]["custo"]
	t += "3  Estaca (%d): dano alto em um vampiro\n" % DEFESAS["estaca"]["custo"]
	t += "4  Estacas (%d): acerta ate 3 vampiros\n\n" % DEFESAS["estacas"]["custo"]
	t += "Caixas caem do ceu, clica nelas pra ganhar %d de suprimentos.\n" % VALOR_CAIXA
	t += "Cada vampiro que entra tira %d de vida da casa.\n" % DANO_CASA
	t += "Aguenta ate amanhecer. R recomeca.\n\n"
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
	atualizar_caixas(delta)
	atualizar_ondas(delta)


func _unhandled_input(event):
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		get_tree().reload_current_scene()
		return

	# tutorial e abertura da noite: espaço, enter ou clique
	if esperando:
		var tecla = event is InputEventKey and event.pressed and event.keycode in [KEY_SPACE, KEY_ENTER]
		var clique = event is InputEventMouseButton and event.pressed
		if not (tecla or clique):
			return
		if no_tutorial:
			# sai do tutorial e mostra a abertura da noite
			no_tutorial = false
			tutorial_visto = true
			msg_fim.text = texto_noite
			return
		esperando = false
		tela_fim.visible = false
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
		elif event.keycode == KEY_V and not acabou:
			criar_vampiro(layout["fileiras"].pick_random())

	if event is InputEventMouseButton and event.pressed and not acabou:
		if event.button_index == MOUSE_BUTTON_LEFT:
			# caixa tem prioridade, mas só depois de pousar
			if caixas.has(hover):
				if caixas[hover]["idade"] >= QUEDA_CAIXA:
					caixas.erase(hover)
					suprimentos += VALOR_CAIXA
			else:
				colocar_defesa(hover)


func colocar_defesa(cel):
	if cel.x == -1 or defesas.has(cel):
		return
	if not layout["fileiras"].has(cel.y) or layout["obstaculos"].has(cel):
		return
	var custo = DEFESAS[selecionada]["custo"]
	if suprimentos < custo:
		return
	suprimentos -= custo

	# sprite de 32x32, dobrado pra caber na casa
	var d = Sprite2D.new()
	d.texture = DEFESAS[selecionada]["textura"]
	d.scale = Vector2(2, 2)
	d.position = origem + Vector2(cel) * CELL_SIZE + Vector2(32, 32)
	add_child(d)
	defesas[cel] = {"no": d, "tipo": selecionada, "vida": VIDA_DEFESA}


func combate(delta):
	var vampiros = get_tree().get_nodes_in_group("vampiros")
	var fim_grade = origem.x + COLUMNS * CELL_SIZE

	# vampiro parado em cima de defesa ataca ela
	for v in vampiros:
		var col = floori((v.position.x - origem.x) / CELL_SIZE)
		var cel = Vector2i(col, v.fileira)
		v.bloqueado = defesas.has(cel)
		if v.bloqueado:
			defesas[cel]["vida"] -= DANO_VAMPIRO * delta

	for cel in defesas:
		var dados = DEFESAS[defesas[cel]["tipo"]]
		var inicio = origem.x + cel.x * CELL_SIZE
		# so pega quem ja entrou na grade (na rua ta longe)
		var na_frente = []
		for v in vampiros:
			if v.fileira == cel.y and v.position.x >= inicio and v.position.x <= fim_grade:
				na_frente.append(v)
		if na_frente.is_empty():
			continue

		# alho pega todos da fileira
		if dados["efeito"] == "area":
			for v in na_frente:
				v.levar_dano(dados["dano"] * delta)
			continue

		# do mais perto pro mais longe, estacas acertam 3
		na_frente.sort_custom(func(a, b): return a.position.x < b.position.x)
		var quantos = 1
		if dados["efeito"] == "triplo":
			quantos = 3
		for i in min(quantos, na_frente.size()):
			na_frente[i].levar_dano(dados["dano"] * delta)
		if dados["efeito"] == "lentidao":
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
		# ultima noite: repete a onda final
		onda = ondas.size() - 1
		restantes = ondas[onda]["qtd"]
		prox_vampiro = 2.0


func atualizar_caixas(delta):
	prox_caixa -= delta
	if prox_caixa <= 0:
		prox_caixa = INTERVALO_CAIXA
		# so onde nao tem caixa nem defesa
		var livres = []
		for s in layout["suprimentos"]:
			if not caixas.has(s) and not defesas.has(s):
				livres.append(s)
		if livres.size() > 0:
			caixas[livres.pick_random()] = {"tempo": DURACAO_CAIXA, "idade": 0.0}

	for cel in caixas.keys():
		caixas[cel]["tempo"] -= delta
		caixas[cel]["idade"] += delta
		if caixas[cel]["tempo"] <= 0:
			caixas.erase(cel)


func criar_vampiro(fileira):
	var v = VAMPIRO_CENA.instantiate()
	# nasce fora da tela, na direita, e vem pela rua
	var x = get_viewport_rect().size.x + CELL_SIZE
	var y = origem.y + fileira * CELL_SIZE + CELL_SIZE / 2.0
	v.position = Vector2(x, y)
	v.fileira = fileira
	v.scale = Vector2(ESCALA_VAMPIRO, ESCALA_VAMPIRO)
	# mais rapido a cada noite e a cada onda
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


# tela que aparece por cima do jogo (tutorial, abertura das noites e fim)
func montar_tela_fim():
	tela_fim = CanvasLayer.new()
	var fundo = ColorRect.new()
	fundo.color = Color(0, 0, 0, 0.7)
	# deixa o clique passar pro jogo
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


# amanheceu: proxima noite ou fim de jogo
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
	var linha = Color(1, 1, 1, 0.08)
	var f = ThemeDB.fallback_font

	# fundo com casa, rua e tabuleiro, esticado pra tela toda
	draw_texture_rect(FUNDO, Rect2(Vector2.ZERO, get_viewport_rect().size), false)
	draw_string(f, Vector2(20, 40), "Vida da casa: %d" % max(vida_casa, 0), 0, -1, 24)

	# o tabuleiro ja ta no fundo, entao so uma linha bem fraca
	for x in COLUMNS + 1:
		var px = origem.x + x * CELL_SIZE
		draw_line(Vector2(px, origem.y), Vector2(px, origem.y + h), linha)
	for y in ROWS + 1:
		var py = origem.y + y * CELL_SIZE
		draw_line(Vector2(origem.x, py), Vector2(origem.x + w, py), linha)

	# fileiras fechadas, obstáculos e pontos de suprimento
	for r in ROWS:
		if not layout["fileiras"].has(r):
			draw_rect(Rect2(origem.x, origem.y + r * CELL_SIZE, w, CELL_SIZE), Color(0, 0, 0, 0.6))
	for o in layout["obstaculos"]:
		var p = origem + Vector2(o) * CELL_SIZE
		draw_rect(Rect2(p + Vector2(8, 8), Vector2(48, 48)), Color(0.38, 0.32, 0.26))
	for s in layout["suprimentos"]:
		var p = origem + Vector2(s) * CELL_SIZE
		draw_circle(p + Vector2(32, 32), 8, Color(1, 0.85, 0.2, 0.7))

	# caixas (piscam quando tao pra sumir)
	for cel in caixas:
		var cx = caixas[cel]
		if cx["tempo"] < 2.0 and int(cx["tempo"] * 6) % 2 == 0:
			continue
		var altura = max(1.0 - cx["idade"] / QUEDA_CAIXA, 0.0) * ALTURA_QUEDA
		var p = origem + Vector2(cel) * CELL_SIZE - Vector2(0, altura)
		draw_texture_rect(CAIXA_TEX, Rect2(p, Vector2(CELL_SIZE, CELL_SIZE)), false)

	var txt = "Suprimentos: %d   Defesa: %s (1 a 4 e V)" % [suprimentos, selecionada]
	draw_string(f, Vector2(origem.x, origem.y - 20), txt, 0, -1, 22)
	var n_ondas = NOITES[noite]["ondas"].size()
	var falta = max(int(NOITES[noite]["duracao"] - tempo_noite), 0)
	var info = "Noite %d/%d   Onda %d/%d   Amanhece em %ds   Semente %d" % [noite + 1, NOITES.size(), min(onda + 1, n_ondas), n_ondas, falta, layout["semente"]]
	draw_string(f, Vector2(origem.x, origem.y + h + 40), info, 0, -1, 22)
