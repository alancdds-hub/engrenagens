extends RefCounted
## Check da 2.3-4: estabilidade do `IntegradorRotacional` com J pequeno, b grande e dt = 1/60 e 1/240 s.
## Regra: a energia ½·J·ω² nunca cresce sozinha. Grade: J de 1e-12 a 1.000 kg·m², b de 0 a 1e6 N·m·s/rad
## (o painel vai até 1.000); b·dt/J chega a 1e16 (o atrito explícito explodiria acima de 2).
## 1) Sem torque: |ω| e a energia não crescem, ω não troca de sinal (b ≥ 0), tudo finito.
## 2) Torque constante e b > 0: com ωf = τ/b e q = J/(J + b·dt), o passo é ω' − ωf = q·(ω − ωf), q em (0, 1]:
##    aproxima sem passar do alvo; n passos dão ωf + qⁿ·(ω0 − ωf) (conta fechada, conferida na grade toda).
## 3) Torque que troca de sinal a cada passo (pior caso de alta frequência): |ω| ≤ τ·dt/J (b = 0) ou ≤ τ/b.
## 4) Torque que depende do ângulo: o passo é Euler semi-implícito, só estável com ωn·dt < 2 (medido: 1,983 fica
##    limitado, 2,017 explode). Mola J·θ'' = −k·θ parada em θ0: E/E0 fica entre 1/(1 + x/2) e 1/(1 − x/2), com
##    x = ωn·dt, e o pico de energia não sobe com o tempo. Pêndulo: mesma faixa (folga de 1%), sem deriva.
## 5) b = 0 e τ = 0: ω não deriva em 2 minutos. 6) Erro de ordem 1 na queda (0,33% a 1/60, 0,083% a 1/240). 7) Determinismo.

const DTS: Array = [1.0 / 60.0, 1.0 / 240.0]
const J_LISTA: Array = [1.0e-12, 1.0e-9, 1.0e-7, 1.0e-4, 0.01, 1.0, 1000.0] # kg·m²
const B_LISTA: Array = [0.0, 1.0e-6, 1.0e-3, 0.1, 10.0, 1000.0, 1.0e6] # N·m·s/rad
const TOL: float = 1.0e-12 # folga de arredondamento por passo
const MAX_ERROS: int = 30

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_livre_na_grade()
	_torque_constante_na_grade()
	_torque_alternado()
	_mola()
	_pendulo()
	_sem_atrito_sem_deriva()
	_ordem_um()
	_determinismo()
	return _erros


## 1) Sem torque, ω0 = ±40 rad/s, 5 s simulados.
func _livre_na_grade() -> void:
	for dt: float in DTS:
		for j: float in J_LISTA:
			for b: float in B_LISTA:
				for sinal: float in [1.0, -1.0]:
					var por_que: String = _corrida_livre(j, b, dt, sinal)
					if por_que != "":
						_falha("livre J=%s b=%s dt=1/%d ω0=%s: %s" % [j, b, roundi(1.0 / dt), 40.0 * sinal, por_que])


func _corrida_livre(j: float, b: float, dt: float, sinal: float) -> String:
	var c: IntegradorRotacional = _novo(j, 0.0, b)
	c.omega = 40.0 * sinal
	for i in roundi(5.0 / dt):
		var w: float = c.omega
		c.passo(dt)
		var por_que: String = ""
		if not is_finite(c.omega) or not is_finite(c.angulo):
			por_que = "ω ou θ não finito"
		elif absf(c.omega) > absf(w) * (1.0 + TOL):
			por_que = "|ω| subiu de %s para %s" % [w, c.omega]
		elif c.omega * sinal < 0.0:
			por_que = "ω trocou de sinal (%s)" % c.omega
		elif 0.5 * j * c.omega * c.omega > 0.5 * j * w * w * (1.0 + TOL):
			por_que = "a energia subiu"
		if por_que != "":
			return "passo %d: %s" % [i, por_que]
	return ""


## 2) τ = ωf·b, com ωf = ±10 rad/s. Parte de 0 e de 3·ωf (acima do alvo).
func _torque_constante_na_grade() -> void:
	for dt: float in DTS:
		for j: float in J_LISTA:
			for b: float in B_LISTA:
				if b == 0.0:
					continue
				for alvo: float in [10.0, -10.0]:
					for inicio: float in [0.0, 3.0 * alvo]:
						var por_que: String = _corrida_torque(j, b, dt, alvo, inicio)
						if por_que != "":
							_falha("torque J=%s b=%s dt=1/%d alvo=%s ω0=%s: %s" % [j, b, roundi(1.0 / dt), alvo, inicio, por_que])


func _corrida_torque(j: float, b: float, dt: float, alvo: float, inicio: float) -> String:
	var n: int = roundi(5.0 / dt)
	var c: IntegradorRotacional = _novo(j, alvo * b, b)
	c.omega = inicio
	var folga: float = 1.0e-9 * absf(alvo)
	var lado: float = signf(inicio - alvo) # de que lado do alvo ω começa
	for i in n:
		var antes: float = absf(c.omega - alvo)
		c.passo(dt)
		if not is_finite(c.omega):
			return "ω não finito no passo %d" % i
		if absf(c.omega - alvo) > antes + folga:
			return "ω se afastou do alvo no passo %d (%s)" % [i, c.omega]
		if (c.omega - alvo) * lado < -folga:
			return "ω passou do alvo no passo %d (%s)" % [i, c.omega]
	var q: float = j / (j + b * dt)
	var esperado: float = alvo + pow(q, float(n)) * (inicio - alvo)
	if absf(c.omega - esperado) > 1.0e-9 * (absf(alvo) + absf(inicio)):
		return "ω = %s, a conta fechada dá %s" % [c.omega, esperado]
	return ""


## 3) τ = ±0,25 N·m trocando a cada passo, 5 s.
func _torque_alternado() -> void:
	var tau0: float = 0.25
	for dt: float in DTS:
		for j: float in [1.0e-9, 1.0e-4, 1.0]:
			for b: float in [0.0, 1.0e-3, 10.0, 1000.0]:
				var limite: float = tau0 * dt / j if b == 0.0 else tau0 / b
				var c: IntegradorRotacional = _novo(j, tau0, b)
				var maior: float = 0.0
				for i in roundi(5.0 / dt):
					c.torque = tau0 if i % 2 == 0 else -tau0
					c.passo(dt)
					maior = maxf(maior, absf(c.omega))
				_confere(is_finite(maior) and maior <= limite * (1.0 + 1.0e-9), "torque alternado J=%s b=%s dt=1/%d: |ω| máx. %s, limite %s" % [j, b, roundi(1.0 / dt), maior, limite])


## 4) Mola com J = 1e-9: só x = ωn·dt importa (ωn = x/dt, k = J·ωn²). Parte parada em θ0 = 0,1 rad, 60 s.
func _mola() -> void:
	for dt: float in DTS:
		for x: float in [0.1, 0.8, 1.67, 1.98]:
			var j: float = 1.0e-9
			var k: float = j * (x / dt) * (x / dt)
			var c: IntegradorRotacional = _novo(j, 0.0, 0.0)
			c.angulo = 0.1
			var e0: float = 0.5 * k * 0.01
			var nome: String = "mola x=%s dt=1/%d" % [x, roundi(1.0 / dt)]
			_faixa_e_deriva(_corrida_conservativa(c, dt, k, false), e0, x, 1.0e-4, 1.0e-4, nome)


## Pêndulo m = 10 g, L = 5 mm (J = 2,5e-7 kg·m², ωn = 44 rad/s), 60 s; k = m·g·L.
func _pendulo() -> void:
	var m: float = 0.01
	var l: float = 0.005
	var k: float = m * 9.80665 * l
	for dt: float in DTS:
		for teta0: float in [0.5, 3.0]:
			var c: IntegradorRotacional = _novo(m * l * l, 0.0, 0.0)
			c.angulo = teta0
			var x: float = sqrt(9.80665 / l) * dt
			var nome: String = "pêndulo θ0=%s dt=1/%d" % [teta0, roundi(1.0 / dt)]
			_faixa_e_deriva(_corrida_conservativa(c, dt, k, true), k * (1.0 - cos(teta0)), x, 0.01, 1.0e-3, nome)


## Roda 60 s com τ = −k·θ (mola) ou −k·sen θ (pêndulo). Devolve [E mín., E máx., pico dos 1ºs 20%, pico dos últimos 20%];
## a lista vem com NaN se a energia sair do finito.
func _corrida_conservativa(c: IntegradorRotacional, dt: float, k: float, pendulo: bool) -> Array:
	var n: int = roundi(60.0 / dt)
	var quinto: int = roundi(n * 0.2)
	var minimo: float = INF
	var maximo: float = 0.0
	var inicio: float = 0.0
	var fim: float = 0.0
	for i in n:
		c.torque = -k * (sin(c.angulo) if pendulo else c.angulo)
		c.passo(dt)
		var u: float = k * (1.0 - cos(c.angulo)) if pendulo else 0.5 * k * c.angulo * c.angulo
		var e: float = 0.5 * c.j * c.omega * c.omega + u
		if not is_finite(e):
			return [NAN, NAN, NAN, NAN]
		minimo = minf(minimo, e)
		maximo = maxf(maximo, e)
		if i < quinto:
			inicio = maxf(inicio, e)
		elif i >= n - quinto:
			fim = maxf(fim, e)
	return [minimo, maximo, inicio, fim]


## E/E0 entre 1/(1 + x/2) e 1/(1 − x/2) (folga `folga_faixa`) e pico final ≤ pico inicial·(1 + `folga_deriva`).
func _faixa_e_deriva(r: Array, e0: float, x: float, folga_faixa: float, folga_deriva: float, nome: String) -> void:
	if not is_finite(r[0]):
		_falha("%s: energia não finita" % nome)
		return
	_confere(r[0] >= e0 / (1.0 + x / 2.0) * (1.0 - folga_faixa), "%s: E mín./E0 = %s, abaixo de %s" % [nome, r[0] / e0, 1.0 / (1.0 + x / 2.0)])
	_confere(r[1] <= e0 / (1.0 - x / 2.0) * (1.0 + folga_faixa), "%s: E máx./E0 = %s, acima de %s" % [nome, r[1] / e0, 1.0 / (1.0 - x / 2.0)])
	_confere(r[3] <= r[2] * (1.0 + folga_deriva), "%s: o pico de energia subiu com o tempo (%s para %s)" % [nome, r[2], r[3]])


## 5) b = 0 e τ = 0, 2 minutos: ω não sobe em passo nenhum (folga TOL) e não deriva (1e-9).
func _sem_atrito_sem_deriva() -> void:
	for dt: float in DTS:
		for j: float in [1.0e-9, 0.187273, 1.0e6]:
			var c: IntegradorRotacional = _novo(j, 0.0, 0.0)
			c.omega = 37.123456
			var pior: float = 0.0
			for i in roundi(120.0 / dt):
				var antes: float = c.omega
				c.passo(dt)
				pior = maxf(pior, c.omega / antes - 1.0)
			var nome: String = "b = 0, sem torque, J=%s dt=1/%d" % [j, roundi(1.0 / dt)]
			_confere(pior <= TOL, "%s: ω subiu %s em um passo" % [nome, pior])
			_confere(absf(c.omega / 37.123456 - 1.0) <= 1.0e-9, "%s: ω derivou para %s" % [nome, c.omega])


## 6) J = 0,5 e b = 0,1: ω(10 s)/(40·e^(−2)) − 1 vale +0,33% a 1/60 e +0,083% a 1/240 (o implícito fica acima): ordem 1.
func _ordem_um() -> void:
	var erro: Array = []
	for dt: float in DTS:
		var c: IntegradorRotacional = _novo(0.5, 0.0, 0.1)
		c.omega = 40.0
		for i in roundi(10.0 / dt):
			c.passo(dt)
		erro.append(c.omega / (40.0 * exp(-2.0)) - 1.0)
	_confere(erro[0] > 0.0031 and erro[0] < 0.0036, "erro a 1/60 deveria ser perto de 0,33 %% (deu %s)" % erro[0])
	_confere(erro[1] > 0.0007 and erro[1] < 0.0009, "erro a 1/240 deveria ser perto de 0,083 %% (deu %s)" % erro[1])
	_confere(erro[0] > 3.8 * erro[1] and erro[0] < 4.2 * erro[1], "dt 4 vezes menor deveria dar erro 4 vezes menor (%s e %s)" % [erro[0], erro[1]])


## 7) Mesma entrada (torque que depende de θ e de ω, com atrito), mesmo resultado, bit a bit.
func _determinismo() -> void:
	for dt: float in DTS:
		var a: Array = _misto(dt)
		var b: Array = _misto(dt)
		_confere(is_finite(a[0]) and is_finite(a[1]) and a[0] == b[0] and a[1] == b[1], "determinismo dt=1/%d: %s e %s" % [roundi(1.0 / dt), a, b])


func _misto(dt: float) -> Array:
	var c: IntegradorRotacional = _novo(0.187273, 0.0, 0.03)
	for i in roundi(10.0 / dt):
		c.torque = 1.0 - 3.0 * sin(c.angulo) - 0.02 * c.omega
		c.passo(dt)
	return [c.omega, c.angulo]


func _novo(j: float, torque: float, b: float) -> IntegradorRotacional:
	var c := IntegradorRotacional.new()
	c.j = j
	c.torque = torque
	c.b = b
	return c


func _confere(ok: bool, nome: String) -> void:
	if not ok:
		_falha(nome)


func _falha(texto: String) -> void:
	if _erros.size() < MAX_ERROS:
		_erros.append(texto)
