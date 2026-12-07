class_name Gerador
extends RefCounted

# monta o mapa da noite a partir da semente
static func gerar(semente, colunas, linhas, qtd_fileiras = -1):
	var rng = RandomNumberGenerator.new()
	rng.seed = semente

	# fileiras abertas (se a noite nao disser quantas, sorteia de 3 ate todas)
	var quantas = qtd_fileiras
	if quantas <= 0:
		quantas = rng.randi_range(3, linhas)
	var idx = range(linhas)
	embaralhar(idx, rng)
	var fileiras = idx.slice(0, quantas)
	fileiras.sort()

	# 0 a 2 obstaculos por fileira, longe da casa e da rua
	var obstaculos = []
	for f in fileiras:
		var cols = range(1, colunas - 1)
		embaralhar(cols, rng)
		for k in rng.randi_range(0, 2):
			obstaculos.append(Vector2i(cols[k], f))

	# suprimentos so em celula livre
	var livres = []
	for f in fileiras:
		for c in range(1, colunas - 1):
			if not obstaculos.has(Vector2i(c, f)):
				livres.append(Vector2i(c, f))
	embaralhar(livres, rng)
	var suprimentos = livres.slice(0, rng.randi_range(4, 6))

	return {"semente": semente, "fileiras": fileiras, "obstaculos": obstaculos, "suprimentos": suprimentos}


# o shuffle() do godot ignora a semente, por isso esse aqui
static func embaralhar(arr, rng):
	for i in range(arr.size() - 1, 0, -1):
		var j = rng.randi_range(0, i)
		var aux = arr[i]
		arr[i] = arr[j]
		arr[j] = aux