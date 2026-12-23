extends RefCounted
## Check de `Engrenamento`: eixos paralelos, mesmo módulo e ângulo (3.2-1), distância e largura (3.2-2).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_eixos()
	_modulo()
	_angulo()
	_par()
	_distancia()
	_largura()
	return _erros


func _eixos() -> void:
	var z := Vector3.BACK # (0, 0, 1)
	_confere(Engrenamento.eixos_paralelos(z, z), "Z com Z")
	_confere(Engrenamento.eixos_paralelos(z, -z), "Z com -Z (virada de costas)")
	_confere(Engrenamento.eixos_paralelos(z * 3.0, z * 0.002), "tamanho do vetor não importa")
	_confere(Engrenamento.eixos_paralelos(z, Basis(Vector3.UP, PI).z), "peça girada 180° em Y")
	_confere(Engrenamento.eixos_paralelos(z, Basis(Vector3.BACK, 1.234).z), "giro no próprio eixo")
	for g in [0.4, -0.4, 179.6]:
		_confere(Engrenamento.eixos_paralelos(z, _inclinado(g)), "%f° está dentro da folga" % g)
	for g in [0.6, -0.6, 179.4, 45.0, 90.0]:
		_confere(not Engrenamento.eixos_paralelos(z, _inclinado(g)), "%f° não é paralelo" % g)
		_confere(not Engrenamento.eixos_paralelos(_inclinado(g), z), "%f° trocado não é paralelo" % g)
	for ruim in [Vector3.ZERO, Vector3(NAN, 0, 1), Vector3(0, 0, INF), Vector3(1e20, 0, 1e20), Vector3(0, 0, 1e-9)]:
		_confere(not Engrenamento.eixos_paralelos(ruim, z), "eixo ruim %s (1º)" % ruim)
		_confere(not Engrenamento.eixos_paralelos(z, ruim), "eixo ruim %s (2º)" % ruim)


func _modulo() -> void:
	_confere(Engrenamento.mesmo_modulo(0.002, 0.002), "m2 com m2")
	_confere(Engrenamento.mesmo_modulo(0.002, 2.0 * 0.001), "m2 convertido de mm")
	_confere(Engrenamento.mesmo_modulo(0.002, 0.0020005), "0,0005 mm é folga")
	for par in [[0.002, 0.0025], [0.0025, 0.002], [0.002, 0.002002], [0.002002, 0.002]]:
		_confere(not Engrenamento.mesmo_modulo(par[0], par[1]), "módulos %s diferentes" % [par])
	for ruim in [0.0, -0.002, 0.03, NAN, INF]:
		_confere(not Engrenamento.mesmo_modulo(ruim, ruim), "módulo inválido %f" % ruim)


func _angulo() -> void:
	var a20: float = GeometriaEngrenagem.ANGULO_PADRAO
	_confere(Engrenamento.mesmo_angulo(a20, deg_to_rad(20.0)), "20° com 20°")
	_confere(Engrenamento.mesmo_angulo(a20, deg_to_rad(20.005)), "0,005° é folga")
	for g in [14.5, 25.0, 20.02, 19.98]:
		_confere(not Engrenamento.mesmo_angulo(a20, deg_to_rad(g)), "20° com %f°" % g)
		_confere(not Engrenamento.mesmo_angulo(deg_to_rad(g), a20), "%f° com 20°" % g)
	for ruim in [0.0, 20.0, NAN, INF]:
		_confere(not Engrenamento.mesmo_angulo(ruim, ruim), "ângulo inválido %f" % ruim)


func _par() -> void:
	var z := Vector3.BACK
	var a: float = GeometriaEngrenagem.ANGULO_PADRAO
	_confere(Engrenamento.compativeis(z, 0.005, a, -z, 0.005, a), "par bom")
	_confere(not Engrenamento.compativeis(z, 0.005, a, Vector3.RIGHT, 0.005, a), "só os eixos errados")
	_confere(not Engrenamento.compativeis(z, 0.005, a, z, 0.004, a), "só o módulo errado")
	_confere(not Engrenamento.compativeis(z, 0.005, a, z, 0.005, deg_to_rad(25.0)), "só o ângulo errado")


## Caderno: m = 5 mm, z = 20 e 40 → a = 5·60/2 = 150 mm.
func _distancia() -> void:
	var z := Vector3.BACK
	var o := Vector3(1.0, 0.5, -0.3)
	_confere(is_equal_approx(Engrenamento.distancia_centros(0.005, 20, 40), 0.15), "a = 150 mm")
	_confere(is_equal_approx(Engrenamento.distancia_centros(0.002, 20, 30), 0.05), "a = 50 mm")
	for mm in [149.5, 150.0, 150.5]:
		_confere(Engrenamento.distancia_certa(o, o + Vector3(mm / 1000.0, 0, 0), z, 0.005, 20, 40), "%f mm engrena" % mm)
	for mm in [0.0, 100.0, 149.4, 150.6, 200.0]:
		_confere(not Engrenamento.distancia_certa(o, o + Vector3(mm / 1000.0, 0, 0), z, 0.005, 20, 40), "%f mm não" % mm)
	# 90-120-150 no plano, com 70 mm ao longo do eixo: o deslocamento axial não entra na distância.
	var b := o + Vector3(-0.09, 0.12, 0.07)
	_confere(absf(Engrenamento.distancia_no_plano(o, b, z * 4.0) - 0.15) < 1e-6, "plano 150 mm")
	_confere(absf(Engrenamento.deslocamento_axial(o, b, -z * 4.0) - 0.07) < 1e-6, "axial 70 mm")
	_confere(Engrenamento.distancia_certa(o, b, z, 0.005, 20, 40), "diagonal engrena")
	# Eixo em X: o plano passa a ser Y-Z.
	_confere(Engrenamento.distancia_certa(o, o + Vector3(0.3, 0.09, 0.12), Vector3.RIGHT, 0.005, 20, 40), "eixo X")
	# Folga configurável.
	var c := o + Vector3(0.1509, 0, 0)
	_confere(Engrenamento.distancia_certa(o, c, z, 0.005, 20, 40, 0.001), "folga 1 mm")
	_confere(Engrenamento.distancia_certa(o, o + Vector3(0.15, 0, 0), z, 0.005, 20, 40, 0.0), "folga zero, exata")
	for ruim in [-0.001, -1e-7, NAN, INF]:
		_confere(not Engrenamento.distancia_certa(o, o + Vector3(0.15, 0, 0), z, 0.005, 20, 40, ruim), "folga %f" % ruim)
	# Entradas inválidas.
	_confere(is_nan(Engrenamento.distancia_centros(0.005, 5, 40)), "5 dentes")
	_confere(is_nan(Engrenamento.distancia_centros(0.005, 20, 201)), "201 dentes")
	_confere(is_nan(Engrenamento.distancia_centros(0.0, 20, 40)), "módulo zero")
	_confere(is_nan(Engrenamento.distancia_no_plano(o, b, Vector3.ZERO)), "eixo nulo no plano")
	_confere(is_nan(Engrenamento.deslocamento_axial(Vector3(NAN, 0, 0), b, z)), "centro NaN")
	_confere(not Engrenamento.distancia_certa(o, Vector3(INF, 0, 0), z, 0.005, 20, 40), "centro infinito")


## Larguras de 20 mm: sobrepõem enquanto o deslocamento no eixo for menor que 20 mm.
func _largura() -> void:
	var z := Vector3.BACK
	var o := Vector3(1.0, 0.5, -0.3)
	for mm in [0.0, 19.9, -19.9]:
		_confere(Engrenamento.larguras_sobrepoem(o, o + Vector3(0.15, 0, mm / 1000.0), z, 0.02, 0.02), "%f mm sobrepõe" % mm)
	for mm in [20.0, -20.0, 20.1, 100.0]:
		_confere(not Engrenamento.larguras_sobrepoem(o, o + Vector3(0.15, 0, mm / 1000.0), z, 0.02, 0.02), "%f mm não" % mm)
	# Larguras diferentes, 10 e 30 mm: o limite também é 20 mm.
	_confere(Engrenamento.larguras_sobrepoem(o, o + Vector3(0, 0, 0.019), z, 0.01, 0.03), "10+30 a 19 mm")
	_confere(not Engrenamento.larguras_sobrepoem(o, o + Vector3(0, 0, 0.021), z, 0.01, 0.03), "10+30 a 21 mm")
	for ruim in [0.0, -0.02, NAN, INF]:
		_confere(not Engrenamento.larguras_sobrepoem(o, o, z, ruim, 0.05), "largura %f (1ª)" % ruim)
		_confere(not Engrenamento.larguras_sobrepoem(o, o, z, 0.05, ruim), "largura %f (2ª)" % ruim)
	_confere(not Engrenamento.larguras_sobrepoem(o, o, Vector3.ZERO, 0.02, 0.02), "eixo nulo na largura")


## Eixo Z inclinado de `graus` em torno de X.
func _inclinado(graus: float) -> Vector3:
	return Basis(Vector3.RIGHT, deg_to_rad(graus)).z


func _confere(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)
