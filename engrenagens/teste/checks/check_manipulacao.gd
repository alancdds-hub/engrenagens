extends RefCounted
## Check da 1.4a: matemática de mexer na peça, sem janela e sem cena (`Manipulacao`).
## Confere: encaixe (respostas de caderno, negativos, meio do passo, passo 0, sem -0, idempotência), mover por
## eixo (só a coordenada movida muda, encaixe, ida e volta, limites), girar em Z (encaixe em graus, volta
## completa, ±π, ida e volta), normalização, `pode_girar` (X e Y bloqueados para transmissão) e entradas
## inválidas (NaN e infinito recusados sem mudar nada).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_encaixe_posicao()
	_encaixe_meio_do_passo()
	_encaixe_angulo()
	_encaixe_propriedades()
	_mover()
	_mover_ida_e_volta()
	_normalizar()
	_girar()
	_girar_ida_e_volta()
	_pode_girar()
	_entradas_invalidas()
	_com_a_peca()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float, tol: float = 1.0e-9) -> bool:
	return absf(a - b) <= tol


## Vector3 do Godot guarda 32 bits: 0,62 vira 0,62000000477. Por isso a folga padrão aqui é de 1e-6.
func _perto_v(a: Vector3, b: Vector3, tol: float = 1.0e-6) -> bool:
	return a.distance_to(b) <= tol


## Igual, bit a bit, inclusive no sinal do zero (1/+0 = +inf, 1/-0 = -inf).
func _sinal_zero(x: float) -> bool:
	return 1.0 / x > 0.0


func _enc(valor: float, passo: float, esperado: float, texto: String) -> void:
	var r: float = Manipulacao.encaixar(valor, passo)
	_confere(_perto(r, esperado), "encaixar (%s): %s com passo %s deu %s, esperado %s" % [texto, valor, passo, r, esperado])


func _deg(g: float) -> float:
	return deg_to_rad(g)


## Zero negativo de verdade (-0). Cuidado: no GDScript, escrever `-0.0` direto numa chamada ou numa lista vira +0.
func _mz() -> float:
	var x: float = 0.0
	return x * -1.0


# ---------------------------------------------------------------- encaixe

func _encaixe_posicao() -> void:
	# Passo de 1 cm.
	_enc(0.123, 0.01, 0.12, "abaixo do meio")
	_enc(0.126, 0.01, 0.13, "acima do meio")
	_enc(1.234, 0.01, 1.23, "1,234 m")
	_enc(-0.123, 0.01, -0.12, "negativo abaixo do meio")
	_enc(-0.126, 0.01, -0.13, "negativo acima do meio")
	_enc(-1.234, 0.01, -1.23, "negativo -1,234 m")
	_enc(0.12, 0.01, 0.12, "já encaixado")
	_enc(2.0, 0.01, 2.0, "2 m exato")
	# Passo de 5 cm e de 10 cm.
	_enc(0.12, 0.05, 0.10, "passo 5 cm, 12 cm")
	_enc(0.13, 0.05, 0.15, "passo 5 cm, 13 cm")
	_enc(-0.13, 0.05, -0.15, "passo 5 cm, -13 cm")
	_enc(0.34, 0.1, 0.3, "passo 10 cm")
	_enc(0.36, 0.1, 0.4, "passo 10 cm, 36 cm")
	# Passo de 1 mm.
	_enc(0.1234, 0.001, 0.123, "passo 1 mm")
	# Sem encaixe (passo 0): o valor passa como está.
	_enc(0.123456, 0.0, 0.123456, "sem encaixe")
	_enc(-7.7777, 0.0, -7.7777, "sem encaixe negativo")
	# Passo maior que o valor.
	_enc(0.004, 0.01, 0.0, "menor que meio passo")
	_enc(0.006, 0.01, 0.01, "maior que meio passo")


func _encaixe_meio_do_passo() -> void:
	# O meio do passo vai para longe do zero, igual nos dois lados (cuidado: 0,015 / 0,01 = 1,4999999999999998).
	_enc(0.005, 0.01, 0.01, "meio 0,5 cm")
	_enc(-0.005, 0.01, -0.01, "meio -0,5 cm")
	_enc(0.015, 0.01, 0.02, "meio 1,5 cm")
	_enc(-0.015, 0.01, -0.02, "meio -1,5 cm")
	_enc(0.125, 0.01, 0.13, "meio 12,5 cm")
	_enc(-0.125, 0.01, -0.13, "meio -12,5 cm")
	_enc(0.025, 0.05, 0.05, "meio com passo 5 cm")
	_enc(-0.025, 0.05, -0.05, "meio com passo 5 cm, negativo")
	_enc(2.5, 1.0, 3.0, "meio com passo 1 m")
	_enc(-2.5, 1.0, -3.0, "meio com passo 1 m, negativo")
	# Zero nunca sai como -0.
	for v in [0.0, _mz(), 0.004, -0.004, -0.0049, 1.0e-12, -1.0e-12]:
		var r: float = Manipulacao.encaixar(v, 0.01)
		_confere(_sinal_zero(r), "encaixar(%s, 0,01) deu zero negativo (-0)" % v)
		_confere(r == 0.0, "encaixar(%s, 0,01) deveria ser 0, deu %s" % [v, r])
	_confere(1.0 / _mz() < 0.0, "o ajudante _mz() deveria dar -0 de verdade")
	_confere(_sinal_zero(Manipulacao.encaixar(_mz(), 0.0)), "encaixar(-0, sem encaixe) deu -0")
	_confere(_sinal_zero(Manipulacao.encaixar(_mz(), 0.01)), "encaixar(-0, 1 cm) deu -0")


func _encaixe_angulo() -> void:
	var p: float = Manipulacao.PASSO_ANGULO_PADRAO
	_confere(_perto(p, _deg(5.0)), "passo de ângulo padrão deveria ser 5°, é %s rad" % p)
	_confere(_perto(Manipulacao.PASSO_POSICAO_PADRAO, 0.01), "passo de posição padrão deveria ser 1 cm")
	_enc(_deg(47.0), p, _deg(45.0), "47° vai a 45°")
	_enc(_deg(48.0), p, _deg(50.0), "48° vai a 50°")
	_enc(_deg(47.5), p, _deg(50.0), "47,5° (meio) vai a 50°")
	_enc(_deg(-47.5), p, _deg(-50.0), "-47,5° (meio) vai a -50°")
	_enc(_deg(-47.0), p, _deg(-45.0), "-47° vai a -45°")
	_enc(_deg(90.0), p, _deg(90.0), "90° já encaixado")
	_enc(_deg(12.0), _deg(15.0), _deg(15.0), "passo de 15°")
	_enc(_deg(7.0), _deg(15.0), _deg(0.0), "7° com passo de 15°")
	_enc(_deg(7.0), 0.0, _deg(7.0), "sem encaixe em graus")


func _encaixe_propriedades() -> void:
	# Idempotente: encaixar de novo não muda (exato, para quem compara com ==).
	for passo in [0.001, 0.01, 0.05, 0.1, 0.25, 1.0]:
		for i in range(-300, 301):
			var v: float = i * 0.0037
			var a: float = Manipulacao.encaixar(v, passo)
			var b: float = Manipulacao.encaixar(a, passo)
			_confere(a == b, "encaixar não é idempotente: v=%s passo=%s a=%s b=%s" % [v, passo, a, b])
			# O erro nunca passa de meio passo.
			_confere(absf(a - v) <= passo / 2.0 + 1.0e-9, "encaixar errou mais que meio passo: v=%s passo=%s a=%s" % [v, passo, a])
	# Simetria: encaixar(-x) = -encaixar(x).
	for i in range(0, 400):
		var v: float = i * 0.00317
		_confere(Manipulacao.encaixar(-v, 0.01) == -Manipulacao.encaixar(v, 0.01) or v == 0.0, "encaixar não é simétrico em %s" % v)
	# Valor múltiplo do passo não muda (até o erro do computador).
	for k in range(-50, 51):
		var m: float = k * 0.01
		_confere(_perto(Manipulacao.encaixar(m, 0.01), m, 1.0e-12), "múltiplo de 1 cm mudou: %s" % m)
	# Grande, mas finito.
	_enc(12345.678, 0.01, 12345.68, "valor grande")


# ---------------------------------------------------------------- mover por eixo

func _mover() -> void:
	var p := Vector3(1.0, 2.0, 3.0)
	var r: Vector3 = Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_X, 0.123)
	_confere(_perto_v(r, Vector3(1.12, 2.0, 3.0)), "mover X +0,123: %s" % r)
	r = Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_Y, -2.504)
	_confere(_perto_v(r, Vector3(1.0, -0.5, 3.0)), "mover Y -2,504: %s" % r)
	r = Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_Z, 0.004)
	_confere(_perto_v(r, Vector3(1.0, 2.0, 3.0)), "mover Z +0,004 (menos de meio passo) deveria ficar igual: %s" % r)
	r = Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_Z, 0.006)
	_confere(_perto_v(r, Vector3(1.0, 2.0, 3.01)), "mover Z +0,006: %s" % r)
	# Sem encaixe (passo 0).
	r = Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_Y, 0.123, 0.0)
	_confere(_perto_v(r, Vector3(1.0, 2.123, 3.0)), "mover Y sem encaixe: %s" % r)
	# Passo de 5 cm.
	r = Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_X, 0.12, 0.05)
	_confere(_perto_v(r, Vector3(1.1, 2.0, 3.0)), "mover X passo 5 cm: %s" % r)
	# Só a coordenada movida é encaixada: as outras ficam exatamente como estavam, mesmo fora do passo.
	var q := Vector3(0.1234, 0.5678, -0.9012)
	r = Manipulacao.mover_por_eixo(q, Manipulacao.EIXO_X, 0.5)
	_confere(r.y == q.y and r.z == q.z, "mover X mexeu em Y ou Z: %s" % r)
	_confere(_perto(r.x, 0.62, 1.0e-6), "mover X de 0,1234 + 0,5 deveria dar 0,62, deu %s" % r.x)
	r = Manipulacao.mover_por_eixo(q, Manipulacao.EIXO_Z, -0.5)
	_confere(r.x == q.x and r.y == q.y, "mover Z mexeu em X ou Y: %s" % r)
	_confere(_perto(r.z, -1.4, 1.0e-6), "mover Z de -0,9012 - 0,5 deveria dar -1,4, deu %s" % r.z)
	# Deslocamento zero: só encaixa (a peça "pula" para a grade).
	r = Manipulacao.mover_por_eixo(q, Manipulacao.EIXO_Y, 0.0)
	_confere(_perto(r.y, 0.57, 1.0e-6) and r.x == q.x and r.z == q.z, "mover Y de 0 deveria só encaixar: %s" % r)
	# A entrada não é alterada (Vector3 é valor).
	_confere(q == Vector3(0.1234, 0.5678, -0.9012), "a posição de entrada foi alterada")
	# Atravessar o zero e negativos.
	r = Manipulacao.mover_por_eixo(Vector3(0.02, 0, 0), Manipulacao.EIXO_X, -0.05)
	_confere(_perto(r.x, -0.03) and _sinal_zero(r.y) and _sinal_zero(r.z), "mover X atravessando zero: %s" % r)
	r = Manipulacao.mover_por_eixo(Vector3(0.02, 0, 0), Manipulacao.EIXO_X, -0.02)
	_confere(r.x == 0.0 and _sinal_zero(r.x), "mover X até zero deveria dar +0: %s" % r)
	# Limite da posição (o mesmo de `Peca`): recusa e devolve a posição de antes.
	var longe := Vector3(9999.0, 0, 0)
	r = Manipulacao.mover_por_eixo(longe, Manipulacao.EIXO_X, 2.0)
	_confere(r == longe, "mover além do limite de posição deveria recusar: %s" % r)
	r = Manipulacao.mover_por_eixo(longe, Manipulacao.EIXO_X, 1.0)
	_confere(_perto(r.x, 10000.0), "mover até exatamente o limite deveria valer: %s" % r)
	r = Manipulacao.mover_por_eixo(Vector3(-9999.0, 0, 0), Manipulacao.EIXO_X, -2.0)
	_confere(r.x == -9999.0, "mover além do limite negativo deveria recusar: %s" % r)


func _mover_ida_e_volta() -> void:
	# Mover +d e depois -d volta à mesma posição quando a peça já estava na grade.
	var eixos: Array = [Manipulacao.EIXO_X, Manipulacao.EIXO_Y, Manipulacao.EIXO_Z]
	for eixo in eixos:
		for d in [0.01, 0.05, 0.37, 1.0, 12.34, -0.25]:
			var p := Vector3(0.5, -1.2, 2.34)
			var ida: Vector3 = Manipulacao.mover_por_eixo(p, eixo, d)
			var volta: Vector3 = Manipulacao.mover_por_eixo(ida, eixo, -d)
			_confere(_perto_v(volta, p, 1.0e-9), "ida e volta no eixo %s com %s: %s voltou %s" % [eixo, d, p, volta])
	# Muitos passos pequenos somam sem deriva (a grade segura o valor): 100 × 1 cm = 1 m.
	var s := Vector3.ZERO
	for i in range(100):
		s = Manipulacao.mover_por_eixo(s, Manipulacao.EIXO_X, 0.01)
	_confere(_perto(s.x, 1.0, 1.0e-9) and s.y == 0.0 and s.z == 0.0, "100 passos de 1 cm deveriam dar 1 m: %s" % s)
	# Passos abaixo de meio passo, vindos da grade, não saem do lugar: a grade vence.
	var t := Vector3.ZERO
	for i in range(100):
		t = Manipulacao.mover_por_eixo(t, Manipulacao.EIXO_X, 0.004)
	_confere(t.x == 0.0, "deslocamentos de 4 mm com passo de 1 cm deveriam ficar em 0: %s" % t)


# ---------------------------------------------------------------- normalizar

func _norm(a: float, esperado: float, texto: String) -> void:
	var r: float = Manipulacao.normalizar_angulo(a)
	_confere(_perto(r, esperado), "normalizar (%s): %s deu %s, esperado %s" % [texto, a, r, esperado])


func _normalizar() -> void:
	_norm(0.0, 0.0, "zero")
	_norm(_deg(90.0), _deg(90.0), "90°")
	_norm(_deg(-90.0), _deg(-90.0), "-90°")
	_norm(PI, PI, "π fica π")
	_norm(-PI, PI, "-π vira π")
	_norm(_deg(180.0), PI, "180°")
	_norm(_deg(-180.0), PI, "-180°")
	_norm(_deg(181.0), _deg(-179.0), "181°")
	_norm(_deg(-181.0), _deg(179.0), "-181°")
	_norm(_deg(270.0), _deg(-90.0), "270°")
	_norm(_deg(360.0), 0.0, "360°")
	_norm(_deg(-360.0), 0.0, "-360°")
	_norm(_deg(720.0), 0.0, "720°")
	_norm(_deg(450.0), _deg(90.0), "450°")
	_norm(3.0 * PI, PI, "3π")
	_norm(-3.0 * PI, PI, "-3π")
	_norm(TAU, 0.0, "2π")
	_norm(-TAU, 0.0, "-2π")
	_norm(PI - 1.0e-6, PI - 1.0e-6, "logo abaixo de π")
	# Quase -π por erro de arredondamento do computador (até 1e-12) conta como -π e vira +π.
	for e in [1.0e-14, 1.0e-13, 5.0e-13, 9.0e-13]:
		_norm(-PI + e, PI, "-π mais %s" % e)
		_norm(-3.0 * PI + e, PI, "-3π mais %s" % e)
	_norm(-PI + 1.0e-9, -PI + 1.0e-9, "-π mais 1e-9 já é outro ângulo")
	# Zero nunca sai como -0.
	for a in [0.0, _mz(), TAU, -TAU, 2.0 * TAU, _deg(360.0), _deg(-720.0)]:
		var r: float = Manipulacao.normalizar_angulo(a)
		_confere(_sinal_zero(r) or absf(r) > 1.0e-9, "normalizar(%s) deu -0: %s" % [a, r])
	# Varredura: sempre em (−π, π] e o seno e o cosseno não mudam.
	for i in range(-720, 721):
		var a: float = _deg(float(i) * 3.7)
		var r: float = Manipulacao.normalizar_angulo(a)
		_confere(r > -PI and r <= PI, "normalizar fora de (-π, π]: %s deu %s" % [a, r])
		_confere(_perto(sin(r), sin(a), 1.0e-9) and _perto(cos(r), cos(a), 1.0e-9), "normalizar mudou o giro: %s deu %s" % [a, r])
		_confere(_perto(Manipulacao.normalizar_angulo(r), r, 1.0e-15), "normalizar não é idempotente em %s" % a)


# ---------------------------------------------------------------- girar em Z

func _gira(angulo: float, d: float, esperado: float, texto: String, passo: float = Manipulacao.PASSO_ANGULO_PADRAO) -> void:
	var r: float = Manipulacao.girar_em_z(angulo, d, passo)
	_confere(_perto(r, esperado), "girar_em_z (%s): %s + %s deu %s (%s°), esperado %s (%s°)" % [texto, angulo, d, r, rad_to_deg(r), esperado, rad_to_deg(esperado)])


func _girar() -> void:
	_gira(0.0, _deg(47.0), _deg(45.0), "47° vai a 45°")
	_gira(0.0, _deg(48.0), _deg(50.0), "48° vai a 50°")
	_gira(0.0, _deg(-47.0), _deg(-45.0), "-47° vai a -45°")
	_gira(_deg(10.0), _deg(10.0), _deg(20.0), "10° + 10°")
	_gira(_deg(10.0), _deg(-10.0), 0.0, "10° - 10°")
	_gira(_deg(10.0), _deg(-15.0), _deg(-5.0), "10° - 15°")
	_gira(_deg(90.0), _deg(90.0), PI, "90° + 90° = 180°")
	_gira(_deg(90.0), _deg(-270.0), PI, "90° - 270° = -180° vira 180°")
	_gira(_deg(175.0), _deg(10.0), _deg(-175.0), "175° + 10° passa de 180°")
	_gira(_deg(-175.0), _deg(-10.0), _deg(175.0), "-175° - 10° passa de -180°")
	_gira(_deg(180.0), 0.0, PI, "180° parado fica 180°")
	_gira(_deg(-180.0), 0.0, PI, "-180° parado vira 180°")
	_gira(_deg(90.0), _deg(270.0), 0.0, "90° + 270° = volta completa")
	_gira(0.0, _deg(720.0), 0.0, "duas voltas")
	_gira(0.0, _deg(-360.0), 0.0, "volta completa para trás")
	_gira(_deg(1.0), _deg(1.0), 0.0, "1° + 1° com passo de 5° fica em 0")
	_gira(_deg(0.0), _deg(2.4), 0.0, "2,4° não chega a meio passo")
	_gira(_deg(0.0), _deg(2.5), _deg(5.0), "2,5° é o meio: vai a 5°")
	_gira(_deg(0.0), _deg(-2.5), _deg(-5.0), "-2,5° é o meio: vai a -5°")
	# Sem encaixe (passo 0): o valor passa como está, só normalizado.
	_gira(_deg(170.0), _deg(20.0), _deg(-170.0), "sem encaixe, passa de 180°", 0.0)
	_gira(_deg(0.0), _deg(7.3), _deg(7.3), "sem encaixe, 7,3°", 0.0)
	# Passo de 15° e de 1°.
	_gira(0.0, _deg(100.0), _deg(105.0), "passo 15°, 100° vai a 105°", _deg(15.0))
	_gira(0.0, _deg(50.3), _deg(50.0), "passo 1°", _deg(1.0))
	# Normaliza ANTES de encaixar: 400° = 40° e com passo de 7° vai a 42° (sem normalizar iria a 399° = 39°).
	_gira(0.0, _deg(400.0), _deg(42.0), "passo 7°: 400° = 40° vai a 42°", _deg(7.0))
	_gira(0.0, _deg(-400.0), _deg(-42.0), "passo 7°: -400° = -40° vai a -42°", _deg(7.0))
	# Passo que não divide 360° (7°): o resultado ainda fica em (-π, π].
	for i in range(-100, 101):
		var r: float = Manipulacao.girar_em_z(_deg(float(i) * 3.1), _deg(11.0), _deg(7.0))
		_confere(r > -PI and r <= PI, "girar com passo 7° saiu de (-π, π]: i=%s deu %s" % [i, r])
	# Zero nunca sai como -0.
	for par in [[0.0, _mz()], [_mz(), _mz()], [_deg(2.0), _deg(-2.0)], [_deg(-3.0), _deg(3.0)], [0.0, _deg(-2.4)], [_deg(-360.0), 0.0], [_deg(10.0), _deg(-10.0)]]:
		var r: float = Manipulacao.girar_em_z(par[0], par[1])
		_confere(_sinal_zero(r) and r == 0.0, "girar_em_z(%s, %s) deveria dar +0, deu %s" % [par[0], par[1], r])
	# Ângulos grandes (milhares de voltas) ainda dão resultado válido.
	var g: float = Manipulacao.girar_em_z(1000.0, 0.0)
	_confere(g > -PI and g <= PI, "ângulo grande saiu de (-π, π]: %s" % g)
	# Passos de 5° repetidos: 72 giros de 5° = volta completa = 0.
	var a: float = 0.0
	for i in range(72):
		a = Manipulacao.girar_em_z(a, Manipulacao.PASSO_ANGULO_PADRAO)
		_confere(a > -PI and a <= PI, "giro %s saiu de (-π, π]: %s" % [i, a])
	_confere(_perto(a, 0.0, 1.0e-9) and _sinal_zero(a), "72 giros de 5° deveriam voltar a 0 (+0): %s" % a)


func _girar_ida_e_volta() -> void:
	# Girar +d e depois -d volta ao mesmo ângulo (para ângulos já encaixados).
	for g in range(-175, 181, 5):
		for d in [5, 10, 45, 90, 175, 180, 270, 355]:
			var a: float = Manipulacao.normalizar_angulo(_deg(float(g)))
			var ida: float = Manipulacao.girar_em_z(a, _deg(float(d)))
			var volta: float = Manipulacao.girar_em_z(ida, -_deg(float(d)))
			_confere(_perto(Manipulacao.normalizar_angulo(volta - a), 0.0, 1.0e-9) or _perto(absf(volta - a), TAU, 1.0e-9), "ida e volta de %s° com %s°: %s voltou %s" % [g, d, a, volta])
	# O resultado encaixado em 5° é sempre múltiplo de 5°.
	for i in range(-400, 401):
		var r: float = Manipulacao.girar_em_z(0.0, _deg(float(i) * 0.9))
		var graus: float = rad_to_deg(r) / 5.0
		_confere(_perto(graus, roundf(graus), 1.0e-6), "ângulo fora do passo de 5°: %s° (i=%s)" % [rad_to_deg(r), i])


# ---------------------------------------------------------------- pode_girar

func _pode_girar() -> void:
	var modelo := PecaCilindro.new()
	var tipo: String = modelo.tipo
	modelo.free()
	_confere(tipo == "cilindro", "o tipo do cilindro deveria ser \"cilindro\", é \"%s\"" % tipo)
	_confere(Manipulacao.pode_girar(tipo, Manipulacao.EIXO_Z), "peça de transmissão deveria girar em Z")
	_confere(not Manipulacao.pode_girar(tipo, Manipulacao.EIXO_X), "peça de transmissão não pode girar em X")
	_confere(not Manipulacao.pode_girar(tipo, Manipulacao.EIXO_Y), "peça de transmissão não pode girar em Y")
	# Qualquer tipo, mesmo desconhecido ou futuro (engrenagem, eixo, polia...), só gira em Z na fase A.
	for t in ["engrenagem", "eixo", "polia", "corrente", "cremalheira", "sem-fim", "qualquer coisa", "Z", "x"]:
		_confere(Manipulacao.pode_girar(t, Manipulacao.EIXO_Z), "\"%s\" deveria girar em Z" % t)
		_confere(not Manipulacao.pode_girar(t, Manipulacao.EIXO_X), "\"%s\" não pode girar em X" % t)
		_confere(not Manipulacao.pode_girar(t, Manipulacao.EIXO_Y), "\"%s\" não pode girar em Y" % t)
	# Eixo fora de 0 a 2 e tipo vazio: nunca.
	for e in [-1, 3, 4, 100, -100]:
		_confere(not Manipulacao.pode_girar("cilindro", e), "eixo %s inválido deveria ser recusado" % e)
	for e in [0, 1, 2]:
		_confere(not Manipulacao.pode_girar("", e), "tipo vazio deveria ser recusado no eixo %s" % e)
	# Tipos livres (quando existirem): giram em X, Y e Z; os outros continuam bloqueados; eixo fora e tipo vazio, nunca.
	var livres: Array = ["chassi", "peso"]
	for e in [0, 1, 2]:
		_confere(Manipulacao.pode_girar("chassi", e, livres), "tipo livre deveria girar no eixo %s" % e)
		_confere(Manipulacao.pode_girar("peso", e, livres), "tipo livre \"peso\" deveria girar no eixo %s" % e)
		_confere(not Manipulacao.pode_girar("", e, livres), "tipo vazio deveria ser recusado mesmo com lista livre (eixo %s)" % e)
	_confere(Manipulacao.pode_girar("cilindro", 2, livres), "cilindro deveria girar em Z mesmo fora da lista livre")
	_confere(not Manipulacao.pode_girar("cilindro", 0, livres) and not Manipulacao.pode_girar("cilindro", 1, livres), "cilindro fora da lista livre não pode girar em X e Y")
	for e in [-1, 3, 4, 100]:
		_confere(not Manipulacao.pode_girar("chassi", e, livres), "eixo %s inválido deveria ser recusado até para tipo livre" % e)
	# Os números dos eixos.
	_confere(Manipulacao.EIXO_X == 0 and Manipulacao.EIXO_Y == 1 and Manipulacao.EIXO_Z == 2, "eixos deveriam ser X=0, Y=1, Z=2")
	# Na fase A não há tipo livre.
	_confere(Manipulacao.TIPOS_LIVRES.is_empty(), "na fase A não deveria haver tipo livre para girar em X e Y")


# ---------------------------------------------------------------- entradas inválidas

func _entradas_invalidas() -> void:
	var ruins: Array = [NAN, INF, -INF]
	# encaixar: valor ou passo inválido devolve o valor sem mudar.
	for v in ruins:
		var r: float = Manipulacao.encaixar(v, 0.01)
		_confere(is_nan(r) if is_nan(v) else r == v, "encaixar(%s) deveria devolver o próprio valor, deu %s" % [v, r])
	for passo in [NAN, INF, -INF, -0.01, -1.0]:
		var r2: float = Manipulacao.encaixar(0.123, passo)
		_confere(r2 == 0.123, "encaixar com passo inválido %s deveria devolver 0,123 sem mudar, deu %s" % [passo, r2])
	_confere(not Manipulacao.passo_valido(NAN) and not Manipulacao.passo_valido(INF) and not Manipulacao.passo_valido(-1.0), "passo_valido aceitou lixo")
	_confere(Manipulacao.passo_valido(0.0) and Manipulacao.passo_valido(0.01), "passo_valido recusou passo bom")
	# Passo gigante e valor gigante: nunca devolve NaN nem infinito vindo de dentro.
	var enorme: float = Manipulacao.encaixar(1.0e300, 1.0e-300)
	_confere(not is_nan(enorme) and not is_inf(enorme), "encaixar de valor enorme deveria devolver número finito: %s" % enorme)

	# mover_por_eixo: tudo recusado devolve a posição igual.
	var p := Vector3(1.0, 2.0, 3.0)
	for d in ruins:
		_confere(Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_X, d) == p, "mover com deslocamento %s deveria recusar" % d)
	for passo in [NAN, INF, -INF, -0.01]:
		_confere(Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_Y, 0.5, passo) == p, "mover com passo %s deveria recusar" % passo)
	for e in [-1, 3, 7]:
		_confere(Manipulacao.mover_por_eixo(p, e, 0.5) == p, "mover no eixo %s deveria recusar" % e)
	for ruim in [Vector3(NAN, 0, 0), Vector3(0, INF, 0), Vector3(0, 0, -INF), Vector3(NAN, NAN, NAN)]:
		var r3: Vector3 = Manipulacao.mover_por_eixo(ruim, Manipulacao.EIXO_X, 0.5)
		# Posição de entrada ruim: devolve a mesma (os NaN continuam NaN, para o aviso do relógio pegar).
		_confere(_mesmo_vetor(r3, ruim), "mover com posição inválida %s deveria devolver a mesma: %s" % [ruim, r3])
	# Deslocamento enorme: o resultado passaria do limite e é recusado.
	_confere(Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_Z, 1.0e30) == p, "mover 1e30 deveria recusar")
	_confere(Manipulacao.mover_por_eixo(p, Manipulacao.EIXO_Z, -1.0e300) == p, "mover -1e300 deveria recusar")

	# normalizar_angulo e girar_em_z.
	for a in ruins:
		var n: float = Manipulacao.normalizar_angulo(a)
		_confere(is_nan(n) if is_nan(a) else n == a, "normalizar(%s) deveria devolver o próprio valor, deu %s" % [a, n])
		_confere(Manipulacao.girar_em_z(1.0, a) == 1.0, "girar com deslocamento %s deveria recusar" % a)
		var g: float = Manipulacao.girar_em_z(a, 1.0)
		_confere(is_nan(g) if is_nan(a) else g == a, "girar com ângulo %s deveria devolver o próprio valor, deu %s" % [a, g])
	for passo in [NAN, INF, -INF, -0.1]:
		_confere(Manipulacao.girar_em_z(1.0, 0.5, passo) == 1.0, "girar com passo %s deveria recusar" % passo)


func _mesmo_vetor(a: Vector3, b: Vector3) -> bool:
	for i in range(3):
		var x: float = a[i]
		var y: float = b[i]
		if is_nan(x) != is_nan(y):
			return false
		if not is_nan(x) and x != y:
			return false
	return true


# ---------------------------------------------------------------- com a peça de verdade

func _com_a_peca() -> void:
	# O resultado da matemática vale como dado da peça: `validar` aceita e a ida e volta por `dados` não muda.
	var lista := ListaPecas.new()
	var peca := PecaCilindro.new()
	_confere(lista.adicionar(peca), "o cilindro não entrou na lista")
	peca.position = Vector3(1.8, 0.15, 0.5)
	peca.position = Manipulacao.mover_por_eixo(peca.position, Manipulacao.EIXO_X, 0.237)
	_confere(_perto(peca.position.x, 2.04, 1.0e-6), "cilindro em X: 1,8 + 0,237 deveria dar 2,04, deu %s" % peca.position.x)
	_confere(_perto(peca.position.y, 0.15, 1.0e-6) and _perto(peca.position.z, 0.5, 1.0e-6), "mover X mexeu em Y ou Z da peça: %s" % peca.position)
	var rot: Vector3 = peca.rotation
	rot.z = Manipulacao.girar_em_z(rot.z, _deg(47.0))
	peca.rotation = rot
	_confere(_perto(peca.rotation.z, _deg(45.0), 1.0e-6), "cilindro em Z: 47° deveria dar 45°, deu %s°" % rad_to_deg(peca.rotation.z))
	_confere(peca.rotation.x == 0.0 and peca.rotation.y == 0.0, "girar em Z mexeu em X ou Y da peça")
	var d: Dictionary = peca.dados()
	_confere(peca.validar(d) == "", "dados da peça depois de mover e girar não validam: %s" % peca.validar(d))
	var outra := PecaCilindro.new()
	var erro_carregar: String = outra.carregar(JSON.parse_string(JSON.stringify(d)))
	_confere(erro_carregar == "", "carregar os dados da peça movida e girada falhou: %s" % erro_carregar)
	_confere(_perto_v(outra.position, peca.position, 1.0e-6) and _perto(outra.rotation.z, peca.rotation.z, 1.0e-6), "a peça carregada não ficou igual à movida e girada")
	# Uma peça de transmissão que o usuário tentasse girar em X fica bloqueada pela regra.
	_confere(not Manipulacao.pode_girar(peca.tipo, Manipulacao.EIXO_X), "o cilindro não pode girar em X")
	_confere(Manipulacao.pode_girar(peca.tipo, Manipulacao.EIXO_Z), "o cilindro pode girar em Z")
	# Posição no limite da peça continua válida; além do limite a matemática recusa antes.
	peca.position = Vector3(9999.99, 0, 0)
	var antes: Vector3 = peca.position
	peca.position = Manipulacao.mover_por_eixo(peca.position, Manipulacao.EIXO_X, 5.0)
	_confere(peca.position == antes and peca.validar(peca.dados()) == "", "mover além do limite deveria deixar a peça como estava e válida")
	lista.free() # libera também a peça, que é filha da lista
	outra.free()
