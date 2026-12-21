extends RefCounted
## Check da 2.3-2: atrito viscoso implícito do `IntegradorRotacional` (torque de atrito = −b·ω), passo de 1/240 s.
## Fórmula: J·(ω' − ω)/dt = τ − b·ω'  ⇒  ω' = (J·ω + τ·dt)/(J + b·dt);  θ' = θ + ω'·dt.
## Contas de caderno (SI): J = 0,5 kg·m², b = 0,1 N·m·s/rad, k = b/J = 0,2 /s (constante de tempo J/b = 5 s).
## Sem torque, ω0 = 40 rad/s: ω(t) = ω0·e^(−k·t) = 32,749 em 1 s, 14,715 em 5 s, 5,413 em 10 s. O passo implícito
## dá ω0·(1 + k·dt)^(−n), 0,08% acima em 10 s. Com τ = 0,4 N·m a velocidade final é τ/b = 4 rad/s (exata).
## Passo grande: J = 0,001 e b = 100 dão b·dt/J = 417; o explícito multiplicaria ω por −416 a cada passo.

const DT: float = RelogioSim.PASSO
const J: float = 0.5
const B: float = 0.1
const K: float = B / J # 0,2 /s

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_padrao_sem_atrito()
	_queda_exponencial()
	_angulo_da_queda()
	_torque_com_atrito()
	_passo_grande()
	_determinismo()
	_invalidos()
	return _erros


func _padrao_sem_atrito() -> void:
	_confere(IntegradorRotacional.new().b == 0.0, "b começa em 0 (sem atrito)")
	var c: IntegradorRotacional = _novo(J, 2.0, 0.0)
	_andar(c, 240)
	_perto(c.omega, 4.0, 1.0e-9, "b = 0: ω = τ·t/J em 1 s")


func _queda_exponencial() -> void:
	var c: IntegradorRotacional = _novo(J, 0.0, B)
	c.omega = 40.0
	var anterior: float = c.omega
	var passos: int = 0
	var so_cai: bool = true
	for t: int in [1, 5, 10]:
		while passos < t * 240:
			c.passo(DT)
			passos += 1
			so_cai = so_cai and c.omega > 0.0 and c.omega < anterior
			anterior = c.omega
		_perto(c.omega, 40.0 * pow(1.0 + K * DT, -float(passos)), 1.0e-9, "ω do passo implícito em %d s" % t)
		_perto(c.omega, 40.0 * exp(-K * t), 0.001, "ω0·e^(−b·t/J) em %d s" % t)
	_confere(so_cai, "o atrito só diminui ω, sem trocar de sinal")


## θ = soma de ω_k·dt, com ω_k = ω0·q^k e q = 1/(1 + k·dt): ω0·dt·q·(1 − q^n)/(1 − q).
## Contínuo: θ = ω0/k·(1 − e^(−k·t)).
func _angulo_da_queda() -> void:
	var c: IntegradorRotacional = _novo(J, 0.0, B)
	c.omega = 40.0
	_andar(c, 2400)
	var q: float = 1.0 / (1.0 + K * DT)
	_perto(c.angulo, 40.0 * DT * q * (1.0 - pow(q, 2400.0)) / (1.0 - q), 1.0e-9, "θ do passo implícito em 10 s")
	_perto(c.angulo, 40.0 / K * (1.0 - exp(-K * 10.0)), 0.002, "θ = ω0/k·(1 − e^(−k·t)) em 10 s")


## τ = 0,4 N·m e b = 0,1: ω(t) = (τ/b)·(1 − e^(−k·t)), velocidade final τ/b = 4 rad/s.
func _torque_com_atrito() -> void:
	var c: IntegradorRotacional = _novo(J, 0.4, B)
	_andar(c, 1200)
	_perto(c.omega, 4.0 * (1.0 - exp(-K * 5.0)), 0.001, "ω = (τ/b)·(1 − e^(−k·t)) em 5 s")
	_perto(c.omega, 4.0 * (1.0 - pow(1.0 + K * DT, -1200.0)), 1.0e-9, "ω do passo implícito com torque em 5 s")
	_andar(c, 46800) # 200 s: e^(−40) já sumiu
	_perto(c.omega, 4.0, 1.0e-9, "velocidade final τ/b")
	var f: IntegradorRotacional = _novo(J, 0.4, B)
	f.omega = 4.0
	_andar(f, 240)
	_perto(f.omega, 4.0, 1.0e-12, "em τ/b o atrito cancela o torque")
	var r: IntegradorRotacional = _novo(J, -0.4, B)
	_andar(r, 48000) # 200 s
	_perto(r.omega, -4.0, 1.0e-9, "torque negativo: velocidade final −τ/b")


func _passo_grande() -> void:
	var c: IntegradorRotacional = _novo(0.001, 0.0, 100.0)
	c.omega = 40.0
	c.passo(DT)
	_perto(c.omega, 40.0 / (1.0 + 100.0 * DT / 0.001), 1.0e-12, "um passo com b·dt/J = 417: ω/(1 + b·dt/J)")
	var anterior: float = c.omega
	var bom: bool = true
	for i in 50:
		c.passo(DT)
		bom = bom and is_finite(c.omega) and c.omega >= 0.0 and c.omega <= anterior
		anterior = c.omega
	_confere(bom, "passo grande: ω só diminui, sem trocar de sinal nem explodir")


func _determinismo() -> void:
	var primeiro: IntegradorRotacional = _novo(0.187273, 0.0, 0.03)
	var segundo: IntegradorRotacional = _novo(0.187273, 0.0, 0.03)
	for i in 2400:
		for c: IntegradorRotacional in [primeiro, segundo]:
			c.torque = 3.0 - 0.02 * c.omega
			c.passo(DT)
	_confere(is_finite(primeiro.omega) and primeiro.omega == segundo.omega and primeiro.angulo == segundo.angulo, "mesma entrada, mesmo resultado, com atrito")


func _invalidos() -> void:
	for ruim: float in [-1.0, -DT, NAN, INF, -INF]:
		_deu_nan(_um_passo(J, 2.0, ruim, DT), "b = %s" % ruim)
	_deu_nan(_um_passo(0.0, 2.0, B, DT), "J = 0 com b > 0")
	_deu_nan(_um_passo(J, NAN, B, DT), "τ = NaN com b > 0")
	_deu_nan(_um_passo(J, 2.0, B, 0.0), "dt = 0 com b > 0")
	var c: IntegradorRotacional = _um_passo(J, 2.0, B, DT)
	_confere(is_finite(c.omega) and is_finite(c.angulo), "entrada boa com b > 0 não dá NaN")


func _novo(j: float, torque: float, b: float) -> IntegradorRotacional:
	var c := IntegradorRotacional.new()
	c.j = j
	c.torque = torque
	c.b = b
	return c


func _um_passo(j: float, torque: float, b: float, dt: float) -> IntegradorRotacional:
	var c: IntegradorRotacional = _novo(j, torque, b)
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
