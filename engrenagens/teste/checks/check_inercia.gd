extends RefCounted
## Check da 2.2-2: funções de inércia (`Inercia`). Contas de caderno (SI):
## volante de aço (7850 kg/m³), raio 15 cm, espessura 3 cm: m = 16,6465 kg, J = ½·m·r² = 0,187273 kg·m².
## eixo de aço, raio 12,5 mm, 50 cm: m = 1,92668 kg, J = 1,50522e-4 kg·m².
## cilindro oco de 2 kg, r_int 0,1 m e r_ext 0,2 m: J = ½·2·(0,01 + 0,04) = 0,05 kg·m².

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_disco_e_volante()
	_eixo()
	_oco()
	_invalidos()
	return _erros


func _disco_e_volante() -> void:
	_perto(Inercia.disco(2.0, 0.1), 0.01, "disco 2 kg, 10 cm")
	_perto(Inercia.disco(16.646514, 0.15), 0.187273, "disco do volante de aço")
	_perto(Inercia.disco_de_material(7850.0, 0.15, 0.03), 0.187273, "disco pelo material (ρ, r, h)")
	_confere(Inercia.disco(0.0, 0.15) == 0.0 and Inercia.disco(3.0, 0.0) == 0.0, "massa 0 ou raio 0 dá J = 0")
	# o volante novo do jogo (2.2-1) dá o mesmo valor do caderno
	var v: Peca = ListaPecas.criar_por_tipo("volante")
	_confere(v is PecaVolante, "criar_por_tipo(\"volante\") dá um volante")
	if v == null:
		return
	var c: PecaCilindro = v as PecaCilindro
	_perto(Inercia.disco(c.massa(), c.raio), 0.187273, "J do volante novo do jogo")
	_perto(Inercia.disco(c.massa(), c.raio) * 4.0, Inercia.disco(c.massa(), c.raio * 2.0), "dobrar o raio quadruplica J")
	v.free()


func _eixo() -> void:
	_perto(Inercia.eixo(1.92668, 0.0125), 1.50522e-4, "eixo de aço 12,5 mm × 50 cm")
	_confere(Inercia.eixo(1.5, 0.02) == Inercia.disco(1.5, 0.02), "eixo = disco com a mesma massa e raio")


func _oco() -> void:
	_perto(Inercia.cilindro_oco(2.0, 0.1, 0.2), 0.05, "cilindro oco 2 kg, 10 e 20 cm")
	_perto(Inercia.cilindro_oco(3.0, 0.0, 0.2), Inercia.disco(3.0, 0.2), "r_int = 0 vira o disco")
	_perto(Inercia.cilindro_oco(3.0, 0.2, 0.2), 3.0 * 0.2 * 0.2, "r_int = r_ext vira anel fino (m·r²)")
	var j: float = Inercia.cilindro_oco(2.0, 0.1, 0.2)
	_confere(j > Inercia.disco(2.0, 0.2) and j < 2.0 * 0.2 * 0.2, "oco fica entre o disco (½·m·r²) e o anel fino (m·r²) de raio r_ext")


func _invalidos() -> void:
	_confere(is_nan(Inercia.disco(-1.0, 0.1)), "massa negativa dá NaN")
	_confere(is_nan(Inercia.disco(1.0, -0.1)), "raio negativo dá NaN")
	_confere(is_nan(Inercia.disco(NAN, 0.1)) and is_nan(Inercia.disco(1.0, INF)), "NaN ou infinito na entrada dá NaN")
	_confere(is_nan(Inercia.cilindro_oco(1.0, 0.3, 0.2)), "raio interno maior que o externo dá NaN")
	_confere(is_nan(Inercia.disco_de_material(7850.0, 0.15, -0.03)), "espessura negativa dá NaN")


func _perto(v: float, esperado: float, o_que: String) -> void:
	_confere(absf(v - esperado) <= absf(esperado) * 0.001, "%s: %f (esperado %f)" % [o_que, v, esperado])


func _confere(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)
