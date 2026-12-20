extends RefCounted
## Check da 1.4b-2, sem janela: clicar numa seta e arrastar a peça pelo eixo (`Manipulador`).
## Confere: `parametro_no_eixo` (respostas de caderno, raio inclinado, paralelo, entradas inválidas), `eixo_no_raio`
## (ponta e meio da seta pegam, centro da peça e fora da ponta não, folga, raio quase paralelo, raio que vai para
## trás, duas setas, modo girar e sem seleção), `iniciar_arrasto` e `arrastar` (deslocamento com encaixe de 1 cm, só
## o eixo da seta muda, volta ao ponto de partida sem erro acumulado, passo 0 e 0,1 m, raio em perspectiva, limite de
## posição, raio paralelo) e `terminar_arrasto` (soltar, trocar a peça, desmarcar, modo girar, peça liberada).
## Cena de teste: cilindro de 15 cm de raio em (1,8; 0,15; 0,5) m, seta de 25,3 cm, trecho clicável de 5,06 a 25,3 cm.

var _erros: Array = []

const CENTRO: Vector3 = Vector3(1.8, 0.15, 0.5)
## Raio da ponta da seta = 7% de 0,252982 m.
const TOLERANCIA: float = 0.0177087


func rodar() -> Array:
	_erros = []
	_projecao()
	_pegar_a_seta()
	_arrasto_basico()
	_arrasto_encaixe()
	_arrasto_perspectiva()
	_arrasto_limites()
	_soltar()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float, tol: float = 1.0e-6) -> bool:
	return absf(a - b) <= tol


func _perto_v(a: Vector3, b: Vector3, tol: float = 1.0e-6) -> bool:
	return a.distance_to(b) <= tol


func _montar() -> Dictionary:
	var lista := ListaPecas.new()
	var p := PecaCilindro.new()
	p.position = Vector3(1.8, p.raio, 0.5)
	lista.adicionar(p)
	var sel := Selecao.new(lista)
	var manip := Manipulador.new(sel)
	sel.selecionar(p)
	return {"lista": lista, "peca": p, "selecao": sel, "manip": manip}


func _liberar(d: Dictionary) -> void:
	(d["manip"] as Manipulador).free()
	(d["lista"] as ListaPecas).free()


## Raio de cima para baixo (direção -Y) que passa por (x, z).
func _de_cima(x: float, z: float) -> Array:
	return [Vector3(x, 5.0, z), Vector3.DOWN]


## Raio de frente para trás (direção -Z) que passa por (x, y).
func _de_frente(x: float, y: float) -> Array:
	return [Vector3(x, y, 5.0), Vector3.FORWARD]


func _eixo(m: Manipulador, r: Array, folga: float = 0.0) -> int:
	return m.eixo_no_raio(r[0], r[1], folga)


func _projecao() -> void:
	var X: Vector3 = Vector3.RIGHT
	var s: float = Manipulador.parametro_no_eixo(Vector3(3.0, 0.0, 5.0), Vector3.FORWARD, Vector3.ZERO, X)
	_confere(_perto(s, 3.0), "raio reto sobre x = 3 dá s = 3 (deu %s)" % [str(s)])
	s = Manipulador.parametro_no_eixo(Vector3(3.0, 2.0, 5.0), Vector3.FORWARD, Vector3.ZERO, X)
	_confere(_perto(s, 3.0), "altura do raio não muda s (deu %s)" % [str(s)])
	# Caderno: raio de (0, 0, 5) na direção (1, 0, -1) cruza o eixo X em x = 5.
	s = Manipulador.parametro_no_eixo(Vector3(0.0, 0.0, 5.0), Vector3(1.0, 0.0, -1.0), Vector3.ZERO, X)
	_confere(_perto(s, 5.0, 1.0e-5), "raio inclinado de 45° cruza o eixo em s = 5 (deu %s)" % [str(s)])
	# O mesmo, com a direção sem normalizar e com o eixo fora da origem e de comprimento 2.
	s = Manipulador.parametro_no_eixo(Vector3(0.0, 0.0, 5.0), Vector3(10.0, 0.0, -10.0), Vector3(-1.0, 0.0, 0.0), Vector3(2.0, 0.0, 0.0))
	_confere(_perto(s, 6.0, 1.0e-5), "ponto de partida do eixo conta: s = 6 a partir de x = -1 (deu %s)" % [str(s)])
	# Raios paralelos (vista ortográfica) com origens diferentes: a diferença de s é o deslocamento do mouse.
	var a: float = Manipulador.parametro_no_eixo(Vector3(2.0, 5.0, 0.5), Vector3.DOWN, CENTRO, X)
	var b: float = Manipulador.parametro_no_eixo(Vector3(2.35, 5.0, 0.5), Vector3.DOWN, CENTRO, X)
	_confere(_perto(a, 0.2) and _perto(b - a, 0.35), "raios paralelos: s = 0,2 e depois +0,35 (deu %s e %s)" % [str(a), str(b - a)])
	# Paralelo ao eixo, quase paralelo (cosseno 0,99) e inválidos dão NAN.
	_confere(is_nan(Manipulador.parametro_no_eixo(Vector3(0.0, 1.0, 0.0), X, Vector3.ZERO, X)), "raio paralelo ao eixo: NAN")
	_confere(is_nan(Manipulador.parametro_no_eixo(Vector3(0.0, 1.0, 0.0), Vector3(0.99, 0.141, 0.0), Vector3.ZERO, X)), "raio quase paralelo (cosseno 0,99): NAN")
	_confere(not is_nan(Manipulador.parametro_no_eixo(Vector3(0.0, 1.0, 0.0), Vector3(0.9, 0.436, 0.0), Vector3.ZERO, X)), "raio a 26° do eixo (cosseno 0,9) ainda projeta")
	_confere(is_nan(Manipulador.parametro_no_eixo(Vector3(NAN, 0.0, 5.0), Vector3.FORWARD, Vector3.ZERO, X)), "origem NaN: NAN")
	_confere(is_nan(Manipulador.parametro_no_eixo(Vector3(0.0, INF, 5.0), Vector3.FORWARD, Vector3.ZERO, X)), "origem infinita: NAN")
	_confere(is_nan(Manipulador.parametro_no_eixo(Vector3(0.0, 0.0, 5.0), Vector3.ZERO, Vector3.ZERO, X)), "direção zero: NAN")
	_confere(is_nan(Manipulador.parametro_no_eixo(Vector3(0.0, 0.0, 5.0), Vector3.FORWARD, Vector3.ZERO, Vector3.ZERO)), "eixo zero: NAN")
	_confere(is_nan(Manipulador.parametro_no_eixo(Vector3(0.0, 0.0, 5.0), Vector3.FORWARD, Vector3(NAN, 0.0, 0.0), X)), "ponto NaN: NAN")


func _pegar_a_seta() -> void:
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var L: float = m.scale.x
	_confere(_perto(L, 0.252982, 1.0e-5) and _perto_v(m.position, CENTRO), "(preparo) seta de 25,3 cm no centro da peça")
	# Olhando de cima (-Y): X e Z aparecem de lado, Y aponta para a câmera.
	_confere(_eixo(m, _de_cima(CENTRO.x + 0.2, CENTRO.z)) == 0, "de cima, 20 cm à direita do centro: seta X")
	_confere(_eixo(m, _de_cima(CENTRO.x + L, CENTRO.z)) == 0, "de cima, na ponta da seta X: seta X")
	_confere(_eixo(m, _de_cima(CENTRO.x, CENTRO.z + 0.2)) == 2, "de cima, 20 cm à frente do centro: seta Z")
	_confere(_eixo(m, _de_cima(CENTRO.x - 0.2, CENTRO.z)) == -1, "o lado negativo do eixo não tem seta (só a metade positiva)")
	_confere(_eixo(m, _de_cima(CENTRO.x, CENTRO.z)) == -1, "de cima, no centro da peça: nenhuma (a seta Y aponta para a câmera)")
	# O centro da peça de frente também não pega: o clique no meio continua sendo da seleção.
	_confere(_eixo(m, _de_frente(CENTRO.x, CENTRO.y)) == -1, "de frente, no centro da peça: nenhuma (o clique é da seleção)")
	_confere(_eixo(m, _de_frente(CENTRO.x, CENTRO.y + 0.2)) == 1, "de frente, 20 cm acima do centro: seta Y")
	_confere(_eixo(m, _de_frente(CENTRO.x + 0.2, CENTRO.y)) == 0, "de frente, 20 cm à direita: seta X")
	# Começo do trecho clicável (20% do comprimento = 5,06 cm): dentro da tolerância de 1,77 cm do começo.
	var inicio: float = 0.2 * L
	_confere(_eixo(m, _de_cima(CENTRO.x + inicio - 0.015, CENTRO.z)) == 0, "1,5 cm antes do começo do trecho clicável ainda pega")
	_confere(_eixo(m, _de_cima(CENTRO.x + inicio - 0.025, CENTRO.z)) == -1, "2,5 cm antes do começo do trecho clicável não pega")
	_confere(_eixo(m, _de_cima(CENTRO.x + inicio - 0.025, CENTRO.z), 0.01) == 0, "a folga de 1 cm faz pegar a 2,5 cm do começo")
	_confere(_eixo(m, _de_cima(CENTRO.x + inicio - 0.025, CENTRO.z), -5.0) == -1, "folga negativa conta como zero")
	_confere(_eixo(m, _de_cima(CENTRO.x + 0.2, CENTRO.z + 0.015), -0.01) == 0, "folga negativa não encolhe a tolerância: 1,5 cm ao lado ainda pega")
	# Largura: o cone tem raio de 7% (1,77 cm); a seta pega a 1,5 cm do lado e não a 2 cm.
	_confere(_eixo(m, _de_cima(CENTRO.x + 0.2, CENTRO.z + 0.015)) == 0, "1,5 cm ao lado da seta pega")
	_confere(_eixo(m, _de_cima(CENTRO.x + 0.2, CENTRO.z + 0.02)) == -1, "2 cm ao lado da seta não pega")
	# Depois da ponta.
	_confere(_eixo(m, _de_cima(CENTRO.x + L + 0.015, CENTRO.z)) == 0, "1,5 cm depois da ponta ainda pega")
	_confere(_eixo(m, _de_cima(CENTRO.x + L + 0.025, CENTRO.z)) == -1, "2,5 cm depois da ponta não pega")
	# Raio inclinado de 30° (de baixo para cima, para não cruzar também a seta X) apontando para a seta Y: pega.
	var dir: Vector3 = Vector3(0.5, 0.866025, 0.0).normalized()
	var alvo: Vector3 = CENTRO + Vector3(0.0, 0.2, 0.0)
	_confere(m.eixo_no_raio(alvo - dir * 5.0, dir) == 1, "raio inclinado de 30° para a seta Y pega")
	# Quase paralelo à seta Y (cosseno 0,99): a seta não pega.
	var quase: Vector3 = Vector3(0.141, 0.99, 0.0).normalized()
	_confere(m.eixo_no_raio(alvo - quase * 5.0, quase) == -1, "raio quase paralelo à seta Y não pega")
	# O raio só vai para a frente: o mesmo ponto, de costas, não pega.
	_confere(m.eixo_no_raio(Vector3(CENTRO.x + 0.2, -5.0, CENTRO.z), Vector3.DOWN) == -1, "raio que se afasta da seta não pega")
	# Duas setas ao alcance: pega a que o raio passa mais perto (Z a 10 cm do raio, X a 12 cm).
	_confere(_eixo(m, _de_cima(CENTRO.x + 0.1, CENTRO.z + 0.12), 0.2) == 2, "duas setas ao alcance: a mais perto (Z)")
	_confere(_eixo(m, _de_cima(CENTRO.x + 0.12, CENTRO.z + 0.1), 0.2) == 0, "duas setas ao alcance: a mais perto (X)")
	# Entradas inválidas.
	_confere(m.eixo_no_raio(Vector3(NAN, 5.0, 0.5), Vector3.DOWN) == -1, "origem NaN: nenhuma")
	_confere(m.eixo_no_raio(Vector3(2.0, 5.0, 0.5), Vector3.ZERO) == -1, "direção zero: nenhuma")
	_confere(m.eixo_no_raio(Vector3(2.0, 5.0, 0.5), Vector3(0.0, -INF, 0.0)) == -1, "direção infinita: nenhuma")
	# Modo girar e sem seleção: as setas não pegam nada.
	m.definir_modo(Manipulador.Modo.GIRAR)
	_confere(_eixo(m, _de_cima(CENTRO.x + 0.2, CENTRO.z)) == -1, "no modo girar a seta não pega")
	_confere(not m.iniciar_arrasto(Vector3(CENTRO.x + 0.2, 5.0, CENTRO.z), Vector3.DOWN) and not m.arrastando, "no modo girar não começa arrasto")
	m.definir_modo(Manipulador.Modo.MOVER)
	(d["selecao"] as Selecao).limpar()
	_confere(_eixo(m, _de_cima(CENTRO.x + 0.2, CENTRO.z)) == -1, "sem seleção a seta não pega")
	_confere(not m.iniciar_arrasto(Vector3(CENTRO.x + 0.2, 5.0, CENTRO.z), Vector3.DOWN) and not m.arrastando, "sem seleção não começa arrasto")
	_liberar(d)


func _arrasto_basico() -> void:
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var p: Peca = d["peca"]
	var inicio: Vector3 = p.position
	_confere(not m.arrastando and m.eixo_do_arrasto() == -1, "(preparo) sem arrasto no começo")
	# Clique fora da seta: não pega e não começa nada.
	_confere(not m.iniciar_arrasto(Vector3(CENTRO.x, 5.0, CENTRO.z + 1.0), Vector3.DOWN) and not m.arrastando, "clique fora das setas não começa arrasto")
	# Clique na seta X (de cima, a 20 cm do centro): pega; a peça só se mexe quando o mouse mexe.
	var r: Array = _de_cima(CENTRO.x + 0.2, CENTRO.z)
	_confere(m.iniciar_arrasto(r[0], r[1]), "clique na seta X começa o arrasto")
	_confere(m.arrastando and m.eixo_do_arrasto() == 0, "arrastando pelo eixo X")
	_confere(_perto_v(p.position, inicio, 0.0), "só clicar não mexe na peça")
	_confere(not m.arrastar(r[0], r[1]), "o mouse no mesmo lugar não mexe na peça")
	# Mouse 10 cm para a direita: a peça anda 10 cm em X e só em X.
	var r2: Array = _de_cima(CENTRO.x + 0.3, CENTRO.z)
	_confere(m.arrastar(r2[0], r2[1]), "mouse 10 cm à direita move a peça")
	_confere(_perto(p.position.x, 1.9) and p.position.y == inicio.y and p.position.z == inicio.z, "a peça foi para x = 1,9 m, y e z iguais (%s)" % [str(p.position)])
	_confere(not m.arrastar(r2[0], r2[1]), "o mesmo ponto de novo não muda nada")
	# Mouse 20 cm para a esquerda do ponto de partida (o mouse partiu de x = 2,0): x = 1,6.
	_confere(m.arrastar(r[0], r[1]) and _perto(p.position.x, 1.8), "voltar o mouse ao ponto de partida leva a peça a x = 1,8")
	var r4: Array = _de_cima(CENTRO.x, CENTRO.z)
	_confere(m.arrastar(r4[0], r4[1]) and _perto(p.position.x, 1.6), "mouse 20 cm à esquerda do ponto de partida: x = 1,6 (%s)" % [str(p.position.x)])
	# A seta acompanha a peça quando a tela atualiza.
	m.atualizar()
	_confere(_perto_v(m.position, p.centro_no_mundo()), "a seta acompanha a peça movida")
	# Soltar: a peça fica onde está.
	var onde: Vector3 = p.position
	m.terminar_arrasto()
	_confere(not m.arrastando and m.eixo_do_arrasto() == -1, "soltar termina o arrasto")
	_confere(not m.arrastar(r2[0], r2[1]) and _perto_v(p.position, onde, 0.0), "mexer o mouse sem arrasto não move a peça")
	m.atualizar()
	# Seta Y (de frente): sobe 20 cm.
	var f: Array = _de_frente(p.position.x, p.position.y + 0.2)
	_confere(m.iniciar_arrasto(f[0], f[1]) and m.eixo_do_arrasto() == 1, "clique na seta Y começa o arrasto em Y")
	var f2: Array = _de_frente(p.position.x, p.position.y + 0.4)
	_confere(m.arrastar(f2[0], f2[1]) and _perto(p.position.y, 0.35), "arrastar 20 cm para cima: y = 0,35 (%s)" % [str(p.position.y)])
	_confere(_perto(p.position.x, 1.6) and p.position.z == inicio.z, "arrastar em Y não mexe em x nem em z")
	m.terminar_arrasto()
	# Seta Z (de cima): 30 cm para a frente.
	var c: Array = _de_cima(p.position.x, p.position.z + 0.2)
	_confere(m.iniciar_arrasto(c[0], c[1]) and m.eixo_do_arrasto() == 2, "clique na seta Z começa o arrasto em Z")
	var c2: Array = _de_cima(p.position.x, p.position.z + 0.5)
	_confere(m.arrastar(c2[0], c2[1]) and _perto(p.position.z, 0.8), "arrastar 30 cm para a frente: z = 0,8 (%s)" % [str(p.position.z)])
	m.terminar_arrasto()
	_liberar(d)


func _arrasto_encaixe() -> void:
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var p: Peca = d["peca"]
	_confere(_perto(m.passo_posicao, 0.01), "o passo padrão da posição é 1 cm")
	var r: Array = _de_cima(CENTRO.x + 0.2, CENTRO.z)
	_confere(m.iniciar_arrasto(r[0], r[1]), "(preparo) pegou a seta X")
	# 4 mm: menos de meio passo, a peça fica; 6 mm: vai para o próximo centímetro.
	var a: Array = _de_cima(CENTRO.x + 0.204, CENTRO.z)
	_confere(not m.arrastar(a[0], a[1]) and _perto(p.position.x, 1.8), "4 mm de mouse: menos de meio passo, a peça fica")
	var b: Array = _de_cima(CENTRO.x + 0.206, CENTRO.z)
	_confere(m.arrastar(b[0], b[1]) and _perto(p.position.x, 1.81), "6 mm de mouse: a peça vai para x = 1,81 (%s)" % [str(p.position.x)])
	# Sem erro acumulado: 200 movimentos pequenos e a volta ao ponto de partida deixam x = 1,8 exato.
	for i in 200:
		var t: Array = _de_cima(CENTRO.x + 0.2 + 0.0013 * float(i % 37), CENTRO.z)
		m.arrastar(t[0], t[1])
	m.arrastar(r[0], r[1])
	_confere(_perto(p.position.x, 1.8, 1.0e-6), "depois de 200 movimentos e a volta, x = 1,8 (%s)" % [str(p.position.x)])
	# Sem encaixe (passo 0): segue o mouse ao milímetro.
	m.passo_posicao = 0.0
	var s: Array = _de_cima(CENTRO.x + 0.2123, CENTRO.z)
	_confere(m.arrastar(s[0], s[1]) and _perto(p.position.x, 1.8123, 1.0e-6), "passo 0: 12,3 mm de mouse = x = 1,8123 (%s)" % [str(p.position.x)])
	# Passo de 10 cm: 0,26 m de mouse = 1,8 + 0,26 = 2,06 encaixa em 2,1.
	m.passo_posicao = 0.1
	var g: Array = _de_cima(CENTRO.x + 0.46, CENTRO.z)
	_confere(m.arrastar(g[0], g[1]) and _perto(p.position.x, 2.1, 1.0e-6), "passo de 10 cm: x = 2,1 (%s)" % [str(p.position.x)])
	m.terminar_arrasto()
	_liberar(d)


## Raio em perspectiva (todos saem do mesmo ponto, como a câmera): mirar um ponto do eixo move a peça até ele.
func _arrasto_perspectiva() -> void:
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var p: Peca = d["peca"]
	var olho: Vector3 = Vector3(3.5, 3.0, 4.0)
	var da: Vector3 = Vector3(CENTRO.x + 0.2, CENTRO.y, CENTRO.z) - olho
	_confere(m.iniciar_arrasto(olho, da.normalized(), 0.0), "perspectiva: clique mirando a seta X pega")
	var ate: Vector3 = Vector3(CENTRO.x + 0.45, CENTRO.y, CENTRO.z) - olho
	_confere(m.arrastar(olho, ate.normalized()) and _perto(p.position.x, 2.05, 1.0e-5), "perspectiva: mirar x = 2,25 leva a peça a x = 2,05 (%s)" % [str(p.position.x)])
	# Mirar um ponto fora do eixo (acima dele): a projeção no eixo manda; a peça vai até o ponto do eixo mais perto do raio.
	var fora: Vector3 = Vector3(CENTRO.x + 0.45, CENTRO.y + 0.3, CENTRO.z) - olho
	var antes: float = p.position.x
	m.arrastar(olho, fora.normalized())
	_confere(is_finite(p.position.x) and absf(p.position.x - antes) < 1.0, "perspectiva: mirar fora do eixo dá uma posição finita e próxima (%s)" % [str(p.position.x)])
	_confere(p.position.y == CENTRO.y and p.position.z == CENTRO.z, "perspectiva: y e z não mudam")
	m.terminar_arrasto()
	_liberar(d)


func _arrasto_limites() -> void:
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var p: Peca = d["peca"]
	var r: Array = _de_cima(CENTRO.x + 0.2, CENTRO.z)
	_confere(m.iniciar_arrasto(r[0], r[1]), "(preparo) pegou a seta X")
	# Raio quase paralelo ao eixo durante o arrasto: a peça fica onde está.
	var antes: Vector3 = p.position
	var paralelo: Vector3 = Vector3(0.995, -0.1, 0.0).normalized()
	_confere(not m.arrastar(Vector3(0.0, 1.0, 0.5), paralelo) and _perto_v(p.position, antes, 0.0), "raio quase paralelo ao eixo: a peça fica onde está")
	_confere(not m.arrastar(Vector3(NAN, 5.0, 0.5), Vector3.DOWN) and _perto_v(p.position, antes, 0.0), "origem NaN: a peça fica onde está")
	_confere(not m.arrastar(Vector3(2.0, 5.0, 0.5), Vector3.ZERO) and _perto_v(p.position, antes, 0.0), "direção zero: a peça fica onde está")
	_confere(m.arrastando, "raios ruins não encerram o arrasto")
	# A peça anda 10 cm; depois o mouse vai a 20 km: além do limite de posição ela fica onde está (não pula de
	# volta ao ponto de partida e não passa do limite).
	var meio: Array = _de_cima(CENTRO.x + 0.3, CENTRO.z)
	_confere(m.arrastar(meio[0], meio[1]) and _perto(p.position.x, 1.9), "(preparo) a peça andou 10 cm")
	antes = p.position
	var longe: Array = _de_cima(CENTRO.x + 20000.0, CENTRO.z)
	_confere(not m.arrastar(longe[0], longe[1]) and _perto_v(p.position, antes, 0.0), "mouse além do limite de 10 km: a peça fica onde está (%s)" % [str(p.position)])
	# Mouse que leva a peça a x = 10.000,008 m: o encaixe de 1 cm daria 10.000,01, além do limite. A peça fica onde
	# está (a margem de um passo na guarda), em vez de a conta recusar e a peça pular de volta ao ponto de partida.
	var colado: Array = _de_cima(CENTRO.x + 0.2 + (10000.008 - 1.8), CENTRO.z)
	_confere(not m.arrastar(colado[0], colado[1]) and _perto_v(p.position, antes, 0.0), "mouse que levaria a peça a 10.000,008 m: ela fica onde está (%s)" % [str(p.position)])
	# Perto do limite: ainda anda até um passo antes dele e nunca passa.
	var perto: Array = _de_cima(CENTRO.x + 9990.0, CENTRO.z)
	m.arrastar(perto[0], perto[1])
	_confere(absf(p.position.x) <= Peca.LIMITE_POSICAO and _perto(p.position.x, 9991.6, 0.011), "perto do limite a peça anda e não passa (%s)" % [str(p.position.x)])
	m.terminar_arrasto()
	m.atualizar() # a seta acompanha a peça (no jogo, a cada quadro)
	# Arrasto no sentido negativo até o limite negativo.
	var r2: Array = _de_cima(p.position.x + 0.2, p.position.z)
	_confere(m.iniciar_arrasto(r2[0], r2[1]), "(preparo) pegou a seta X longe da origem")
	var neg: Array = _de_cima(p.position.x + 0.2 - 30000.0, p.position.z)
	var antes2: Vector3 = p.position
	_confere(not m.arrastar(neg[0], neg[1]) and _perto_v(p.position, antes2, 0.0), "mouse além do limite negativo: a peça fica onde está")
	m.terminar_arrasto()
	_liberar(d)


func _soltar() -> void:
	var r: Array = _de_cima(CENTRO.x + 0.2, CENTRO.z)
	var r2: Array = _de_cima(CENTRO.x + 0.3, CENTRO.z)
	# Desmarcar a peça no meio do arrasto termina o arrasto.
	var d: Dictionary = _montar()
	var m: Manipulador = d["manip"]
	var p: Peca = d["peca"]
	m.iniciar_arrasto(r[0], r[1])
	(d["selecao"] as Selecao).limpar()
	_confere(not m.arrastando, "desmarcar a peça termina o arrasto")
	_confere(not m.arrastar(r2[0], r2[1]) and _perto(p.position.x, 1.8), "depois de desmarcar, mexer o mouse não move a peça")
	_liberar(d)
	# Modo girar no meio do arrasto termina o arrasto.
	d = _montar()
	m = d["manip"]
	p = d["peca"]
	m.iniciar_arrasto(r[0], r[1])
	m.definir_modo(Manipulador.Modo.GIRAR)
	_confere(not m.arrastando, "o modo girar termina o arrasto")
	_confere(not m.arrastar(r2[0], r2[1]) and _perto(p.position.x, 1.8), "no modo girar, mexer o mouse não move a peça")
	_liberar(d)
	# Trocar de peça no meio do arrasto: o arrasto termina e a segunda peça não se mexe.
	d = _montar()
	m = d["manip"]
	p = d["peca"]
	var lista: ListaPecas = d["lista"]
	var outra := PecaCilindro.new()
	outra.position = Vector3(5.0, 0.15, 0.5)
	lista.adicionar(outra)
	m.iniciar_arrasto(r[0], r[1])
	(d["selecao"] as Selecao).selecionar(outra)
	_confere(not m.arrastando, "trocar de peça termina o arrasto")
	m.arrastar(r2[0], r2[1])
	_confere(_perto(p.position.x, 1.8) and _perto(outra.position.x, 5.0), "trocar de peça no meio: nenhuma das duas se mexe")
	_liberar(d)
	# Peça liberada com `free` no meio do arrasto: termina sem erro.
	d = _montar()
	m = d["manip"]
	p = d["peca"]
	lista = d["lista"]
	m.iniciar_arrasto(r[0], r[1])
	lista.remover(p.id)
	p.free()
	m.atualizar()
	_confere(not m.arrastando, "peça liberada termina o arrasto")
	_confere(not m.arrastar(r2[0], r2[1]), "peça liberada: mexer o mouse não faz nada")
	_liberar(d)
	# Começar um arrasto novo termina o anterior; um clique que erra também.
	d = _montar()
	m = d["manip"]
	m.iniciar_arrasto(r[0], r[1])
	var y: Array = _de_frente(CENTRO.x, CENTRO.y + 0.2)
	_confere(m.iniciar_arrasto(y[0], y[1]) and m.eixo_do_arrasto() == 1, "pegar outra seta troca o eixo do arrasto")
	_confere(not m.iniciar_arrasto(Vector3(0.0, 5.0, 0.0), Vector3.DOWN) and not m.arrastando, "um clique que erra as setas termina o arrasto anterior")
	_liberar(d)
	# Sem peça na seleção, `terminar_arrasto` e `arrastar` não fazem nada nem dão erro.
	var m2 := Manipulador.new(null)
	m2.terminar_arrasto()
	_confere(not m2.arrastando and not m2.arrastar(r[0], r[1]) and not m2.iniciar_arrasto(r[0], r[1]), "manipulador sem seleção: nada pega nem arrasta")
	m2.free()
