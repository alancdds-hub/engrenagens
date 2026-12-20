extends RefCounted
## Check da 1.4b-4, sem janela: arrastar o anel gira a peça em Z (`GiroEmZ` e as funções de giro do `Manipulador`).
## Confere: `ponto_no_plano` e `angulo_do_mouse` (respostas de caderno nos quatro cantos, raio inclinado, plano na altura do
## centro, zona morta, raio paralelo, plano atrás, entradas inválidas), `anel_no_raio` / `iniciar_giro` (só no modo
## girar com peça selecionada, tubo e folga), `girar` (passo de 5° contado do início, ida e volta, volta pelo ±π, passo 0
## e passo de 10°, só o Z muda, mouse recusado não mexe) e `terminar_giro` (soltar, modo mover, trocar de peça,
## desmarcar, peça liberada, entradas inválidas).
## Cena de teste: cilindro de 15 cm de raio em (1,8; 0,15; 0,5) m; o raio de frente (-Z) por (x, y) corta o plano do anel.

var _erros: Array = []

const CENTRO: Vector3 = Vector3(1.8, 0.15, 0.5)
const GRAU: float = PI / 180.0


func rodar() -> Array:
	_erros = []
	_plano_e_angulo()
	_pegar_o_anel()
	_giro_basico()
	_giro_encaixe_e_volta()
	_giro_limites()
	_terminar()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float, tol: float = 1.0e-5) -> bool:
	return absf(a - b) <= tol


func _montar() -> Dictionary:
	var lista := ListaPecas.new()
	var p := PecaCilindro.new()
	p.position = Vector3(CENTRO.x, p.raio, CENTRO.z)
	lista.adicionar(p)
	var sel := Selecao.new(lista)
	var manip := Manipulador.new(sel)
	sel.selecionar(p)
	manip.definir_modo(Manipulador.Modo.GIRAR)
	return {"lista": lista, "peca": p, "selecao": sel, "manip": manip}


func _liberar(d: Dictionary) -> void:
	(d["manip"] as Manipulador).free()
	(d["lista"] as ListaPecas).free()


## Raio de frente para trás (direção -Z) que passa por (x, y).
func _de_frente(x: float, y: float) -> Array:
	return [Vector3(x, y, 5.0), Vector3(0.0, 0.0, -1.0)]


## Raio de frente que passa pelo ponto a `dist` (m) do centro, no ângulo `graus` (em torno de Z).
func _no_angulo(centro: Vector3, graus: float, dist: float) -> Array:
	return _de_frente(centro.x + dist * cos(graus * GRAU), centro.y + dist * sin(graus * GRAU))


func _plano_e_angulo() -> void:
	# Caderno: raio de frente corta o plano no ponto (x, y, z do plano).
	var p: Vector3 = GiroEmZ.ponto_no_plano(Vector3(1.0, 2.0, 5.0), Vector3(0.0, 0.0, -1.0), 0.5)
	_confere(p.is_equal_approx(Vector3(1.0, 2.0, 0.5)), "raio de frente corta o plano em (1; 2; 0,5): deu %s" % [p])
	# Raio inclinado 45°: de (0; 0; 5) na direção (1; 0; -1), o plano z = 0,5 fica a 4,5 de altura: ponto x = 4,5.
	p = GiroEmZ.ponto_no_plano(Vector3(0.0, 0.0, 5.0), Vector3(1.0, 0.0, -1.0), 0.5)
	_confere(p.is_equal_approx(Vector3(4.5, 0.0, 0.5)), "raio a 45° corta o plano em (4,5; 0; 0,5): deu %s" % [p])
	var ruins: Array = [
		[Vector3(0.0, 0.0, 5.0), Vector3(1.0, 0.0, 0.0), "raio paralelo ao plano"],
		[Vector3(0.0, 0.0, 5.0), Vector3(1.0, 0.0, -0.05), "raio quase paralelo (seno 0,05)"],
		[Vector3(0.0, 0.0, -5.0), Vector3(0.0, 0.0, -1.0), "plano atrás da origem do raio"],
		[Vector3(NAN, 0.0, 5.0), Vector3(0.0, 0.0, -1.0), "origem NaN"],
		[Vector3(0.0, 0.0, 5.0), Vector3(0.0, INF, -1.0), "direção infinita"],
		[Vector3(0.0, 0.0, 5.0), Vector3.ZERO, "direção zero"],
	]
	for r in ruins:
		p = GiroEmZ.ponto_no_plano(r[0], r[1], 0.5)
		_confere(is_nan(p.x), "ponto_no_plano recusa: %s" % [r[2]])
	p = GiroEmZ.ponto_no_plano(Vector3(0.0, 0.0, 5.0), Vector3(1.0, 0.0, -0.12), 0.5)
	_confere(not is_nan(p.x), "raio a uns 7° do plano (seno 0,12) ainda vale")
	_confere(is_nan(GiroEmZ.ponto_no_plano(Vector3(0.0, 0.0, 5.0), Vector3(0.0, 0.0, -1.0), NAN).x), "z do plano NaN recusa")

	# Ângulo do mouse: quatro cantos, centro fora da origem. Comprimento da seta 0,25 m.
	var c: float = 0.25
	var esperados: Array = [[0.0, 0.0], [90.0, PI / 2.0], [180.0, PI], [-90.0, -PI / 2.0], [45.0, PI / 4.0], [-135.0, -3.0 * PI / 4.0]]
	for e in esperados:
		var r: Array = _no_angulo(CENTRO, e[0], 0.25)
		var a: float = GiroEmZ.angulo_do_mouse(r[0], r[1], CENTRO, c)
		_confere(_perto(a, e[1], 1.0e-6), "ângulo do mouse a %s° deu %s rad (esperado %s)" % [e[0], a, e[1]])
	# Raio inclinado (câmera de lado e de cima) até o ponto a 45°: o plano tem que ser o da altura do CENTRO (z = 0,5).
	var alvo := Vector3(CENTRO.x + 0.5, CENTRO.y + 0.5, CENTRO.z)
	var cam := Vector3(CENTRO.x + 3.0, CENTRO.y - 2.0, CENTRO.z + 4.0)
	var a45: float = GiroEmZ.angulo_do_mouse(cam, alvo - cam, CENTRO, c)
	_confere(_perto(a45, PI / 4.0, 1.0e-6), "raio inclinado até o ponto a 45° do centro deu %s (plano na altura do centro)" % [a45])
	# Zona morta: perto demais do centro o ângulo não vale; logo fora dela vale.
	var perto: Array = _no_angulo(CENTRO, 30.0, 0.05 * c)
	_confere(is_nan(GiroEmZ.angulo_do_mouse(perto[0], perto[1], CENTRO, c)), "mouse a 5% do comprimento do centro: recusado")
	var fora: Array = _no_angulo(CENTRO, 30.0, 0.2 * c)
	_confere(_perto(GiroEmZ.angulo_do_mouse(fora[0], fora[1], CENTRO, c), 30.0 * GRAU, 1.0e-6), "mouse a 20% do comprimento do centro: vale")
	var r0: Array = _de_frente(CENTRO.x, CENTRO.y)
	_confere(is_nan(GiroEmZ.angulo_do_mouse(r0[0], r0[1], CENTRO, c)), "mouse exatamente no centro: recusado")
	_confere(is_nan(GiroEmZ.angulo_do_mouse(Vector3(0.0, 0.0, 5.0), Vector3(1.0, 0.0, 0.0), CENTRO, c)), "raio paralelo ao plano: ângulo recusado")
	var rr: Array = _no_angulo(CENTRO, 10.0, 0.25)
	_confere(is_nan(GiroEmZ.angulo_do_mouse(rr[0], rr[1], CENTRO, 0.0)), "comprimento zero: recusado")
	_confere(is_nan(GiroEmZ.angulo_do_mouse(rr[0], rr[1], Vector3(NAN, 0.0, 0.0), c)), "centro NaN: recusado")


func _pegar_o_anel() -> void:
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var c: float = m.scale.x
	_confere(c >= 0.1 and m.anel_visivel(), "(preparo) anel visível, comprimento %s" % [c])
	var no_anel: Array = _no_angulo(CENTRO, 20.0, c)
	_confere(m.anel_no_raio(no_anel[0], no_anel[1]), "raio exatamente no anel pega")
	var no_tubo: Array = _no_angulo(CENTRO, 200.0, c * 1.025)
	_confere(m.anel_no_raio(no_tubo[0], no_tubo[1]), "raio dentro da espessura do tubo (2,5%) pega")
	var fora_tubo: Array = _no_angulo(CENTRO, 200.0, c * 1.06)
	_confere(not m.anel_no_raio(fora_tubo[0], fora_tubo[1]), "raio a 6% do anel (fora do tubo) não pega")
	_confere(m.anel_no_raio(fora_tubo[0], fora_tubo[1], c * 0.05), "com folga de 5% o mesmo raio pega")
	var dentro: Array = _no_angulo(CENTRO, 200.0, c * 0.5)
	_confere(not m.anel_no_raio(dentro[0], dentro[1]), "raio no meio do anel não pega")
	var centro: Array = _de_frente(CENTRO.x, CENTRO.y)
	_confere(not m.anel_no_raio(centro[0], centro[1]) and not m.iniciar_giro(centro[0], centro[1]), "o centro da peça não pega o anel")
	_confere(not m.anel_no_raio(Vector3(CENTRO.x + c, CENTRO.y, CENTRO.z), Vector3(1.0, 0.0, 0.0)), "anel visto de lado (raio paralelo ao plano) não pega")
	_confere(not m.anel_no_raio(Vector3(CENTRO.x + c, CENTRO.y, 5.0), Vector3(0.0, 0.0, 1.0)), "raio que vai para longe do plano (atrás) não pega")
	# Modo mover: o anel não existe.
	m.definir_modo(Manipulador.Modo.MOVER)
	_confere(not m.anel_no_raio(no_anel[0], no_anel[1]) and not m.iniciar_giro(no_anel[0], no_anel[1]) and not m.girando, "modo mover: anel não pega nem começa giro")
	# Modo girar sem seleção.
	m.definir_modo(Manipulador.Modo.GIRAR)
	(d["selecao"] as Selecao).limpar()
	_confere(not m.anel_no_raio(no_anel[0], no_anel[1]) and not m.iniciar_giro(no_anel[0], no_anel[1]), "sem peça selecionada: anel não pega")
	# Entradas inválidas.
	(d["selecao"] as Selecao).selecionar(d["peca"])
	_confere(not m.iniciar_giro(Vector3(NAN, 0.0, 5.0), Vector3(0.0, 0.0, -1.0)), "origem NaN: não começa giro")
	_confere(not m.iniciar_giro(Vector3(CENTRO.x + c, CENTRO.y, 5.0), Vector3.ZERO), "direção zero: não começa giro")
	_liberar(d)


func _giro_basico() -> void:
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var p: Peca = d["peca"]
	var c: float = m.scale.x
	var ini: Array = _no_angulo(CENTRO, 0.0, c)
	_confere(m.iniciar_giro(ini[0], ini[1]) and m.girando, "apertar no anel começa o giro")
	_confere(_perto(p.rotation.z, 0.0), "clicar no anel sem mexer o mouse não gira a peça")
	var r: Array = _no_angulo(CENTRO, 37.0, c)
	_confere(m.girar(r[0], r[1]), "mexer o mouse 37° gira a peça")
	_confere(_perto(p.rotation.z, 35.0 * GRAU), "37° do mouse viram 35° (passo de 5°): deu %s°" % [p.rotation.z / GRAU])
	_confere(p.rotation.x == 0.0 and p.rotation.y == 0.0, "só o giro em Z muda (X e Y ficam em zero)")
	_confere(p.position == Vector3(CENTRO.x, p.raio, CENTRO.z), "girar não muda a posição da peça")
	r = _no_angulo(CENTRO, 38.0, c)
	m.girar(r[0], r[1])
	_confere(_perto(p.rotation.z, 40.0 * GRAU), "38° do mouse viram 40°: deu %s°" % [p.rotation.z / GRAU])
	r = _no_angulo(CENTRO, 90.0, 2.0 * c) # a distância ao centro não importa, só o ângulo
	m.girar(r[0], r[1])
	_confere(_perto(p.rotation.z, 90.0 * GRAU), "mouse a 90° (mais longe do anel) leva a peça a 90°: deu %s°" % [p.rotation.z / GRAU])
	r = _no_angulo(CENTRO, -90.0, 0.5 * c)
	m.girar(r[0], r[1])
	_confere(_perto(p.rotation.z, -90.0 * GRAU), "mouse a −90° leva a peça a −90°: deu %s°" % [p.rotation.z / GRAU])
	_confere(not m.girar(r[0], r[1]), "o mesmo ponto de novo: nada muda, devolve false")
	m.terminar_giro()
	_confere(not m.girando and not m.girar(ini[0], ini[1]) and _perto(p.rotation.z, -90.0 * GRAU), "soltar termina o giro e a peça fica onde está")
	# Peça que começa girada: o giro parte do ângulo dela.
	p.rotation = Vector3(0.0, 0.0, 30.0 * GRAU)
	var s: Array = _no_angulo(CENTRO, 100.0, c)
	m.iniciar_giro(s[0], s[1])
	_confere(_perto(p.rotation.z, 30.0 * GRAU), "(preparo) começar o giro não mexe na peça")
	r = _no_angulo(CENTRO, 160.0, c) # mouse girou +60°
	m.girar(r[0], r[1])
	_confere(_perto(p.rotation.z, 90.0 * GRAU), "peça em 30° e mouse girando +60° leva a 90°: deu %s°" % [p.rotation.z / GRAU])
	_liberar(d)


func _giro_encaixe_e_volta() -> void:
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var p: Peca = d["peca"]
	var c: float = m.scale.x
	var ini: Array = _no_angulo(CENTRO, 0.0, c)
	m.iniciar_giro(ini[0], ini[1])
	# Ida e volta em muitos passos de 1°: ao voltar ao ponto de partida a peça volta a 0, sem erro acumulado.
	for g in range(1, 181):
		var r: Array = _no_angulo(CENTRO, float(g), c)
		m.girar(r[0], r[1])
	_confere(_perto(p.rotation.z, PI), "180 passos de 1° levam a peça a 180° (+π): deu %s°" % [p.rotation.z / GRAU])
	for g in range(179, -1, -1):
		var r2: Array = _no_angulo(CENTRO, float(g), c)
		m.girar(r2[0], r2[1])
	_confere(_perto(p.rotation.z, 0.0), "ida e volta ao ponto de partida volta a 0° sem erro: deu %s°" % [p.rotation.z / GRAU])
	# Volta pelo ±π: peça em 170°, mouse parte de 170° e vai a −170° (20° para o mesmo lado): peça em −170°.
	p.rotation = Vector3(0.0, 0.0, 170.0 * GRAU)
	var s: Array = _no_angulo(CENTRO, 170.0, c)
	m.iniciar_giro(s[0], s[1])
	var r3: Array = _no_angulo(CENTRO, -170.0, c)
	m.girar(r3[0], r3[1])
	_confere(_perto(p.rotation.z, -170.0 * GRAU), "passar do ±180° leva 170° a −170°: deu %s°" % [p.rotation.z / GRAU])
	# Dar a volta inteira (mouse com 350° de caminho acumulado, de 10° a 10°) deixa a peça igual.
	p.rotation = Vector3(0.0, 0.0, 0.0)
	var t0: Array = _no_angulo(CENTRO, 10.0, c)
	m.iniciar_giro(t0[0], t0[1])
	for g in [100.0, 200.0, 300.0, 370.0]:
		var rg: Array = _no_angulo(CENTRO, g, c)
		m.girar(rg[0], rg[1])
	_confere(_perto(p.rotation.z, 0.0), "uma volta inteira do mouse deixa a peça no ângulo de partida: deu %s°" % [p.rotation.z / GRAU])
	# Passo 0: sem encaixe. Passo de 10°.
	p.rotation = Vector3(0.0, 0.0, 0.0)
	m.passo_angulo = 0.0
	m.iniciar_giro(ini[0], ini[1])
	var u: Array = _no_angulo(CENTRO, 37.0, c)
	m.girar(u[0], u[1])
	_confere(_perto(p.rotation.z, 37.0 * GRAU), "passo 0 (sem encaixe): 37° ficam 37°: deu %s°" % [p.rotation.z / GRAU])
	m.passo_angulo = 10.0 * GRAU
	p.rotation = Vector3(0.0, 0.0, 0.0)
	m.iniciar_giro(ini[0], ini[1])
	m.girar(u[0], u[1])
	_confere(_perto(p.rotation.z, 40.0 * GRAU), "passo de 10°: 37° viram 40°: deu %s°" % [p.rotation.z / GRAU])
	# Determinismo: o mesmo caminho do mouse duas vezes dá a mesma peça.
	m.passo_angulo = Manipulacao.PASSO_ANGULO_PADRAO
	var resultados: Array = []
	for vez in 2:
		p.rotation = Vector3(0.0, 0.0, 12.0 * GRAU)
		m.iniciar_giro(ini[0], ini[1])
		for g in [33.0, 71.0, -20.0, 140.0, 88.0]:
			var rd: Array = _no_angulo(CENTRO, g, c)
			m.girar(rd[0], rd[1])
		resultados.append(p.rotation.z)
	_confere(resultados[0] == resultados[1], "o mesmo caminho do mouse duas vezes dá a mesma rotação")
	_liberar(d)


func _giro_limites() -> void:
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var p: Peca = d["peca"]
	var c: float = m.scale.x
	var ini: Array = _no_angulo(CENTRO, 0.0, c)
	m.iniciar_giro(ini[0], ini[1])
	var r: Array = _no_angulo(CENTRO, 60.0, c)
	m.girar(r[0], r[1])
	var parada: float = p.rotation.z
	_confere(_perto(parada, 60.0 * GRAU), "(preparo) peça a 60°")
	# Mouse em lugar recusado: a peça fica onde está.
	_confere(not m.girar(Vector3(CENTRO.x + c, CENTRO.y, CENTRO.z), Vector3(1.0, 0.0, 0.0)) and p.rotation.z == parada, "raio paralelo ao plano durante o giro: a peça não mexe")
	_confere(not m.girar(Vector3(CENTRO.x + c, CENTRO.y, 5.0), Vector3(0.0, 0.0, 1.0)) and p.rotation.z == parada, "plano atrás da câmera durante o giro: a peça não mexe")
	var no_centro: Array = _de_frente(CENTRO.x, CENTRO.y)
	_confere(not m.girar(no_centro[0], no_centro[1]) and p.rotation.z == parada, "mouse no centro durante o giro: a peça não mexe")
	_confere(not m.girar(Vector3(NAN, 0.0, 5.0), Vector3(0.0, 0.0, -1.0)) and p.rotation.z == parada, "entrada NaN durante o giro: a peça não mexe")
	_confere(m.girando, "mouse recusado não termina o giro")
	r = _no_angulo(CENTRO, 80.0, c)
	m.girar(r[0], r[1])
	_confere(_perto(p.rotation.z, 80.0 * GRAU), "depois do mouse recusado o giro continua do mesmo jeito: deu %s°" % [p.rotation.z / GRAU])
	_liberar(d)
	# Sem giro em andamento, `girar` não faz nada.
	d = _montar()
	m = d["manip"]
	p = d["peca"]
	_confere(not m.girar(r[0], r[1]) and p.rotation.z == 0.0, "sem giro em andamento, mexer o mouse não gira a peça")
	_liberar(d)


func _terminar() -> void:
	var s: Array
	var r: Array
	# Modo mover no meio do giro termina o giro.
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var p: Peca = d["peca"]
	var c: float = m.scale.x
	s = _no_angulo(CENTRO, 0.0, c)
	r = _no_angulo(CENTRO, 50.0, c)
	m.iniciar_giro(s[0], s[1])
	m.definir_modo(Manipulador.Modo.MOVER)
	_confere(not m.girando, "o modo mover termina o giro")
	_confere(not m.girar(r[0], r[1]) and _perto(p.rotation.z, 0.0), "depois do modo mover, mexer o mouse não gira a peça")
	_liberar(d)
	# Desmarcar no meio do giro.
	d = _montar()
	m = d["manip"]
	p = d["peca"]
	m.iniciar_giro(s[0], s[1])
	(d["selecao"] as Selecao).limpar()
	_confere(not m.girando, "desmarcar a peça termina o giro")
	_confere(not m.girar(r[0], r[1]) and _perto(p.rotation.z, 0.0), "depois de desmarcar, mexer o mouse não gira a peça")
	_liberar(d)
	# Trocar de peça no meio do giro: nenhuma das duas gira.
	d = _montar()
	m = d["manip"]
	p = d["peca"]
	var lista: ListaPecas = d["lista"]
	var outra := PecaCilindro.new()
	outra.position = Vector3(5.0, 0.15, 0.5)
	lista.adicionar(outra)
	m.iniciar_giro(s[0], s[1])
	(d["selecao"] as Selecao).selecionar(outra)
	_confere(not m.girando, "trocar de peça termina o giro")
	m.girar(r[0], r[1])
	_confere(_perto(p.rotation.z, 0.0) and _perto(outra.rotation.z, 0.0), "trocar de peça no meio: nenhuma das duas gira")
	_liberar(d)
	# Peça liberada (free) no meio do giro: termina sem erro e sem girar nada.
	d = _montar()
	m = d["manip"]
	p = d["peca"]
	lista = d["lista"]
	m.iniciar_giro(s[0], s[1])
	lista.remover(p.id)
	p.free()
	m.atualizar()
	_confere(not m.girando, "peça liberada no meio do giro: o giro termina")
	_confere(not m.girar(r[0], r[1]), "depois de liberar a peça, mexer o mouse não faz nada")
	_liberar(d)
	# `terminar_gesto` e `em_gesto` valem para o giro.
	d = _montar()
	m = d["manip"]
	m.iniciar_giro(s[0], s[1])
	_confere(m.em_gesto() and not m.arrastando, "giro em andamento conta como gesto")
	m.terminar_gesto()
	_confere(not m.em_gesto() and not m.girando, "terminar_gesto solta o anel")
	_liberar(d)
