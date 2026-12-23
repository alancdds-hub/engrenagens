extends RefCounted
## Check da 3.2-1: `Engrenamento` (eixos paralelos, mesmo módulo, mesmo ângulo de pressão).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_eixos()
	_modulo()
	_angulo()
	_par()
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


## Eixo Z inclinado de `graus` em torno de X.
func _inclinado(graus: float) -> Vector3:
	return Basis(Vector3.RIGHT, deg_to_rad(graus)).z


func _confere(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)
