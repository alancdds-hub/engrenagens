extends RefCounted
## Check da 2.5-3, sem janela: carga e freio guardados na peça que gira e aplicados pela `SimRotacao`.
## Contas de caderno: parada com torque constante τ, ω = ω0 − τ·t/J; motor contra carga por rpm,
## ω = (τm − τc)/(τm/ω0 + k).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_dados()
	_parada()
	_motor()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _perto(v: float, esperado: float, texto: String) -> void:
	if not (absf(v - esperado) <= absf(esperado) * 1.0e-3):
		_erros.append("%s: veio %.9f, esperado %.9f" % [texto, v, esperado])


func _dados() -> void:
	var e := PecaEixo.new()
	e.id = 1
	e.nome = "E"
	_confere(e.definir("carga", 2.5) and e.definir("carga_k", 0.05) and e.definir("freio", 0.4), "definir aceita")
	for ruim: Array in [["carga", -1.0], ["carga", 1001.0], ["carga_k", NAN], ["freio", 1.01], ["freio", INF], ["massa_manual", 1.0]]:
		_confere(not e.definir(ruim[0], ruim[1]), "definir recusa %s" % [ruim])
	_confere(e.carga == 2.5 and e.carga_k == 0.05 and e.freio == 0.4, "recusa não muda nada")
	_perto(e.torque_de_carga(), 6.5, "carga + freio")
	var outro := PecaEixo.new()
	_confere(outro.carregar(e.dados()) == "" and outro.carga == 2.5 and outro.carga_k == 0.05 and outro.freio == 0.4, "salvar e abrir")
	var velho: Dictionary = e.dados()
	for campo: String in ["carga", "carga_k", "freio"]:
		velho.erase(campo)
	_confere(outro.carregar(velho) == "" and outro.carga == 0.0 and outro.carga_k == 0.0 and outro.freio == 0.0, "arquivo antigo abre com 0")
	var ruins: Dictionary = e.dados()
	ruins["freio"] = 2.0
	_confere(outro.carregar(ruins) != "" and outro.freio == 0.0, "arquivo com freio 2 é recusado")
	var v := PecaVolante.new()
	_confere(v is PecaGiratoria and v.risco.size() == 3 and v.raio == PecaVolante.RAIO_INICIAL, "volante gira e nasce igual")
	e.free()
	outro.free()
	v.free()


## [lista, relógio, simulação, eixo, volante preso no eixo]
func _montagem() -> Array:
	var lista := ListaPecas.new()
	var relogio := RelogioSim.new()
	var sim := SimRotacao.new(lista, relogio)
	var e := PecaEixo.new()
	lista.adicionar(e)
	var v := PecaVolante.new()
	lista.adicionar(v)
	LigacaoPecas.ligar(lista, v.id, e.id)
	return [lista, relogio, sim, e, v]


func _andar(relogio: RelogioSim, segundos: float) -> void:
	for i in roundi(segundos / RelogioSim.PASSO):
		relogio.subpasso.emit(RelogioSim.PASSO)


func _parada() -> void:
	var m: Array = _montagem()
	var e: PecaEixo = m[3]
	var v: PecaVolante = m[4]
	var c: IntegradorRotacional = m[2].integrador(e)
	var j: float = EncaixeVolante.j_conjunto(m[0], e)
	e.definir("freio", 0.3) # 3 N·m
	v.definir("carga", 2.0) # soma com o freio do eixo
	c.omega = 20.0
	_andar(m[1], 0.25)
	_perto(c.omega, 20.0 - 5.0 * 0.25 / j, "freio do eixo + carga do volante")
	_confere(c.carga == 0.0 and c.carga_k == 0.0, "a carga externa não é alterada")
	_andar(m[1], 2.0)
	_confere(c.omega == 0.0, "para em zero e não inverte (ω = %f)" % c.omega)
	c.omega = -20.0
	c.carga = 1.0 # externa, soma com as da peça
	_andar(m[1], 0.2)
	_perto(c.omega, -20.0 + 6.0 * 0.2 / j, "sentido contrário, com carga externa")
	m[0].free()


func _motor() -> void:
	var m: Array = _montagem()
	var e: PecaEixo = m[3]
	var motor := PecaMotor.new()
	m[0].adicionar(motor)
	LigacaoPecas.ligar(m[0], e.id, motor.id)
	e.definir("carga", 1.0)
	e.definir("carga_k", 0.02)
	_andar(m[1], 60.0)
	var queda: float = motor.torque_maximo / motor.velocidade_alvo
	_perto(m[2].integrador(e).omega, 3.0 / (queda + 0.02), "motor contra carga")
	e.definir("freio", 1.0) # 10 N·m > 4 N·m do motor
	_andar(m[1], 10.0)
	_confere(m[2].integrador(e).omega == 0.0, "freio a 100% para o motor")
	_confere(m[1].aviso == "", "sem aviso")
	m[0].free()
