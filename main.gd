extends Node2D

const CELL_SIZE = 64
const COLUMNS = 9
const ROWS = 5

const VAMPIRO_CENA = preload("res://vampiro.tscn")

# custo e cor provisórios
const DEFESAS = {
	"alho": {"custo": 50, "cor": Color(0, 0.6, 0.2)},
	"cruz": {"custo": 75, "cor": Color(0.9, 0.9, 0.9)},
}

var origem: Vector2
var hover = Vector2i(-1, -1)

var suprimentos = 150
var selecionada = "alho"
var defesas = {}


func _ready():
	var tela = get_viewport_rect().size
	origem = (tela - Vector2(COLUMNS, ROWS) * CELL_SIZE) / 2

	# teste
	criar_vampiro(1)


func _process(_delta):
	var m = get_local_mouse_position() - origem
	var c = Vector2i(floori(m.x / CELL_SIZE), floori(m.y / CELL_SIZE))

	if c.x < 0 or c.x >= COLUMNS or c.y < 0 or c.y >= ROWS:
		c = Vector2i(-1, -1)

	if c != hover:
		hover = c
		queue_redraw()


func _unhandled_input(event):
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_1:
			selecionada = "alho"
			queue_redraw()
		elif event.keycode == KEY_2:
			selecionada = "cruz"
			queue_redraw()

	var clicou = event is InputEventMouseButton and event.pressed
	if clicou and event.button_index == MOUSE_BUTTON_LEFT:
		colocar_defesa(hover)


func colocar_defesa(celula):
	if celula.x == -1 or defesas.has(celula):
		return
	var custo = DEFESAS[selecionada]["custo"]
	if suprimentos < custo:
		return

	suprimentos -= custo

	# placeholder: quadrado antes do sprite
	var d = ColorRect.new()
	d.size = Vector2(CELL_SIZE - 8, CELL_SIZE - 8)
	d.color = DEFESAS[selecionada]["cor"]
	d.position = origem + Vector2(celula) * CELL_SIZE + Vector2(4, 4)
	add_child(d)
	defesas[celula] = d
	queue_redraw()


func criar_vampiro(fileira):
	var v = VAMPIRO_CENA.instantiate()
	var meio = CELL_SIZE / 2.0
	var x = origem.x + (COLUMNS - 1) * CELL_SIZE + meio
	var y = origem.y + fileira * CELL_SIZE + meio
	v.position = Vector2(x, y)
	add_child(v)


func _draw():
	var w = COLUMNS * CELL_SIZE
	var h = ROWS * CELL_SIZE
	var cinza = Color(0.4, 0.4, 0.4)

	# casa e rua provisórias
	draw_rect(Rect2(0, origem.y, origem.x, h), Color(0.25, 0.18, 0.1))
	draw_rect(Rect2(origem.x + w, origem.y, origem.x, h), Color(0.15, 0.15, 0.18))

	var f = ThemeDB.fallback_font
	var meio_y = origem.y + h / 2.0
	draw_string(f, Vector2(origem.x / 2 - 35, meio_y), "CASA", 0, -1, 28)
	draw_string(f, Vector2(origem.x + w + origem.x / 2 - 25, meio_y), "RUA", 0, -1, 28)

	draw_rect(Rect2(origem, Vector2(w, h)), Color(0.1, 0.12, 0.1))
	for x in COLUMNS + 1:
		var px = origem.x + x * CELL_SIZE
		draw_line(Vector2(px, origem.y), Vector2(px, origem.y + h), cinza)
	for y in ROWS + 1:
		var py = origem.y + y * CELL_SIZE
		draw_line(Vector2(origem.x, py), Vector2(origem.x + w, py), cinza)

	if hover.x != -1:
		var p = origem + Vector2(hover) * CELL_SIZE
		draw_rect(Rect2(p, Vector2(CELL_SIZE, CELL_SIZE)), Color(1, 1, 0, 0.35))

	var txt = "Suprimentos: %d   Defesa: %s (1 e 2)" % [suprimentos, selecionada]
	draw_string(f, Vector2(origem.x, origem.y - 20), txt, 0, -1, 22)
