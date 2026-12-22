extends RefCounted
## Check da 2.4-3, sem janela: o motor no integrador. Contas de caderno (SI), dt = 1/240 s.
## Sem atrito: ω(t) = ω₀·(1 − e^(−t·τmáx/(ω₀·J))). Motor novo: ω₀ = 1.750 rpm = 183,26 rad/s e τmáx = 4 N·m.
## Volante padrão J ≈ 0,18727 kg·m²: constante de tempo ω₀·J/τmáx ≈ 8,58 s.

var _erros: Array = []
var _lista: ListaPecas
var _relogio: RelogioSim
var _sim: SimRotacao
var _motor: PecaMotor
var _eixo: PecaEixo
var _vol: PecaVolante


func rodar() -> Array:
	_erros = []
	_volante_no_motor()
	_eixo_com_volante()
	_liga_e_desliga()
	_sentido_e_torque_externo()
	_sai_do_motor()
	_dado_ligado()
	_caixa_do_painel()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _perto(v: float, esperado: float, tolerancia_relativa: float, texto: String) -> void:
	if not (absf(v - esperado) <= absf(esperado) * tolerancia_relativa):
		_erros.append("%s: veio %.9f, esperado %.9f" % [texto, v, esperado])


## Motor com um volante na saída, ou (se `com_eixo`) um eixo na saída com o volante nele.
func _montar(com_eixo: bool) -> void:
	_lista = ListaPecas.new()
	_relogio = RelogioSim.new()
	_motor = PecaMotor.new()
	_motor.position = Vector3(1.0, 0.5, 0.2)
	_lista.adicionar(_motor)
	_vol = PecaVolante.new()
	_vol.position = EncaixeMotor.saida(_motor)
	_lista.adicionar(_vol)
	_eixo = null
	if com_eixo:
		_eixo = PecaEixo.new()
		_eixo.position = EncaixeMotor.saida(_motor) + Vector3(0.0, 0.0, 0.2)
		_lista.adicionar(_eixo)
		EncaixeMotor.encaixar(_lista, _eixo)
		_vol.position = _eixo.position
		EncaixeVolante.encaixar(_lista, _vol)
	else:
		EncaixeMotor.encaixar(_lista, _vol)
	_sim = SimRotacao.new(_lista, _relogio)


func _andar(segundos: float) -> void:
	_relogio.iniciar()
	for i in roundi(segundos * 60.0):
		_relogio.avancar(1.0 / 60.0)


func _analitico(t: float, j: float) -> float:
	var w0: float = _motor.velocidade_alvo
	return w0 * (1.0 - exp(-t * _motor.torque_maximo / (w0 * j)))


func _volante_no_motor() -> void:
	_montar(false)
	_confere(_vol.preso_a == _motor.id, "montagem: volante no motor")
	var j: float = Inercia.disco(_vol.massa(), _vol.raio)
	_andar(1.0)
	var c: IntegradorRotacional = _sim.integrador(_vol)
	_perto(c.omega, _analitico(1.0, j), 1.0e-3, "volante: ω em 1 s")
	_perto(_vol.angulo_sim, fposmod(c.angulo, TAU), 1.0e-5, "volante gira o desenho")
	_confere(c.angulo > 1.0 and c.torque == 0.0, "o torque do motor não fica guardado")
	_andar(8.0)
	_perto(c.omega, _analitico(9.0, j), 1.0e-3, "volante: ω em 9 s")
	_andar(111.0)
	_perto(c.omega, _motor.velocidade_alvo, 1.0e-5, "volante: chega à rpm alvo")
	_confere(c.omega <= _motor.velocidade_alvo and _relogio.aviso == "", "não passa da rpm alvo, sem aviso")
	_lista.free()


func _eixo_com_volante() -> void:
	_montar(true)
	_confere(_eixo.preso_a == _motor.id and _vol.preso_a == _eixo.id, "montagem: motor, eixo, volante")
	var j: float = EncaixeVolante.j_conjunto(_lista, _eixo)
	_andar(5.0)
	_perto(_sim.integrador(_eixo).omega, _analitico(5.0, j), 1.0e-3, "conjunto: ω em 5 s")
	_confere(_sim.quantidade() == 1, "o volante do eixo não tem giro próprio")
	_confere(_vol.angulo_sim == _eixo.angulo_sim and _eixo.angulo_sim != 0.0, "volante gira com o eixo")
	_lista.free()


func _liga_e_desliga() -> void:
	_montar(false)
	_motor.ligado = false
	_andar(1.0)
	_confere(_sim.integrador(_vol).omega == 0.0 and _vol.angulo_sim == 0.0, "desligado: parado")
	_motor.ligado = true
	_andar(1.0)
	var w: float = _sim.integrador(_vol).omega
	_confere(w > 1.0, "ligado no meio: acelera")
	_motor.ligado = false
	_andar(2.0)
	_perto(_sim.integrador(_vol).omega, w, 1.0e-12, "desligado sem atrito: segue girando")
	_motor.ligado = true
	_motor.definir_torque_maximo(0.0)
	_andar(1.0)
	_perto(_sim.integrador(_vol).omega, w, 1.0e-12, "torque 0: não empurra nem freia")
	_motor.definir_torque_maximo(4.0)
	_motor.definir_velocidade_alvo(w * 0.5)
	_andar(120.0)
	_perto(_sim.integrador(_vol).omega, w * 0.5, 1.0e-5, "acima da rpm alvo: freia até ela")
	_lista.free()


func _sentido_e_torque_externo() -> void:
	_montar(true)
	_eixo.basis = Basis(Vector3.RIGHT, PI)
	var c: IntegradorRotacional = _sim.integrador(_eixo)
	_andar(1.0)
	_perto(c.omega, -_analitico(1.0, EncaixeVolante.j_conjunto(_lista, _eixo)), 1.0e-3, "eixo virado: ω troca de sinal")
	_lista.free()
	_montar(false)
	c = _sim.integrador(_vol)
	c.torque = -4.0 # anula o torque parado
	_andar(1.0)
	_confere(absf(c.omega) < 1.0e-12 and c.torque == -4.0, "torque externo soma e é preservado (ω %f, τ %f)" % [c.omega, c.torque])
	_lista.free()


func _sai_do_motor() -> void:
	_montar(false)
	_andar(1.0)
	_confere(_sim.quantidade() == 1 and _vol.angulo_sim != 0.0, "girando no motor")
	LigacaoPecas.ligar(_lista, _vol.id, 0)
	_andar(0.1)
	_confere(_sim.quantidade() == 0 and _vol.angulo_sim == 0.0, "solto do motor: perde o giro")
	_lista.free()


func _dado_ligado() -> void:
	var lista := ListaPecas.new()
	var m := PecaMotor.new()
	lista.adicionar(m)
	_confere(m.ligado and m.dados().get("ligado") == true, "motor novo nasce ligado")
	m.ligado = false
	var d: Dictionary = m.dados()
	var n := PecaMotor.new()
	_confere(n.carregar(d) == "" and not n.ligado, "salva e abre desligado")
	d.erase("ligado")
	_confere(n.carregar(d) == "" and n.ligado, "projeto antigo, sem o campo: ligado")
	d["ligado"] = "não"
	_confere(n.carregar(d) != "" and n.ligado, "recusa texto e não muda")
	lista.free()
	n.free()


func _caixa_do_painel() -> void:
	var lista := ListaPecas.new()
	var motor := PecaMotor.new()
	lista.adicionar(motor)
	var selecao := Selecao.new(lista)
	var campos := CamposMotor.new(selecao)
	var avisos: Array = []
	campos.mudou.connect(func(campo: String) -> void: avisos.append(campo))
	campos.atualizar()
	_confere(not campos.visible, "sem motor selecionado, escondido")
	selecao.selecionar(motor)
	campos.atualizar()
	_confere(campos.visible and campos.caixa_ligado().button_pressed, "motor selecionado: marcada")
	campos.caixa_ligado().button_pressed = false
	_confere(not motor.ligado and avisos.size() == 1, "desmarcar desliga e avisa")
	motor.ligado = true
	campos.atualizar()
	_confere(campos.caixa_ligado().button_pressed and avisos.size() == 1, "mudança por fora atualiza sem avisar")
	selecao.limpar()
	campos.free()
	lista.free()
