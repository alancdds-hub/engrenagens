extends RefCounted
## Check da 2.5-1, sem janela: carga de torque constante contra o giro (`IntegradorRotacional.carga`).
## Contas de caderno (SI): J = 0,5 kg·m², ω0 = 10 rad/s e τc = 1 N·m: α = −2 rad/s², para em 5 s, depois de
## 25 rad (J·ω0²/2 = τc·θ = 25 J). No jogo: o motor novo com carga gira a ω0·(1 − τc/τmáx).

const DT: float = RelogioSim.PASSO

var _erros: Array = []
var _lista: ListaPecas
var _relogio: RelogioSim
var _sim: SimRotacao


func rodar() -> Array:
	_erros = []
	_para_e_fica()
	_parado_e_torque()
	_com_atrito()
	_passo_grande_e_entradas()
	_motor_contra_carga()
	_eixo_no_mancal()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _perto(v: float, esperado: float, tolerancia_relativa: float, texto: String) -> void:
	if not (absf(v - esperado) <= absf(esperado) * tolerancia_relativa):
		_erros.append("%s: veio %.9f, esperado %.9f" % [texto, v, esperado])


func _corpo(omega: float, torque: float, carga: float, b: float = 0.0, j: float = 0.5) -> IntegradorRotacional:
	var c := IntegradorRotacional.new()
	c.j = j
	c.b = b
	c.carga = carga
	c.torque = torque
	c.omega = omega
	return c


func _andar(c: IntegradorRotacional, passos: int) -> void:
	for i in passos:
		c.passo(DT)


func _para_e_fica() -> void:
	for s: float in [1.0, -1.0]:
		var c := _corpo(10.0 * s, 0.0, 1.0)
		var antes: float = c.omega
		var so_perde: bool = true
		for i in 2400: # 10 s
			c.passo(DT)
			so_perde = so_perde and c.omega * s >= 0.0 and absf(c.omega) <= absf(antes)
			antes = c.omega
			if i == 599:
				_perto(c.omega, 5.0 * s, 1.0e-6, "ω em 2,5 s")
			elif i == 1175:
				_perto(c.omega, 0.2 * s, 1.0e-6, "ω em 4,9 s")
			elif i == 1199:
				_confere(absf(c.omega) < 1.0e-9, "para em 5 s, veio %.12f" % c.omega)
		_confere(so_perde, "a carga só tira giro: não inverte nem aumenta (sentido %.0f)" % s)
		_confere(c.omega == 0.0, "para em ω = 0 exato, veio %.15f" % c.omega)
		_perto(c.angulo, 25.0 * s, 1.0e-3, "ângulo até parar (energia: τc·θ = J·ω0²/2)")
		var parado: float = c.angulo
		_andar(c, 2400)
		_confere(c.omega == 0.0 and c.angulo == parado, "parado não treme")


func _parado_e_torque() -> void:
	for t: float in [0.0, 0.8, -0.8, 1.0, -1.0]:
		var c := _corpo(0.0, t, 1.0)
		_andar(c, 2400)
		_confere(c.omega == 0.0 and c.angulo == 0.0, "parado com τ = %.1f e τc = 1 fica parado" % t)
	for s: float in [1.0, -1.0]:
		var c := _corpo(0.0, 3.0 * s, 1.0)
		_andar(c, 480) # 2 s a (3 − 1)/0,5 = 4 rad/s²
		_perto(c.omega, 8.0 * s, 1.0e-6, "torque maior que a carga")
	# Gira a +10 com τ = −3: freia a (3 + 1)/0,5 = 8 rad/s² até zero (1,25 s) e volta a 4 rad/s²
	var d := _corpo(10.0, -3.0, 1.0)
	_andar(d, 300)
	_confere(absf(d.omega) < 1.0e-9, "torque contra o giro zera em 1,25 s, veio %.12f" % d.omega)
	_andar(d, 240)
	_perto(d.omega, -4.0, 1.0e-3, "e depois gira ao contrário")


func _com_atrito() -> void:
	var c := _corpo(0.0, 3.0, 1.0, 0.2)
	_andar(c, 14400) # 60 s
	_perto(c.omega, 10.0, 1.0e-6, "velocidade final (τ − τc)/b")
	# Sem torque, b = 0,1 e τc = 0,5: ω(t) = 15·e^(−0,2·t) − 5; para em 5·ln 3 s, com 50 − 25·ln 3 rad
	c = _corpo(10.0, 0.0, 0.5, 0.1)
	var passos: int = 0
	while c.omega > 0.0 and passos < 4800:
		c.passo(DT)
		passos += 1
	_perto(passos * DT, 5.0 * log(3.0), 1.0e-3, "tempo até parar com atrito")
	_perto(c.angulo, 50.0 - 25.0 * log(3.0), 1.0e-3, "ângulo até parar com atrito")
	var outro := _corpo(10.0, 0.0, 0.5, 0.1)
	_andar(outro, passos)
	_confere(outro.omega == 0.0 and outro.angulo == c.angulo, "mesma montagem, mesmo resultado; ω = 0 exato")


func _passo_grande_e_entradas() -> void:
	for j: float in [1.0e-6, 0.5]:
		for b: float in [0.0, 1000.0]:
			var c := _corpo(100.0, 0.0, 1000.0, b, j)
			var minimo: float = 0.0
			for i in 60:
				c.passo(1.0 / 60.0)
				minimo = minf(minimo, c.omega)
			_confere(c.omega == 0.0 and minimo == 0.0, "J = %s, b = %s, dt 1/60: para sem passar de zero" % [j, b])
	for ruim: float in [-1.0, NAN, INF]:
		var c := _corpo(10.0, 0.0, ruim)
		c.passo(DT)
		_confere(is_nan(c.omega) and is_nan(c.angulo), "carga %s é recusada" % ruim)


func _nova_cena() -> void:
	_lista = ListaPecas.new()
	_relogio = RelogioSim.new()
	_relogio.iniciar()
	_sim = SimRotacao.new(_lista, _relogio)


func _no_relogio(segundos: float) -> void:
	for i in roundi(segundos * 60.0):
		_relogio.avancar(1.0 / 60.0)


func _motor_contra_carga() -> void:
	_nova_cena()
	var motor := PecaMotor.new()
	_lista.adicionar(motor)
	var vol := PecaVolante.new()
	vol.position = EncaixeMotor.saida(motor)
	_lista.adicionar(vol)
	EncaixeMotor.encaixar(_lista, vol)
	_confere(vol.preso_a == motor.id, "montagem: volante no motor")
	var j: float = Inercia.disco(vol.massa(), vol.raio)
	var w0: float = motor.velocidade_alvo
	var c: IntegradorRotacional = _sim.integrador(vol)
	c.carga = motor.torque_maximo
	_no_relogio(5.0)
	_confere(c.omega == 0.0 and c.angulo == 0.0 and vol.angulo_sim == 0.0, "carga igual ao motor parado: não sai")
	c.carga = motor.torque_maximo * 0.25
	_no_relogio(8.0)
	_perto(c.omega, 0.75 * w0 * (1.0 - exp(-8.0 * motor.torque_maximo / (w0 * j))), 1.0e-3, "motor com carga: 8 s")
	_no_relogio(112.0)
	_perto(c.omega, 0.75 * w0, 1.0e-5, "motor com carga: ω final ω0·(1 − τc/τmáx)")
	c.carga = motor.torque_maximo * 1.25
	_no_relogio(20.0) # para em (ω0·J/τmáx)·ln 4 ≈ 11,9 s
	_confere(c.omega == 0.0, "carga maior que o motor para o volante, veio %.12f" % c.omega)
	var desenho: float = vol.angulo_sim
	var teta: float = c.angulo
	_no_relogio(5.0)
	_confere(c.omega == 0.0 and c.angulo == teta and vol.angulo_sim == desenho, "travado com motor: não treme")
	c.carga = 0.0
	_no_relogio(5.0)
	var w: float = c.omega
	motor.ligado = false
	c.carga = j * w / 10.0 # para em 10 s
	_no_relogio(5.0)
	_perto(c.omega, w * 0.5, 1.0e-3, "motor desligado: metade do giro em metade do tempo")
	_no_relogio(6.0)
	_confere(c.omega == 0.0 and _relogio.aviso == "", "motor desligado: a carga para o volante, sem aviso")
	c.carga = -1.0
	c.omega = 1.0
	_no_relogio(0.1)
	_confere(_relogio.aviso != "" and not _relogio.rodando, "carga inválida no jogo: pausa e avisa")
	_lista.free()


func _eixo_no_mancal() -> void:
	_nova_cena()
	var mancal := PecaMancal.new()
	var eixo := PecaEixo.new()
	var vol := PecaVolante.new()
	_lista.adicionar(mancal)
	_lista.adicionar(eixo)
	_lista.adicionar(vol)
	LigacaoPecas.ligar(_lista, eixo.id, mancal.id)
	LigacaoPecas.ligar(_lista, vol.id, eixo.id)
	var j: float = EncaixeVolante.j_conjunto(_lista, eixo)
	var c: IntegradorRotacional = _sim.integrador(eixo)
	c.omega = 20.0
	c.carga = j * 4.0 # α = −4 rad/s² no conjunto: para em 5 s, com 50 rad
	_no_relogio(10.0)
	_confere(c.omega == 0.0, "conjunto eixo + volante para, veio %.12f" % c.omega)
	_perto(c.angulo, 50.0, 1.0e-3, "conjunto: ângulo até parar")
	_confere(vol.angulo_sim == eixo.angulo_sim and eixo.angulo_sim != 0.0, "volante parou junto do eixo")
	_lista.free()
