extends RefCounted
## Check da 3.1-3: `MalhaEngrenagem`. Contas de caderno (triângulos):
## m2 z20 (base fora da raiz): contorno de 400 pontos, 40 trechos radiais: 800 no flanco + 2·360 = 1520.
## m5 z60 (base dentro da raiz): 1080 pontos, nenhum radial: 2160 + 2·1080 = 4320.
## Volume = área do contorno · largura; área do contorno entre π·rf² e π·ra².

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_malha(0.002, 20, 0.01, 20.0, 1520)
	_malha(0.005, 60, 0.025, 20.0, 4320)
	for alfa in [14.5, 25.0]:
		for z in [6, 41, 42, 200]:
			_malha(0.002, z, 0.008, alfa, 0)
	_malha(0.0005, 6, 0.001, 20.0, 0)
	_malha(0.02, 200, 0.2, 20.0, 0)
	_invalidos()
	return _erros


func _malha(m: float, z: int, largura: float, graus: float, triangulos: int) -> void:
	var nome: String = "m%s z%d a%.1f" % [str(m * 1000.0), z, graus]
	var alfa: float = deg_to_rad(graus)
	var malha: ArrayMesh = MalhaEngrenagem.gerar(m, z, largura, alfa)
	if malha == null or malha.get_surface_count() != 1:
		_erros.append("sem malha: " + nome)
		return
	var dados: Array = malha.surface_get_arrays(0)
	var v: PackedVector3Array = dados[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = dados[Mesh.ARRAY_NORMAL]
	if v.size() == 0 or v.size() % 3 != 0 or n.size() != v.size():
		_erros.append("vetores de tamanho errado: " + nome)
		return
	if triangulos > 0:
		_confere(v.size() == 3 * triangulos, "%d triângulos, esperado %d: %s" % [v.size() / 3, triangulos, nome])
	var p: PackedVector2Array = PerfilEngrenagem.pontos(m, z, alfa)
	var area: float = 0.0  # fórmula do cadarço
	for i in p.size():
		area += p[i].cross(p[(i + 1) % p.size()]) / 2.0
	var h: float = largura / 2.0
	var volume: float = 0.0
	var frente: float = 0.0
	var tras: float = 0.0
	var flanco: float = 0.0
	var soma := Vector3.ZERO
	var zero: int = 0
	var virado: int = 0
	var dentro: int = 0
	var torto: int = 0
	for i in range(0, v.size(), 3):
		var a: Vector3 = v[i]
		var b: Vector3 = v[i + 1]
		var c: Vector3 = v[i + 2]
		var normal: Vector3 = n[i]
		var cruz: Vector3 = (c - a).cross(b - a)  # para fora na face horária do Godot
		var s: float = cruz.length() / 2.0
		if s <= m * largura * 1e-9:
			zero += 1
			continue
		if cruz.normalized().dot(normal) < 0.999 or n[i + 1] != normal or n[i + 2] != normal or absf(normal.length() - 1.0) > 1e-3:
			virado += 1
		volume += a.dot(c.cross(b)) / 6.0
		soma += cruz / 2.0
		var alturas: Array = [a.z, b.z, c.z]
		for alt in alturas:
			if absf(absf(alt) - h) > h * 1e-4:
				torto += 1
		if absf(normal.z) > 0.5:
			for alt in alturas:
				if alt * normal.z <= 0.0:
					torto += 1
			if normal.z > 0.0:
				frente += s
			else:
				tras += s
		else:
			flanco += s
			# um passo pela normal, a partir do meio da aresta, sai do contorno
			var u := Vector2(c.x - a.x, c.y - a.y)
			var w := Vector2(b.x - a.x, b.y - a.y)
			var aresta: Vector2 = u if u.length() > w.length() else w
			var q := Vector2(a.x, a.y) + aresta / 2.0
			if _no_contorno(q + Vector2(normal.x, normal.y) * m * 0.01, p):
				dentro += 1
	var perimetro: float = 0.0
	for i in p.size():
		perimetro += p[i].distance_to(p[(i + 1) % p.size()])
	_confere(zero == 0, "%d triângulos de área zero: %s" % [zero, nome])
	_confere(virado == 0, "%d faces com normal ou sentido errado: %s" % [virado, nome])
	_confere(dentro == 0, "%d normais de flanco para dentro: %s" % [dentro, nome])
	_confere(torto == 0, "vértices fora das faces z = ±largura/2: " + nome)
	_perto(frente, area, "área da tampa +Z " + nome)
	_perto(tras, area, "área da tampa −Z " + nome)
	_perto(flanco, perimetro * largura, "área do flanco " + nome)
	_perto(volume, area * largura, "volume " + nome)
	_confere(soma.length() < area * 1e-3, "malha não fecha: " + nome)
	var ra: float = m * (z + 2) / 2.0
	var rf: float = m * (z - 2.5) / 2.0
	_confere(area > PI * rf * rf and area < PI * ra * ra, "área do contorno fora de raiz..cabeça: " + nome)
	_perto(malha.get_aabb().size.z, largura, "largura " + nome)


## Regra par-ímpar (a `is_point_in_polygon` do Godot erra em alguns pontos deste contorno).
func _no_contorno(q: Vector2, p: PackedVector2Array) -> bool:
	var dentro := false
	for i in p.size():
		var a: Vector2 = p[i]
		var b: Vector2 = p[(i + 1) % p.size()]
		if (a.y > q.y) != (b.y > q.y) and q.x < a.x + (q.y - a.y) * (b.x - a.x) / (b.y - a.y):
			dentro = not dentro
	return dentro


func _invalidos() -> void:
	for l in [0.0, -0.01, NAN, INF]:
		_confere(MalhaEngrenagem.gerar(0.002, 20, l) == null, "largura " + str(l))
	_confere(MalhaEngrenagem.gerar(0.0, 20, 0.01) == null, "módulo zero")
	_confere(MalhaEngrenagem.gerar(0.002, 5, 0.01) == null, "5 dentes")
	_confere(MalhaEngrenagem.gerar(0.002, 20, 0.01, deg_to_rad(30.0)) == null, "ângulo 30°")
	_confere(MalhaEngrenagem.gerar(0.002, 20, 0.01) != null, "20° é o padrão")


func _perto(valor: float, certo: float, nome: String) -> void:
	if not (absf(valor - certo) <= absf(certo) * 1e-3):
		_erros.append("%s: deu %s, esperado %s" % [nome, str(valor), str(certo)])


func _confere(ok: bool, nome: String) -> void:
	if not ok:
		_erros.append(nome)
