extends RefCounted
## Check da 3.1-1: `GeometriaEngrenagem`. Contas de caderno (mm na conta, m no código):
## m = 2, z = 20, 20°: primitivo 40, externo 44, base 40·cos 20° = 37,58770, raiz 35, passo 6,283185.
## m = 5, z = 40, 20°: primitivo 200, externo 210, base 187,93852, raiz 187,5.
## m = 1, z = 6, 25°: primitivo 6, externo 8, base 6·cos 25° = 5,43785, raiz 3,5.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_caderno()
	_base_e_raiz()
	_limites()
	_dente_nunca_pontudo()
	return _erros


func _caderno() -> void:
	_perto(GeometriaEngrenagem.diametro_primitivo(0.002, 20), 0.040, "primitivo m2 z20")
	_perto(GeometriaEngrenagem.diametro_externo(0.002, 20), 0.044, "externo m2 z20")
	_perto(GeometriaEngrenagem.diametro_base(0.002, 20), 0.03758770, "base m2 z20 (20° é o padrão)")
	_perto(GeometriaEngrenagem.diametro_raiz(0.002, 20), 0.035, "raiz m2 z20")
	_perto(GeometriaEngrenagem.passo(0.002), 0.006283185, "passo m2")
	_perto(GeometriaEngrenagem.diametro_primitivo(0.005, 40), 0.200, "primitivo m5 z40")
	_perto(GeometriaEngrenagem.diametro_externo(0.005, 40), 0.210, "externo m5 z40")
	_perto(GeometriaEngrenagem.diametro_base(0.005, 40), 0.18793852, "base m5 z40")
	_perto(GeometriaEngrenagem.diametro_raiz(0.005, 40), 0.1875, "raiz m5 z40")
	_perto(GeometriaEngrenagem.diametro_base(0.001, 6, deg_to_rad(25.0)), 0.00543785, "base m1 z6 25°")
	_perto(GeometriaEngrenagem.diametro_raiz(0.001, 6), 0.0035, "raiz m1 z6")


func _base_e_raiz() -> void:
	_confere(GeometriaEngrenagem.diametro_base(0.002, 41) > GeometriaEngrenagem.diametro_raiz(0.002, 41), "z41: base fora da raiz")
	_confere(GeometriaEngrenagem.diametro_base(0.002, 42) < GeometriaEngrenagem.diametro_raiz(0.002, 42), "z42: base dentro da raiz")


func _limites() -> void:
	# nas pontas vale; o módulo chega como sai da conversão de mm
	for m in [0.5 / 1000.0, 0.5 * 0.001, 20.0 / 1000.0]:
		_confere(GeometriaEngrenagem.modulo_valido(m), "módulo %f m vale" % m)
	for m in [0.00049, 0.0201, 0.0, -0.002, NAN, INF]:
		_confere(not GeometriaEngrenagem.modulo_valido(m), "módulo %f m não vale" % m)
		_confere(is_nan(GeometriaEngrenagem.diametro_primitivo(m, 20)), "primitivo com módulo %f dá NaN" % m)
		_confere(is_nan(GeometriaEngrenagem.diametro_externo(m, 20)), "externo com módulo %f dá NaN" % m)
		_confere(is_nan(GeometriaEngrenagem.diametro_base(m, 20)), "base com módulo %f dá NaN" % m)
		_confere(is_nan(GeometriaEngrenagem.diametro_raiz(m, 20)), "raiz com módulo %f dá NaN" % m)
		_confere(is_nan(GeometriaEngrenagem.passo(m)), "passo com módulo %f dá NaN" % m)
	for z in [6, 200]:
		_confere(GeometriaEngrenagem.dentes_validos(z), "%d dentes vale" % z)
		_confere(is_finite(GeometriaEngrenagem.diametro_externo(0.002, z)), "externo com %d dentes" % z)
	for z in [5, 201, 0, -20]:
		_confere(not GeometriaEngrenagem.dentes_validos(z), "%d dentes não vale" % z)
		_confere(is_nan(GeometriaEngrenagem.diametro_primitivo(0.002, z)), "primitivo com %d dentes dá NaN" % z)
		_confere(is_nan(GeometriaEngrenagem.diametro_externo(0.002, z)), "externo com %d dentes dá NaN" % z)
		_confere(is_nan(GeometriaEngrenagem.diametro_base(0.002, z)), "base com %d dentes dá NaN" % z)
		_confere(is_nan(GeometriaEngrenagem.diametro_raiz(0.002, z)), "raiz com %d dentes dá NaN" % z)
	for g in [14.5, 20.0, 25.0]:
		_confere(GeometriaEngrenagem.angulo_valido(deg_to_rad(g)), "ângulo %f° vale" % g)
	for a in [deg_to_rad(14.0), deg_to_rad(25.5), 0.0, 20.0, NAN]:
		_confere(not GeometriaEngrenagem.angulo_valido(a), "ângulo %f rad não vale" % a)
		_confere(is_nan(GeometriaEngrenagem.diametro_base(0.002, 20, a)), "base com ângulo %f dá NaN" % a)


## Espessura do dente no diâmetro externo: sa = da·(π/(2z) + inv α − inv αa), com cos αa = db/da.
## Precisa ser positiva em todos os limites, senão as duas faces do dente se cruzam.
func _dente_nunca_pontudo() -> void:
	for z in [GeometriaEngrenagem.DENTES_MIN, GeometriaEngrenagem.DENTES_MAX]:
		for a in [GeometriaEngrenagem.ANGULO_MIN, GeometriaEngrenagem.ANGULO_MAX]:
			var da: float = GeometriaEngrenagem.diametro_externo(0.002, z)
			var aa: float = acos(GeometriaEngrenagem.diametro_base(0.002, z, a) / da)
			var sa: float = da * (PI / (2.0 * z) + (tan(a) - a) - (tan(aa) - aa))
			_confere(sa > 0.0, "dente pontudo com z = %d e α = %f" % [z, a])


func _perto(v: float, esperado: float, o_que: String) -> void:
	_confere(absf(v - esperado) <= absf(esperado) * 0.001, "%s: %f (esperado %f)" % [o_que, v, esperado])


func _confere(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)
