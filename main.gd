extends Node2D

const CELL_SIZE = 64
const COLUMNS = 9
const ROWS = 5

var origem: Vector2
var hover = Vector2i(-1, -1)


func _ready():
	# centraliza a grade na tela
	var tela = get_viewport_rect().size
	origem = (tela - Vector2(COLUMNS, ROWS) * CELL_SIZE) / 2


func _process(_delta):
	var m = get_local_mouse_position() - origem
	var c = Vector2i(floori(m.x / CELL_SIZE), floori(m.y / CELL_SIZE))

	# mouse fora da grade
	if c.x < 0 or c.x >= COLUMNS or c.y < 0 or c.y >= ROWS:
		c = Vector2i(-1, -1)

	if c != hover:
		hover = c
		queue_redraw()


func _draw():
	var w = COLUMNS * CELL_SIZE
	var h = ROWS * CELL_SIZE
		# placeholder: casa e rua
	var marrom = Color(0.25, 0.18, 0.1)
	var asfalto = Color(0.15, 0.15, 0.18)
	draw_rect(Rect2(0, origem.y, origem.x, h), marrom)
	draw_rect(Rect2(origem.x + w, origem.y, origem.x, h), asfalto)

	# textos 
	var f = ThemeDB.fallback_font
	var meio_y = origem.y + h / 2
	draw_string(f, Vector2(origem.x / 2 - 35, meio_y), "CASA", 0, -1, 28)
	draw_string(f, Vector2(origem.x + w + origem.x / 2 - 25, meio_y), "RUA", 0, -1, 28)
	var cinza = Color(0.4, 0.4, 0.4)

	draw_rect(Rect2(origem, Vector2(w, h)), Color(0.1, 0.12, 0.1))

	# linhas verticais e horizontais
	for x in COLUMNS + 1:
		var px = origem.x + x * CELL_SIZE
		draw_line(Vector2(px, origem.y), Vector2(px, origem.y + h), cinza)
	for y in ROWS + 1:
		var py = origem.y + y * CELL_SIZE
		draw_line(Vector2(origem.x, py), Vector2(origem.x + w, py), cinza)

	if hover.x != -1:
		var p = origem + Vector2(hover) * CELL_SIZE
		draw_rect(Rect2(p, Vector2(CELL_SIZE, CELL_SIZE)), Color(1, 1, 0, 0.35))
