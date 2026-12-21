extends RefCounted
## Check da 2.4-2: curva τ = τmáx·(1 − ω/ω₀) (`CurvaMotor`). Caderno, motor novo (1.750 rpm, 4 N·m):
## ω₀ = 1750·2π/60 = 183,2596 rad/s; parado 4 N·m; a 875 rpm 2 N·m; a 1.750 rpm 0;
## potência máxima em ω₀/2: τmáx·ω₀/4 = 183,2596 W.

const W0: float = 183.259571 # rad/s

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_caderno()
	_fora_da_faixa()
	_motor_do_jogo()
	_invalidos()
	return _erros


func _caderno() -> void:
	_perto(CurvaMotor.torque(0.0, W0, 4.0), 4.0, "parado dá τmáx")
	_perto(CurvaMotor.torque(W0 * 0.5, W0, 4.0), 2.0, "meia rotação dá metade do torque")
	_perto(CurvaMotor.torque(W0 * 0.25, W0, 4.0), 3.0, "um quarto da rotação dá 3 N·m")
	_confere(CurvaMotor.torque(W0, W0, 4.0) == 0.0, "em ω₀ o torque é zero")
	_perto(CurvaMotor.torque(10.0, 100.0, 50.0), 45.0, "10 de 100 rad/s, 50 N·m")
	var maior: float = 0.0
	var onde: float = 0.0
	for i: int in range(101):
		var w: float = W0 * i / 100.0
		var p: float = CurvaMotor.torque(w, W0, 4.0) * w
		if p > maior:
			maior = p
			onde = w
	_perto(maior, 183.259571, "potência máxima τmáx·ω₀/4")
	_perto(onde, W0 * 0.5, "potência máxima em ω₀/2")


func _fora_da_faixa() -> void:
	_perto(CurvaMotor.torque(W0 * 1.5, W0, 4.0), -2.0, "acima de ω₀ o motor freia")
	_perto(CurvaMotor.torque(W0 * 2.0, W0, 4.0), -4.0, "no dobro de ω₀ freia com τmáx")
	_perto(CurvaMotor.torque(-W0 * 0.5, W0, 4.0), 6.0, "girado ao contrário passa de τmáx")
	_confere(CurvaMotor.torque(50.0, W0, 0.0) == 0.0, "motor com τmáx = 0 não faz torque")


func _motor_do_jogo() -> void:
	var m: PecaMotor = ListaPecas.criar_por_tipo("motor") as PecaMotor
	_confere(m != null, "criar_por_tipo(\"motor\") dá um motor")
	if m == null:
		return
	_perto(CurvaMotor.torque(0.0, m.velocidade_alvo, m.torque_maximo), 4.0, "motor novo parado")
	_perto(CurvaMotor.torque(875.0 * Unidades.RPM, m.velocidade_alvo, m.torque_maximo), 2.0, "motor novo a 875 rpm")
	m.free()


func _invalidos() -> void:
	_confere(is_nan(CurvaMotor.torque(0.0, 0.0, 4.0)) and is_nan(CurvaMotor.torque(1.0, 0.0, 4.0)), "ω₀ = 0 dá NaN")
	_confere(is_nan(CurvaMotor.torque(1.0, -W0, 4.0)), "ω₀ negativo dá NaN")
	_confere(is_nan(CurvaMotor.torque(1.0, W0, -4.0)), "τmáx negativo dá NaN")
	_confere(is_nan(CurvaMotor.torque(NAN, W0, 4.0)) and is_nan(CurvaMotor.torque(INF, W0, 4.0)), "ω não finito dá NaN")
	_confere(is_nan(CurvaMotor.torque(1.0, INF, 4.0)) and is_nan(CurvaMotor.torque(1.0, NAN, 4.0)), "ω₀ não finito dá NaN")
	_confere(is_nan(CurvaMotor.torque(1.0, W0, INF)) and is_nan(CurvaMotor.torque(1.0, W0, NAN)), "τmáx não finito dá NaN")


func _perto(v: float, esperado: float, o_que: String) -> void:
	_confere(absf(v - esperado) <= absf(esperado) * 0.001, "%s: %f (esperado %f)" % [o_que, v, esperado])


func _confere(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)
