extends RefCounted
## Check da 2.7-1, sem janela: `SimRotacao.omega` (só lê) e o `Tacometro`. rpm = |ω|·60/(2π).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_contas()
	_leitura()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _contas() -> void:
	for caso in [[0.0, "0 rpm"], [42.0, "42 rpm"], [42.5, "42,5 rpm"], [99.96, "100 rpm"], [1750.0, "1.750 rpm"]]:
		_confere(Tacometro.formatar_rpm(caso[0]) == caso[1], "rpm %s: veio %s" % [caso[0], Tacometro.formatar_rpm(caso[0])])
	for caso in [[0.0, 3000.0], [3000.4, 3000.0], [3001.0, 6000.0], [12001.0, 24000.0], [NAN, 3000.0], [INF, 3000.0]]:
		_confere(Tacometro.fundo_de_escala(caso[0]) == caso[1], "escala de %s: veio %s" % [caso[0], Tacometro.fundo_de_escala(caso[0])])
	for caso in [[0.0, Vector2.LEFT], [750.0, Vector2(-1, -1).normalized()], [1500.0, Vector2.UP], [3000.0, Vector2.RIGHT], [4000.0, Vector2.RIGHT]]:
		_confere(Tacometro.direcao(caso[0], 3000.0).distance_to(caso[1]) < 1.0e-5, "ponteiro em %s: %s" % [caso[0], Tacometro.direcao(caso[0], 3000.0)])


func _leitura() -> void:
	var lista := ListaPecas.new()
	var sim := SimRotacao.new(lista, RelogioSim.new())
	var eixo := PecaEixo.new()
	var vol := PecaVolante.new()
	var solto := PecaVolante.new()
	var no_motor := PecaVolante.new()
	var mancal := PecaMancal.new()
	var motor := PecaMotor.new()
	for p: Peca in [eixo, vol, solto, no_motor, mancal, motor]:
		lista.adicionar(p)
	vol.preso_a = eixo.id
	no_motor.preso_a = motor.id
	for p: Peca in [null, mancal, motor, solto]:
		_confere(is_nan(sim.omega(p)), "sem giro deve dar NaN: %s" % p)
	_confere(sim.omega(eixo) == 0.0 and sim.omega(vol) == 0.0 and sim.omega(no_motor) == 0.0, "parado: 0")
	_confere(sim.quantidade() == 0, "ler não cria estado")
	sim.integrador(eixo).omega = -10.0 * TAU # −600 rpm
	sim.integrador(no_motor).omega = 5.0
	_confere(sim.omega(eixo) == -10.0 * TAU and sim.omega(vol) == -10.0 * TAU, "eixo e volante do eixo")
	_confere(sim.omega(no_motor) == 5.0, "volante no motor")

	var selecao := Selecao.new(lista)
	var medidor := Tacometro.new(selecao, sim)
	medidor.atualizar()
	_confere(not medidor.visible, "sem seleção: escondido")
	selecao.selecionar(eixo)
	medidor.atualizar()
	_confere(medidor.visible and medidor.texto() == "600 rpm", "ω negativo: %s" % medidor.texto())
	selecao.selecionar(mancal)
	medidor.atualizar()
	_confere(not medidor.visible, "mancal: escondido")
	medidor.free()
	lista.free()
