extends RefCounted
## Check da 3.1-2: `PerfilEngrenagem`. Contas de caderno (mm na conta, m no código):
## m = 2, z = 20, 20°: cabeça r 22, raiz r 17,5, base r 18,794; espessura π no primitivo, 1,38976 no topo.
## m = 5, z = 60, 20° (base dentro da raiz): 7,85398 no primitivo, 3,92831 no topo.
## m = 1, z = 6, 25°: 1,57080 no primitivo, 0,28903 no topo.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_caderno(0.002, 20, 20.0, 0.00138976)
	_caderno(0.005, 60, 20.0, 0.00392831)
	_caderno(0.001, 6, 25.0, 0.000289026)
	# abaixo da base (m2 z20) o flanco é radial: meio ângulo π/40 + inv 20°; em r 18,1: 3,38268
	_perto(_espessura(PerfilEngrenagem.pontos(0.002, 20), 20, 0.0181), 0.00338268, "flanco radial abaixo da base")
	for alfa in [14.5, 20.0, 25.0]:
		for z in [6, 17, 41, 42, 100, 200]:
			_forma(0.002, z, deg_to_rad(alfa))
	_forma(0.0005, 200, deg_to_rad(20.0))
	_forma(0.02, 6, deg_to_rad(20.0))
	_invalidos()
	return _erros


func _caderno(m: float, z: int, graus: float, topo: float) -> void:
	var alfa: float = deg_to_rad(graus)
	var p: PackedVector2Array = PerfilEngrenagem.pontos(m, z, alfa)
	var nome: String = "m%s z%d" % [str(m * 1000.0), z]
	if p.is_empty():
		_erros.append("vazio: " + nome)
		return
	_perto(_espessura(p, z, m * z / 2.0), PI * m / 2.0, "espessura no primitivo " + nome)
	_perto(_espessura(p, z, m * (z + 2) / 2.0 * (1.0 - 1e-6)), topo, "espessura no topo " + nome)


func _forma(m: float, z: int, alfa: float) -> void:
	var p: PackedVector2Array = PerfilEngrenagem.pontos(m, z, alfa)
	var nome: String = "m%s z%d a%.1f" % [str(m * 1000.0), z, rad_to_deg(alfa)]
	if p.is_empty() or p.size() % z != 0:
		_erros.append("vazio ou pontos não divisíveis por z: " + nome)
		return
	var ra: float = m * (z + 2) / 2.0
	var rf: float = m * (z - 2.5) / 2.0
	var rb: float = m * z * cos(alfa) / 2.0
	var por_dente: int = p.size() / z
	var gira := Transform2D(TAU / z, Vector2.ZERO)
	var menor: float = INF
	var maior: float = 0.0
	var dentes: int = 0
	var volta: float = 0.0
	var simetria: float = 0.0
	var espelho: float = 0.0
	var evolvente: float = 0.0
	var recuo: float = 0.0
	for i in p.size():
		var a: Vector2 = p[i]
		var b: Vector2 = p[(i + 1) % p.size()]
		var r: float = a.length()
		menor = minf(menor, r)
		maior = maxf(maior, r)
		# um dente = um trecho seguido de pontos na cabeça
		if absf(r - ra) > m * 1e-3 and absf(b.length() - ra) <= m * 1e-3:
			dentes += 1
		# contorno anti-horário, sem voltar: então não se cruza
		var passo: float = a.angle_to(b)
		volta += passo
		recuo = minf(recuo, passo)
		# girar um passo cai no dente seguinte
		simetria = maxf(simetria, (gira * a).distance_to(p[(i + por_dente) % p.size()]))
		# cada dente é espelhado no próprio eixo
		var local: float = wrapf(a.angle(), -PI / z, PI / z)
		if absf(local + PI / z) > 1e-4 and absf(local - PI / z) > 1e-4:
			espelho = maxf(espelho, _mais_perto(p, a.rotated(-2.0 * local), por_dente))
		# nos flancos, fora da base: |ângulo| + inv(a_r) é constante (evolvente)
		if r > maxf(rf, rb) + m * 1e-3 and r < ra - m * 1e-3:
			var ar: float = acos(rb / r)
			evolvente = maxf(evolvente, absf(absf(local) + tan(ar) - ar - (PI / (2.0 * z) + tan(alfa) - alfa)))
	_confere(dentes == z, "nº de dentes %d: %s" % [dentes, nome])
	_perto(maior, ra, "raio de cabeça " + nome)
	_perto(menor, rf, "raio de raiz " + nome)
	_confere(recuo > -1e-5 and absf(volta - TAU) < 1e-4, "contorno não dá uma volta anti-horária: " + nome)
	_confere(simetria < m * 1e-3, "simetria de rotação " + nome)
	_confere(espelho < m * 1e-3, "simetria do dente " + nome)
	_confere(evolvente < 1e-5, "flanco fora da evolvente (%s rad): %s" % [str(evolvente), nome])
	for i in p.size():
		if p[i].distance_to(p[(i + 1) % p.size()]) < m * 1e-5:
			_erros.append("ponto repetido: " + nome)
			break


## Arco do dente 0 cortado pelo círculo de raio r.
func _espessura(p: PackedVector2Array, z: int, r: float) -> float:
	var angulos: Array = []
	for i in p.size():
		var a: Vector2 = p[i]
		var b: Vector2 = p[(i + 1) % p.size()]
		if (a.length() < r) != (b.length() < r) and absf(a.angle()) < PI / z:
			var t: float = (r - a.length()) / (b.length() - a.length())
			angulos.append(a.lerp(b, t).angle())
	if angulos.size() != 2:
		return -1.0
	return absf(angulos[1] - angulos[0]) * r


## Distância ao ponto mais próximo; o espelho fica no mesmo dente, então basta olhar em volta dele.
func _mais_perto(p: PackedVector2Array, q: Vector2, por_dente: int) -> float:
	var k: int = roundi(q.angle() / (TAU * por_dente / p.size()))
	var d: float = INF
	for i in range(-por_dente, por_dente + 1):
		d = minf(d, q.distance_to(p[posmod(k * por_dente + i, p.size())]))
	return d


func _invalidos() -> void:
	_confere(PerfilEngrenagem.pontos(0.0, 20).is_empty(), "módulo zero")
	_confere(PerfilEngrenagem.pontos(NAN, 20).is_empty(), "módulo NaN")
	_confere(PerfilEngrenagem.pontos(0.002, 5).is_empty(), "5 dentes")
	_confere(PerfilEngrenagem.pontos(0.002, 201).is_empty(), "201 dentes")
	_confere(PerfilEngrenagem.pontos(0.002, 20, NAN).is_empty(), "ângulo NaN")
	_confere(PerfilEngrenagem.pontos(0.002, 20, deg_to_rad(30.0)).is_empty(), "ângulo 30°")
	_confere(PerfilEngrenagem.pontos(0.002, 20) == PerfilEngrenagem.pontos(0.002, 20, deg_to_rad(20.0)), "20° é o padrão")
	var p: PackedVector2Array = PerfilEngrenagem.pontos(0.002, 20)
	_confere(not Geometry2D.triangulate_polygon(p).is_empty(), "o contorno não triangula")


func _perto(valor: float, certo: float, nome: String) -> void:
	if not (absf(valor - certo) <= absf(certo) * 1e-3):
		_erros.append("%s: deu %s, esperado %s" % [nome, str(valor), str(certo)])


func _confere(ok: bool, nome: String) -> void:
	if not ok:
		_erros.append(nome)
