extends RefCounted
## Check de `Engrenamento.resultado` (3.2-3).
## Caderno: m = 5 mm, z = 20 e 40 → a = 150 mm; folga ±0,5 mm; larguras de 20 mm.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_distancia()
	_largura()
	_modulo()
	_sem_resultado()
	return _erros


func _distancia() -> void:
	for mm in [149.5, 150.0, 150.5]:
		_par(_a(), _b(mm), "engrenada", "%f mm" % mm)
	for mm in [0.0, 100.0, 149.4]:
		_par(_a(), _b(mm), "sobreposta", "%f mm" % mm)
	for mm in [150.6, 200.0, 5000.0]:
		_par(_a(), _b(mm), "longe", "%f mm" % mm)
	# Engrenagem virada de costas e par no eixo X (plano Y-Z).
	var costas: Engrenamento.Roda = _b(150.0)
	costas.eixo = Vector3.FORWARD
	_par(_a(), costas, "engrenada", "virada de costas")
	var x1: Engrenamento.Roda = _a()
	var x2: Engrenamento.Roda = _b(0.0)
	x1.eixo = Vector3.RIGHT
	x2.eixo = Vector3.RIGHT
	x2.centro = x1.centro + Vector3(0.0, 0.09, 0.12)
	_par(x1, x2, "engrenada", "eixo X")


func _largura() -> void:
	_par(_a(), _b(150.0, 19.0), "engrenada", "19 mm no eixo")
	_par(_a(), _b(100.0, 19.0), "sobreposta", "perto, 19 mm no eixo")
	for axial in [20.0, -25.0, 300.0]:
		_par(_a(), _b(150.0, axial), "longe", "%f mm no eixo, distância certa" % axial)
		_par(_a(), _b(100.0, axial), "longe", "%f mm no eixo, perto" % axial)
		_par(_a(), _b(0.0, axial), "longe", "%f mm no mesmo eixo" % axial)


func _modulo() -> void:
	for mm in [0.0, 135.0, 150.0, 900.0]:
		var b: Engrenamento.Roda = _b(mm)
		b.m = 0.004
		_par(_a(), b, "módulos diferentes", "m4 a %f mm" % mm)
	var torta: Engrenamento.Roda = _b(150.0, 100.0)
	torta.m = 0.004
	torta.eixo = Vector3.RIGHT
	_par(_a(), torta, "módulos diferentes", "m4, torta e afastada")


func _sem_resultado() -> void:
	for mm in [0.0, 150.0, 900.0]:
		var torta: Engrenamento.Roda = _b(mm)
		torta.eixo = Vector3.RIGHT
		_par(_a(), torta, "", "eixo torto a %f mm" % mm)
		var alfa: Engrenamento.Roda = _b(mm)
		alfa.alfa = deg_to_rad(25.0)
		_par(_a(), alfa, "", "α diferente a %f mm" % mm)
	var ruins: Array = [
		["centro", Vector3(NAN, 0, 0)], ["centro", Vector3(INF, 0, 0)], ["eixo", Vector3.ZERO],
		["m", 0.0], ["m", NAN], ["m", 0.03], ["z", 5], ["z", 201], ["alfa", 0.0], ["alfa", NAN],
		["largura", 0.0], ["largura", -0.02], ["largura", NAN], ["largura", INF],
	]
	for ruim in ruins:
		var r: Engrenamento.Roda = _b(150.0)
		r.set(ruim[0], ruim[1])
		_par(_a(), r, "", "%s = %s" % ruim)
	_confere(Engrenamento.resultado(null, _a()) == "", "1ª nula")
	_confere(Engrenamento.resultado(_a(), null) == "", "2ª nula")


func _a() -> Engrenamento.Roda:
	return Engrenamento.Roda.new(Vector3(1.0, 0.5, -0.3), Vector3.BACK, 0.005, 20,
			GeometriaEngrenagem.ANGULO_PADRAO, 0.02)


## Segunda roda (z = 40) a `mm` de distância em X e `axial` mm no eixo Z.
func _b(mm: float, axial: float = 0.0) -> Engrenamento.Roda:
	var r: Engrenamento.Roda = _a()
	r.z = 40
	r.centro += Vector3(mm / 1000.0, 0.0, axial / 1000.0)
	return r


## O par dá o mesmo resultado nas duas ordens.
func _par(a: Engrenamento.Roda, b: Engrenamento.Roda, esperado: String, o_que: String) -> void:
	var ida: String = Engrenamento.resultado(a, b)
	var volta: String = Engrenamento.resultado(b, a)
	_confere(ida == esperado, "%s: veio '%s', esperado '%s'" % [o_que, ida, esperado])
	_confere(volta == esperado, "%s (trocado): veio '%s', esperado '%s'" % [o_que, volta, esperado])


func _confere(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)
