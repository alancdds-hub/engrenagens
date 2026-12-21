extends RefCounted
## Check da 2.3-1: `IntegradorRotacional`, sem atrito, passo de 1/240 s. Contas de caderno (SI):
## J = 0,5 kg·m², τ = 2 N·m: α = 4 rad/s²; em 10 s, ω = τ·t/J = 40 rad/s e θ = α·t²/2 = 200 rad
## (o Euler semi-implícito dá α·dt²·n·(n+1)/2 = 200,083333 rad, 0,042% a mais).
## Peso de 1 kg a 25 cm do eixo (J = m·r²): τ = -m·g·r·sen θ, energia = J·ω²/2 + m·g·r·(1 - cos θ).

const DT: float = RelogioSim.PASSO
const N: int = 2400 # 10 s

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_torque_constante()
	_sem_torque_e_freando()
	_peso_fora_do_centro()
	_determinismo()
	_invalidos()
	return _erros


func _torque_constante() -> void:
	var c: IntegradorRotacional = _novo(0.5, 2.0)
	_confere(c.aceleracao() == 4.0, "α = τ/J = 4 rad/s²")
	_andar(c, 240)
	_perto(c.omega, 4.0, 0.001, "ω em 1 s")
	_andar(c, N - 240)
	_perto(c.omega, 40.0, 0.001, "ω = τ·t/J em 10 s")
	_perto(c.angulo, 200.0, 0.001, "θ = α·t²/2 em 10 s")
	_perto(c.angulo, 200.0833333333, 1.0e-9, "θ do Euler semi-implícito")
	_perto(0.5 * c.j * c.omega * c.omega, c.torque * c.angulo, 0.001, "energia = trabalho τ·θ")


func _sem_torque_e_freando() -> void:
	var c: IntegradorRotacional = _novo(0.5, 0.0)
	c.omega = 40.0
	_andar(c, N)
	_confere(c.omega == 40.0, "sem torque, ω não muda")
	_perto(c.angulo, 400.0, 1.0e-9, "sem torque, θ = ω·t")
	c.torque = -2.0
	_andar(c, N)
	_perto(c.omega, 0.0, 1.0e-9, "torque contrário para o giro em 10 s")
	_andar(c, N)
	_perto(c.omega, -40.0, 0.001, "sem freio, o torque contrário inverte o giro")


func _peso_fora_do_centro() -> void:
	var mgr: float = 1.0 * 9.80665 * 0.25
	var c: IntegradorRotacional = _novo(1.0 * 0.25 * 0.25, 0.0)
	c.angulo = 1.0
	var e0: float = mgr * (1.0 - cos(1.0))
	var pior: float = 0.0
	for i in N:
		c.torque = -mgr * sin(c.angulo)
		c.passo(DT)
		var e: float = 0.5 * c.j * c.omega * c.omega + mgr * (1.0 - cos(c.angulo))
		pior = maxf(pior, absf(e - e0) / e0)
	_confere(is_finite(c.omega) and pior < 0.02, "peso fora do centro: energia não cresce (pior desvio %.4f)" % pior)


func _determinismo() -> void:
	var a: IntegradorRotacional = _novo(0.187273, 0.0)
	var b: IntegradorRotacional = _novo(0.187273, 0.0)
	for i in N:
		for c: IntegradorRotacional in [a, b]:
			c.torque = 3.0 - 0.02 * c.omega
			c.passo(DT)
	_confere(is_finite(a.omega) and a.omega == b.omega and a.angulo == b.angulo, "mesma entrada, mesmo resultado")


func _invalidos() -> void:
	var vazio := IntegradorRotacional.new()
	vazio.passo(DT)
	_deu_nan(vazio, "recém-criado (J = 0)")
	for ruim: float in [0.0, -1.0, NAN, INF]:
		_deu_nan(_um_passo(ruim, 2.0, DT), "J = %s" % ruim)
	for ruim: float in [NAN, INF, -INF]:
		_deu_nan(_um_passo(0.5, ruim, DT), "τ = %s" % ruim)
	for ruim: float in [0.0, -DT, NAN, INF]:
		_deu_nan(_um_passo(0.5, 2.0, ruim), "dt = %s" % ruim)
	var r := RelogioSim.new()
	r.iniciar()
	_confere(not r.verificar(vazio.omega, "ω") and not r.rodando and r.aviso != "", "o relógio pausa com o NaN")


func _novo(j: float, torque: float) -> IntegradorRotacional:
	var c := IntegradorRotacional.new()
	c.j = j
	c.torque = torque
	return c


func _um_passo(j: float, torque: float, dt: float) -> IntegradorRotacional:
	var c: IntegradorRotacional = _novo(j, torque)
	c.passo(dt)
	return c


func _andar(c: IntegradorRotacional, passos: int) -> void:
	for i in passos:
		c.passo(DT)


func _deu_nan(c: IntegradorRotacional, nome: String) -> void:
	_confere(is_nan(c.omega) and is_nan(c.angulo), "%s deveria dar NaN (ω = %s, θ = %s)" % [nome, c.omega, c.angulo])


## Tolerância relativa (absoluta quando o esperado é menor que 1).
func _perto(valor: float, esperado: float, tol: float, nome: String) -> void:
	var ok: bool = is_finite(valor) and absf(valor - esperado) <= tol * maxf(absf(esperado), 1.0)
	_confere(ok, "%s: esperado %.10f, deu %.10f" % [nome, esperado, valor])


func _confere(ok: bool, nome: String) -> void:
	if not ok:
		_erros.append(nome)
