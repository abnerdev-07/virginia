extends Node2D

const CELL_SIZE = 64
const COLUMNS = 9
const ROWS = 5

const VAMPIRO_CENA = preload("res://vampiro.tscn")

# alho pega a fileira toda, cruz deixa lento, estaca bate forte em um
const DEFESAS = {
	"alho": {"custo": 50, "dano": 12.0, "efeito": "area", "cor": Color(0, 0.6, 0.2)},
	"cruz": {"custo": 75, "dano": 8.0, "efeito": "lentidao", "cor": Color(0.9, 0.9, 0.9)},
	"estaca": {"custo": 100, "dano": 45.0, "efeito": "alvo", "cor": Color(0.55, 0.35, 0.15)}
}

const VIDA_DEFESA = 100.0
const DANO_VAMPIRO = 15.0

const VIDA_CASA_MAX = 100
const DANO_CASA = 20
const DURACAO_NOITE = 90.0

# 0 gera mapa aleatório, outro valor repete o mapa
const SEMENTE_FIXA = 0

# caixas de suprimentos
const INTERVALO_CAIXA = 5.0
const DURACAO_CAIXA = 8.0
const VALOR_CAIXA = 25
const QUEDA_CAIXA = 1.5
const ALTURA_QUEDA = 320.0

# ondas: quantos vampiros e o intervalo entre eles
const ONDAS = [
	{"qtd": 3, "intervalo": 6.0},
	{"qtd": 5, "intervalo": 4.5},
	{"qtd": 8, "intervalo": 3.0}
]
const INICIO_PRIMEIRA_ONDA = 5.0
const PAUSA_ENTRE_ONDAS = 8.0
const VELOCIDADE_BASE = 30.0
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

var caixas = {}
var prox_caixa = 2.0

var onda = 0
var restantes = 0
var prox_vampiro = INICIO_PRIMEIRA_ONDA

var tela_fim: CanvasLayer
var msg_fim: Label


func _ready():
	var tela = get_viewport_rect().size
	origem = (tela - Vector2(COLUMNS, ROWS) * CELL_SIZE) / 2
	montar_tela_fim()

	var semente = SEMENTE_FIXA
	if semente == 0:
		semente = randi()
	layout = Gerador.gerar(semente, COLUMNS, ROWS)
	restantes = ONDAS[0]["qtd"]


func _process(delta):
	var m = get_local_mouse_position() - origem
	var c = Vector2i(floori(m.x / CELL_SIZE), floori(m.y / CELL_SIZE))
	if c.x < 0 or c.x >= COLUMNS or c.y < 0 or c.y >= ROWS:
		c = Vector2i(-1, -1)
	hover = c

	if acabou:
		return

	tempo_noite += delta
	queue_redraw()
	if tempo_noite >= DURACAO_NOITE:
		terminar(true)
		return

	combate(delta)
	atualizar_caixas(delta)
	atualizar_ondas(delta)


func _unhandled_input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_R:
			get_tree().reload_current_scene()
		elif event.keycode == KEY_1:
			selecionada = "alho"
		elif event.keycode == KEY_2:
			selecionada = "cruz"
		elif event.keycode == KEY_3:
			selecionada = "estaca"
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

	# por enquanto a defesa é só um quadrado
	var d = ColorRect.new()
	d.size = Vector2(CELL_SIZE - 8, CELL_SIZE - 8)
	d.color = DEFESAS[selecionada]["cor"]
	d.position = origem + Vector2(cel) * CELL_SIZE + Vector2(4, 4)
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

	for cel in defesas:
		var dados = DEFESAS[defesas[cel]["tipo"]]
		var inicio = origem.x + cel.x * CELL_SIZE
		var na_frente = []
		for v in vampiros:
			if v.fileira == cel.y and v.position.x >= inicio:
				na_frente.append(v)
		if na_frente.is_empty():
			continue

		# alho pega todos da fileira
		if dados["efeito"] == "area":
			for v in na_frente:
				v.levar_dano(dados["dano"] * delta)
			continue

		# cruz e estaca so no mais perto
		var alvo = na_frente[0]
		for v in na_frente:
			if v.position.x < alvo.position.x:
				alvo = v
		alvo.levar_dano(dados["dano"] * delta)
		if dados["efeito"] == "lentidao":
			alvo.aplicar_lentidao(0.4)

	for cel in defesas.keys():
		if defesas[cel]["vida"] <= 0:
			defesas[cel]["no"].queue_free()
			defesas.erase(cel)


func atualizar_ondas(delta):
	if onda >= ONDAS.size():
		return
	prox_vampiro -= delta
	if prox_vampiro > 0:
		return

	criar_vampiro(layout["fileiras"].pick_random())
	restantes -= 1
	if restantes > 0:
		prox_vampiro = ONDAS[onda]["intervalo"]
		return

	# acabou a onda, pausa antes da proxima
	onda += 1
	if onda < ONDAS.size():
		restantes = ONDAS[onda]["qtd"]
		prox_vampiro = PAUSA_ENTRE_ONDAS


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
	var meio = CELL_SIZE / 2.0
	var x = origem.x + (COLUMNS - 1) * CELL_SIZE + meio
	var y = origem.y + fileira * CELL_SIZE + meio
	v.position = Vector2(x, y)
	v.fileira = fileira
	# fica mais rapido a cada onda
	v.speed = VELOCIDADE_BASE + min(onda, ONDAS.size() - 1) * AUMENTO_POR_ONDA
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
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	tela_fim.add_child(fundo)

	msg_fim = Label.new()
	msg_fim.set_anchors_preset(Control.PRESET_FULL_RECT)
	msg_fim.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_fim.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	msg_fim.add_theme_font_size_override("font_size", 36)
	tela_fim.add_child(msg_fim)

	tela_fim.visible = false
	add_child(tela_fim)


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
	var cinza = Color(0.4, 0.4, 0.4)

	# casa e rua
	draw_rect(Rect2(0, origem.y, origem.x, h), Color(0.25, 0.18, 0.1))
	draw_rect(Rect2(origem.x + w, origem.y, origem.x, h), Color(0.15, 0.15, 0.18))

	var f = ThemeDB.fallback_font
	var meio_y = origem.y + h / 2.0
	draw_string(f, Vector2(origem.x / 2 - 35, meio_y), "CASA", 0, -1, 28)
	draw_string(f, Vector2(origem.x + w + origem.x / 2 - 25, meio_y), "RUA", 0, -1, 28)
	draw_string(f, Vector2(origem.x / 2 - 45, meio_y + 34), "Vida: %d" % max(vida_casa, 0), 0, -1, 22)

	draw_rect(Rect2(origem, Vector2(w, h)), Color(0.1, 0.12, 0.1))
	for x in COLUMNS + 1:
		var px = origem.x + x * CELL_SIZE
		draw_line(Vector2(px, origem.y), Vector2(px, origem.y + h), cinza)
	for y in ROWS + 1:
		var py = origem.y + y * CELL_SIZE
		draw_line(Vector2(origem.x, py), Vector2(origem.x + w, py), cinza)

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
		var r = Rect2(origem + Vector2(cel) * CELL_SIZE + Vector2(12, 12 - altura), Vector2(40, 40))
		draw_rect(r, Color(0.9, 0.7, 0.2))
		draw_rect(r, Color(0.4, 0.25, 0.05), false, 3.0)

	if hover.x != -1 and not acabou:
		var p = origem + Vector2(hover) * CELL_SIZE
		draw_rect(Rect2(p, Vector2(CELL_SIZE, CELL_SIZE)), Color(1, 1, 0, 0.35))

	var txt = "Suprimentos: %d   Defesa: %s (1, 2, 3 e V)" % [suprimentos, selecionada]
	draw_string(f, Vector2(origem.x, origem.y - 20), txt, 0, -1, 22)
	var n = min(onda + 1, ONDAS.size())
	var info = "Onda: %d / %d   Noite: %d / %d s   Semente: %d" % [n, ONDAS.size(), int(tempo_noite), int(DURACAO_NOITE), layout["semente"]]
	draw_string(f, Vector2(origem.x, origem.y + h + 40), info, 0, -1, 22)
