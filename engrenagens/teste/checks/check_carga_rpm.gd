extends RefCounted
## Check da 2.5-2, sem janela: carga proporcional à rpm (`IntegradorRotacional.carga_k`, torque = −k·ω).
## Contas de caderno (SI): J = 2 kg·m² e k = 0,4 N·m·s/rad: constante de tempo J/k = 5 s. Com torque τ a
## velocidade final é τ/k. No jogo: o motor gira a τmáx/(τmáx/ω₀ + k).

const DT: float = RelogioSim.PASSO

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_sem_torque()
	_com_torque()
	_passo_grande_e_entradas()
	_motor_contra_carga()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _perto(v: float, esperado: float, tolerancia_relativa: float, texto: String) -> void:
	if not (absf(v - esperado) <= absf(esperado) * tolerancia_relativa):
		_erros.append("%s: veio %.9f, esperado %.9f" % [texto, v, esperado])


func _corpo(omega: float, torque: float, k: float, b: float = 0.0, carga: float = 0.0) -> IntegradorRotacional:
	var c := IntegradorRotacional.new()
	c.j = 2.0
	c.omega = omega
	c.torque = torque
	c.carga_k = k
	c.b = b
	c.carga = carga
	return c


func _andar(c: IntegradorRotacional, segundos: float) -> void:
	for i in roundi(segundos / DT):
		c.passo(DT)


func _sem_torque() -> void:
	var c := _corpo(10.0, 0.0, 0.4)
	_andar(c, 10.0)
	_perto(c.omega, 10.0 * exp(-2.0), 1.0e-3, "sem torque: ω em 10 s")
	_perto(c.angulo, 50.0 * (1.0 - exp(-2.0)), 2.0e-3, "sem torque: ângulo em 10 s")
	_confere(c.b == 0.0 and c.carga_k == 0.4, "o passo não mexe em b nem em k")
	var parado := _corpo(0.0, 0.0, 0.4)
	_andar(parado, 1.0)
	_confere(parado.omega == 0.0 and parado.angulo == 0.0, "parado continua parado")


func _com_torque() -> void:
	var c := _corpo(0.0, 3.0, 0.4)
	_andar(c, 120.0)
	_perto(c.omega, 7.5, 1.0e-6, "torque constante: τ/k")
	c = _corpo(0.0, -3.0, 0.4)
	_andar(c, 120.0)
	_perto(c.omega, -7.5, 1.0e-6, "sentido contrário: τ/k")
	c = _corpo(0.0, 3.0, 0.4, 0.1)
	_andar(c, 120.0)
	_perto(c.omega, 6.0, 1.0e-6, "com atrito: τ/(b + k)")
	c = _corpo(0.0, 3.0, 0.4, 0.1, 1.0)
	_andar(c, 120.0)
	_perto(c.omega, 4.0, 1.0e-6, "com atrito e carga constante: (τ − τc)/(b + k)")
	# Um passo, com as duas cargas: ω' = (J·ω + τ·dt − τc·dt)/(J + (b + k)·dt).
	c = _corpo(10.0, 3.0, 40.0, 10.0, 1.0)
	c.passo(0.1)
	_perto(c.omega, (20.0 + 0.3 - 0.1) / 7.0, 1.0e-9, "um passo com tudo junto")
	# k = 0 não muda nada, e a mesma montagem dá o mesmo resultado.
	var um := _corpo(1.0, 3.0, 0.0, 0.1)
	var outro := _corpo(1.0, 3.0, 0.1, 0.0)
	_andar(um, 2.0)
	_andar(outro, 2.0)
	_confere(um.omega == outro.omega and um.angulo == outro.angulo, "k faz o mesmo que um b igual")


func _passo_grande_e_entradas() -> void:
	var c := _corpo(10.0, 0.0, 1.0e9)
	c.passo(DT)
	_confere(c.omega >= 0.0 and c.omega < 1.0e-4, "k enorme não inverte o giro")
	for k: float in [-0.1, NAN, INF]:
		c = _corpo(10.0, 0.0, k)
		c.passo(DT)
		_confere(is_nan(c.omega) and is_nan(c.angulo), "k inválido (%s) dá NAN" % k)


func _motor_contra_carga() -> void:
	var lista := ListaPecas.new()
	var relogio := RelogioSim.new()
	var motor := PecaMotor.new()
	lista.adicionar(motor)
	var vol := PecaVolante.new()
	vol.position = EncaixeMotor.saida(motor)
	lista.adicionar(vol)
	EncaixeMotor.encaixar(lista, vol)
	_confere(vol.preso_a == motor.id, "montagem: volante no motor")
	var sim := SimRotacao.new(lista, relogio)
	var k: float = 0.02
	sim.integrador(vol).carga_k = k
	relogio.iniciar()
	for i in 120 * 60:
		relogio.avancar(1.0 / 60.0)
	var c: IntegradorRotacional = sim.integrador(vol)
	var esperado: float = motor.torque_maximo / (motor.torque_maximo / motor.velocidade_alvo + k)
	_perto(c.omega, esperado, 1.0e-5, "motor contra a carga: τmáx/(τmáx/ω₀ + k)")
	_confere(c.carga_k == k and c.b == motor.torque_maximo / motor.velocidade_alvo, "k fica fora de b")
	lista.free()
