extends RefCounted
## Check da 1.3a: seleção por raio, sem janela (o clique do mouse e o F na cena são conferidos à parte, com janela virtual).
## Confere: a conta do raio contra o cilindro (respostas de caderno e uma varredura de 108 direções), o raio com a
## transformação da peça (posição, giro, pai), entradas inválidas, a peça mais perto do raio e o estado de `Selecao`
## (selecionar, limpar, sinal `mudou`, peça removida, liberada ou trocada por `carregar`).

const R: float = 0.15 # m, raio do cilindro de caderno
const C: float = 0.10 # m, comprimento do cilindro de caderno (eixo em Z, de -5 cm a +5 cm)

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_raio_contra_cilindro()
	_varredura_de_direcoes()
	_peca_no_mundo()
	_peca_entradas_invalidas()
	_peca_base_e_enquadre()
	_peca_no_raio()
	_estado()
	_sinais()
	_lista_muda()
	_clique_no_raio()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float, tol: float = 1.0e-6) -> bool:
	return absf(a - b) <= tol


func _perto_v(a: Vector3, b: Vector3, tol: float = 1.0e-5) -> bool:
	return a.distance_to(b) <= tol


## Raio contra o cilindro de caderno (R, C) nas coordenadas da própria peça; esperado -1 = não toca.
func _raio(o: Vector3, d: Vector3, esperado: float, texto: String, r: float = R, c: float = C) -> void:
	var t: float = PecaCilindro.distancia_raio_cilindro(o, d, r, c)
	_confere(_perto(t, esperado), "raio (%s): origem %s direção %s deu %s, esperado %s" % [texto, o, d, t, esperado])


## Conta quantas vezes `mudou` foi emitido (o contador é o item 0 da lista devolvida).
func _contar(sel: Selecao) -> Array:
	var cont: Array = [0]
	sel.mudou.connect(func() -> void: cont[0] += 1)
	return cont


func _cilindro_em(lista: ListaPecas, x: float, y: float, z: float) -> PecaCilindro:
	var p := PecaCilindro.new()
	p.position = Vector3(x, y, z)
	_confere(lista.adicionar(p), "não entrou na lista (%s, %s, %s)" % [x, y, z])
	return p


# ---------------------------------------------------------------- conta do raio contra o cilindro

func _raio_contra_cilindro() -> void:
	# Tampas (planos z = ±5 cm, com x² + y² <= R²).
	_raio(Vector3(0, 0, 1), Vector3(0, 0, -1), 0.95, "tampa da frente")
	_raio(Vector3(0, 0, -1), Vector3(0, 0, 1), 0.95, "tampa de trás")
	_raio(Vector3(0.1, 0.1, 2), Vector3(0, 0, -1), 1.95, "paralelo ao eixo, dentro do raio (x²+y² = 0,02 <= 0,0225)")
	_raio(Vector3(0.11, 0.11, 2), Vector3(0, 0, -1), -1.0, "paralelo ao eixo, fora do raio (x²+y² = 0,0242 > 0,0225)")
	_raio(Vector3(0.149, 0, 1), Vector3(0, 0, -1), 0.95, "a 1 mm da borda da tampa, por dentro")
	_raio(Vector3(0.151, 0, 1), Vector3(0, 0, -1), -1.0, "a 1 mm da borda da tampa, por fora")
	# Lateral (x² + y² = R², com |z| <= 5 cm): o primeiro ponto, não o segundo.
	_raio(Vector3(1, 0, 0), Vector3(-1, 0, 0), 0.85, "lateral por +X")
	_raio(Vector3(-1, 0, 0), Vector3(1, 0, 0), 0.85, "lateral por -X")
	_raio(Vector3(0, 1, 0), Vector3(0, -1, 0), 0.85, "lateral por +Y")
	_raio(Vector3(0, -1, 0), Vector3(0, 1, 0), 0.85, "lateral por -Y")
	_raio(Vector3(1, 0, 0.03), Vector3(-1, 0, 0), 0.85, "lateral a 3 cm do meio")
	_raio(Vector3(1, 0, 0.049), Vector3(-1, 0, 0), 0.85, "lateral a 4,9 cm do meio (ainda dentro)")
	_raio(Vector3(1, 0, 0.051), Vector3(-1, 0, 0), -1.0, "5,1 cm do meio: passa por cima da lateral")
	_raio(Vector3(1, 0, -0.06), Vector3(-1, 0, 0), -1.0, "passa por baixo da lateral")
	_raio(Vector3(0.5, 0, 0.03), Vector3(-1, 0, -0.01), 0.35, "oblíquo que entra pela lateral")
	_raio(Vector3(0.5, 0, 0.04), Vector3(-1, 0, -0.2), 0.35, "entra pela lateral e sairia pela tampa: vale a lateral")
	# Direção sem módulo 1: t anda na escala da direção.
	_raio(Vector3(1, 0, 0), Vector3(-2, 0, 0), 0.425, "direção com módulo 2")
	# Erra.
	_raio(Vector3(1, 0.2, 0), Vector3(-1, 0, 0), -1.0, "passa ao lado (y = 20 cm)")
	_raio(Vector3(1, 0, 0), Vector3(1, 0, 0), -1.0, "aponta para longe (lateral)")
	_raio(Vector3(0, 0, 1), Vector3(0, 0, 1), -1.0, "aponta para longe (tampa)")
	_raio(Vector3(0, 0, 1), Vector3(0.1, 0, -1), 0.95, "oblíquo que entra pela tampa")
	_raio(Vector3(0, 0, 1), Vector3(0.2, 0, -1), -1.0, "oblíquo que passa por fora (x = 19 cm na tampa)")
	# Origem dentro: devolve a saída.
	_raio(Vector3(0, 0, 0), Vector3(1, 0, 0), 0.15, "de dentro para a lateral")
	_raio(Vector3(0, 0, 0), Vector3(0, 0, 1), 0.05, "de dentro para a tampa")
	_raio(Vector3(0, 0, 0), Vector3(0, 0, -1), 0.05, "de dentro para a outra tampa")
	# Outro tamanho (raio 1 m, comprimento 4 m) para não depender dos números do cilindro de teste.
	_raio(Vector3(5, 0, 0), Vector3(-1, 0, 0), 4.0, "grande: lateral", 1.0, 4.0)
	_raio(Vector3(0, 0, 5), Vector3(0, 0, -1), 3.0, "grande: tampa", 1.0, 4.0)
	_raio(Vector3(0, 3, 1.5), Vector3(0, -1, 0), 2.0, "grande: lateral a 1,5 m do meio", 1.0, 4.0)
	_raio(Vector3(0, 3, 2.5), Vector3(0, -1, 0), -1.0, "grande: acima do comprimento", 1.0, 4.0)


## Raios de 108 direções apontados para o centro: todos acertam, o ponto está na superfície e um pouquinho antes
## dele o raio ainda está fora (ou seja, é mesmo o primeiro toque).
func _varredura_de_direcoes() -> void:
	var meio: float = C * 0.5
	var ruins: int = 0
	var total: int = 0
	for ia in 12:
		for ie in range(-4, 5):
			var az: float = TAU * float(ia) / 12.0
			var el: float = float(ie) * PI / 8.0
			var u := Vector3(cos(el) * sin(az), sin(el), cos(el) * cos(az))
			var o: Vector3 = u * 3.0
			var d: Vector3 = -u
			var t: float = PecaCilindro.distancia_raio_cilindro(o, d, R, C)
			total += 1
			var bom: bool = t >= 0.0 and t < 3.0
			if bom:
				# Contas em double pelas componentes (o Vector3 do Godot guarda só 32 bits).
				var px: float = o.x + d.x * t
				var py: float = o.y + d.y * t
				var pz: float = o.z + d.z * t
				var rho2: float = px * px + py * py
				var na_lateral: bool = absf(rho2 - R * R) < 1.0e-9 and absf(pz) <= meio + 1.0e-9
				var na_tampa: bool = absf(absf(pz) - meio) < 1.0e-9 and rho2 <= R * R + 1.0e-9
				var ta: float = t - 1.0e-4
				var ax: float = o.x + d.x * ta
				var ay: float = o.y + d.y * ta
				var a_z: float = o.z + d.z * ta
				var antes_dentro: bool = absf(a_z) <= meio and ax * ax + ay * ay <= R * R
				bom = (na_lateral or na_tampa) and not antes_dentro
			if not bom:
				ruins += 1
	_confere(total == 108, "varredura: %d direções, esperado 108" % total)
	_confere(ruins == 0, "varredura: %d de %d direções erraram o cilindro ou acharam um ponto fora da superfície" % [ruins, total])


# ---------------------------------------------------------------- raio com a transformação da peça

func _peca_no_mundo() -> void:
	var c := PecaCilindro.new() # raio 15 cm, comprimento 10 cm, eixo em Z
	c.position = Vector3(1.8, 0.15, 0.5)
	_confere(_perto_v(c.centro_no_mundo(), Vector3(1.8, 0.15, 0.5)), "centro no mundo = posição (sem pai)")
	_confere(_perto(c.distancia_do_raio(Vector3(1.8, 0.15, 3.0), Vector3(0, 0, -1)), 2.45, 1.0e-5), "tampa: 3 m - 55 cm = 2,45 m")
	_confere(_perto(c.distancia_do_raio(Vector3(5, 0.15, 0.5), Vector3(-1, 0, 0)), 3.05, 1.0e-5), "lateral: 5 m - 1,95 m = 3,05 m")
	_confere(_perto(c.distancia_do_raio(Vector3(1.8, 0.15, 3.0), Vector3(0, 0, -10)), 2.45, 1.0e-5), "direção de módulo 10 dá a distância em m, não em passos")
	_confere(c.distancia_do_raio(Vector3(5, 0.5, 0.5), Vector3(-1, 0, 0)) < 0.0, "raio 35 cm acima do eixo erra")
	# Girar: eixo da peça vira X (giro de 90° em Y).
	c.rotation = Vector3(0, PI / 2.0, 0)
	_confere(_perto(c.distancia_do_raio(Vector3(5, 0.15, 0.5), Vector3(-1, 0, 0)), 3.15, 1.0e-5), "girada em Y: a tampa fica em x = 1,85 m")
	_confere(_perto(c.distancia_do_raio(Vector3(1.8, 5, 0.5), Vector3(0, -1, 0)), 4.7, 1.0e-5), "girada em Y: a lateral (topo) fica em y = 0,30 m")
	# Em pé: eixo vira Y (giro de 90° em X).
	c.rotation = Vector3(PI / 2.0, 0, 0)
	_confere(_perto(c.distancia_do_raio(Vector3(1.8, 5, 0.5), Vector3(0, -1, 0)), 4.8, 1.0e-5), "em pé: a tampa de cima fica em y = 0,20 m")
	_confere(c.distancia_do_raio(Vector3(1.8, 0.15, 3.0), Vector3(0, 0, -1)) > 0.0, "em pé: o raio de frente ainda toca a lateral")
	_confere(_perto(c.distancia_do_raio(Vector3(1.8, 0.15, 3.0), Vector3(0, 0, -1)), 2.35, 1.0e-5), "em pé: de frente toca a lateral em z = 0,65 m")
	c.free()

	# Com pai (a lista de peças fica na cena e pode ter posição e giro).
	var lista := ListaPecas.new()
	lista.position = Vector3(10, 0, 0)
	var p := PecaCilindro.new()
	p.position = Vector3(1, 0, 0)
	lista.adicionar(p)
	_confere(_perto_v(p.centro_no_mundo(), Vector3(11, 0, 0)), "centro com pai deslocado = (11; 0; 0)")
	_confere(_perto(p.distancia_do_raio(Vector3(11, 0, 5), Vector3(0, 0, -1)), 4.95, 1.0e-5), "pai deslocado: tampa a 4,95 m")
	_confere(p.distancia_do_raio(Vector3(1, 0, 5), Vector3(0, 0, -1)) < 0.0, "pai deslocado: o lugar antigo (sem o pai) não toca")
	lista.position = Vector3.ZERO
	lista.rotation = Vector3(0, PI / 2.0, 0) # (1; 0; 0) vira (0; 0; -1); o eixo Z da peça vira X
	_confere(_perto_v(p.centro_no_mundo(), Vector3(0, 0, -1)), "centro com pai girado 90° em Y = (0; 0; -1)")
	_confere(_perto(p.distancia_do_raio(Vector3(5, 0, -1), Vector3(-1, 0, 0)), 4.95, 1.0e-5), "pai girado: o eixo da peça aponta em X, tampa a 4,95 m")
	_confere(p.distancia_do_raio(Vector3(0, 0, 5), Vector3(0, 0, -1)) > 0.0, "pai girado: raio de frente toca a lateral")
	lista.free()


func _peca_entradas_invalidas() -> void:
	var c := PecaCilindro.new()
	var bons: Array = [Vector3(0, 0, 1), Vector3(0, 0, -1)]
	_confere(c.distancia_do_raio(bons[0], bons[1]) > 0.0, "controle: o raio bom toca")
	_confere(c.distancia_do_raio(Vector3(NAN, 0, 1), bons[1]) < 0.0, "origem NaN não toca")
	_confere(c.distancia_do_raio(Vector3(INF, 0, 1), bons[1]) < 0.0, "origem infinita não toca")
	_confere(c.distancia_do_raio(bons[0], Vector3(0, 0, NAN)) < 0.0, "direção NaN não toca")
	_confere(c.distancia_do_raio(bons[0], Vector3(0, -INF, 0)) < 0.0, "direção infinita não toca")
	_confere(c.distancia_do_raio(bons[0], Vector3.ZERO) < 0.0, "direção zero não toca")
	c.free()


func _peca_base_e_enquadre() -> void:
	var base := Peca.new()
	base.position = Vector3(1, 2, 3)
	_confere(_perto_v(base.centro_no_mundo(), Vector3(1, 2, 3)), "peça base: centro no mundo")
	_confere(base.distancia_do_raio(Vector3(1, 2, 9), Vector3(0, 0, -1)) < 0.0, "peça base não tem forma: nunca é tocada")
	_confere(_perto(base.raio_de_enquadre(), 0.05), "peça base: raio de enquadre de 5 cm")
	base.free()

	var c := PecaCilindro.new() # raio 15 cm, comprimento 10 cm
	_confere(_perto(c.raio_de_enquadre(), sqrt(0.025), 1.0e-9), "enquadre do cilindro 15 × 10 cm = √(0,15² + 0,05²) = 0,1581 m")
	_confere(c.definir_raio(0.5) and c.definir_comprimento(2.0), "controle: mudar as medidas")
	_confere(_perto(c.raio_de_enquadre(), sqrt(1.25), 1.0e-9), "enquadre do cilindro 50 cm × 2 m = √(0,5² + 1²) = 1,1180 m")
	# A esfera de enquadre passa exatamente pelo canto (a quina da tampa).
	_confere(_perto(Vector3(c.raio, 0, c.comprimento * 0.5).length(), c.raio_de_enquadre(), 1.0e-6), "o canto da tampa está na esfera de enquadre")
	c.free()


# ---------------------------------------------------------------- peça mais perto do raio

func _dois_em_fila(inverter: bool) -> void:
	var lista := ListaPecas.new()
	var a: PecaCilindro
	var b: PecaCilindro
	if inverter:
		b = _cilindro_em(lista, 0, 0, -1)
		a = _cilindro_em(lista, 0, 0, 0)
	else:
		a = _cilindro_em(lista, 0, 0, 0)
		b = _cilindro_em(lista, 0, 0, -1)
	var rotulo: String = "lista invertida" if inverter else "lista normal"
	_confere(Selecao.peca_no_raio(lista, Vector3(0, 0, 5), Vector3(0, 0, -1)) == a, "%s: de +Z vem primeiro a A" % rotulo)
	_confere(Selecao.peca_no_raio(lista, Vector3(0, 0, -5), Vector3(0, 0, 1)) == b, "%s: de -Z vem primeiro a B" % rotulo)
	_confere(Selecao.peca_no_raio(lista, Vector3(0, 0, -0.5), Vector3(0, 0, -1)) == b, "%s: entre as duas, olhando para -Z, só a B" % rotulo)
	_confere(Selecao.peca_no_raio(lista, Vector3(0, 0, 5), Vector3(0, 0, -10)) == a, "%s: direção de módulo 10 não muda a escolha" % rotulo)
	_confere(Selecao.peca_no_raio(lista, Vector3(3, 3, 5), Vector3(0, 0, -1)) == null, "%s: raio que não toca ninguém dá null" % rotulo)
	_confere(Selecao.peca_no_raio(lista, Vector3(0, 0, -5), Vector3(0, 0, -1)) == null, "%s: raio apontando para longe dá null" % rotulo)
	lista.free()


func _peca_no_raio() -> void:
	_dois_em_fila(false)
	_dois_em_fila(true)

	var vazia := ListaPecas.new()
	_confere(Selecao.peca_no_raio(vazia, Vector3(0, 0, 5), Vector3(0, 0, -1)) == null, "lista vazia: null")
	vazia.free()

	# Empate exato (duas peças no mesmo lugar): vale a primeira da lista.
	var lista := ListaPecas.new()
	var primeira: PecaCilindro = _cilindro_em(lista, 0, 0, 0)
	var segunda: PecaCilindro = _cilindro_em(lista, 0, 0, 0)
	_confere(Selecao.peca_no_raio(lista, Vector3(0, 0, 5), Vector3(0, 0, -1)) == primeira, "empate exato: a primeira da lista")
	_confere(segunda.id == primeira.id + 1, "controle: a segunda tem o id seguinte")
	lista.free()


# ---------------------------------------------------------------- estado da Selecao

func _estado() -> void:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var a: PecaCilindro = _cilindro_em(lista, 0, 0, 0)
	_confere(not sel.tem(), "começa sem seleção")
	_confere(sel.peca() == null, "começa com peca() null")
	_confere(sel.id() == 0, "começa com id 0")

	_confere(sel.selecionar(a), "selecionar a peça da lista dá true")
	_confere(sel.tem() and sel.peca() == a and sel.id() == a.id and a.id == 1, "selecionada: tem, é a peça e o id é 1")
	_confere(sel.selecionar(null), "selecionar(null) dá true")
	_confere(not sel.tem() and sel.id() == 0, "selecionar(null) limpa")

	# Peça que não está na lista não se seleciona (nem uma de outra lista com o mesmo id).
	var fora := PecaCilindro.new()
	_confere(not sel.selecionar(fora), "peça fora de qualquer lista: recusa")
	_confere(not sel.tem(), "peça recusada não fica selecionada")
	fora.free()
	var outra_lista := ListaPecas.new()
	var intrusa: PecaCilindro = _cilindro_em(outra_lista, 5, 5, 5)
	_confere(intrusa.id == a.id, "controle: a peça da outra lista tem o mesmo id (1)")
	_confere(not sel.selecionar(intrusa), "peça de outra lista com o mesmo id: recusa")
	_confere(not sel.tem(), "peça de outra lista recusada não fica selecionada")
	outra_lista.free()

	# Recusar não derruba uma seleção que já existia.
	_confere(sel.selecionar(a) and sel.tem(), "controle: selecionar de novo")
	var fora2 := PecaCilindro.new()
	_confere(not sel.selecionar(fora2), "recusa com seleção existente")
	_confere(sel.peca() == a, "a seleção anterior continua depois da recusa")
	fora2.free()

	# Sem lista (null): nunca seleciona, nunca quebra.
	var sem_lista := Selecao.new(null)
	_confere(not sem_lista.tem() and sem_lista.peca() == null and sem_lista.id() == 0, "sem lista: nada selecionado")
	_confere(not sem_lista.selecionar(a), "sem lista: recusa")
	_confere(sem_lista.selecionar(null), "sem lista: selecionar(null) é permitido")
	lista.free()


func _sinais() -> void:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var a: PecaCilindro = _cilindro_em(lista, 0, 0, 0)
	var b: PecaCilindro = _cilindro_em(lista, 0, 0, -1)
	var n: Array = _contar(sel)
	_confere(n[0] == 0, "controle: nenhum sinal no começo")
	sel.selecionar(a)
	_confere(n[0] == 1, "selecionar A: 1 sinal (deu %d)" % n[0])
	sel.selecionar(a)
	_confere(n[0] == 1, "selecionar A de novo: sem sinal (deu %d)" % n[0])
	sel.selecionar(b)
	_confere(n[0] == 2, "trocar para B: 1 sinal (total %d)" % n[0])
	sel.limpar()
	_confere(n[0] == 3, "limpar: 1 sinal (total %d)" % n[0])
	sel.limpar()
	sel.selecionar(null)
	_confere(n[0] == 3, "limpar sem nada selecionado: sem sinal (total %d)" % n[0])
	var fora := PecaCilindro.new()
	sel.selecionar(fora)
	_confere(n[0] == 3, "selecionar peça recusada: sem sinal (total %d)" % n[0])
	fora.free()
	lista.free()


func _lista_muda() -> void:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var a: PecaCilindro = _cilindro_em(lista, 0, 0, 0)
	var b: PecaCilindro = _cilindro_em(lista, 0, 0, -1)
	var n: Array = _contar(sel)

	# Entrar peça e sair outra peça não mexem na seleção.
	sel.selecionar(a)
	var antes: int = n[0]
	var c: PecaCilindro = _cilindro_em(lista, 0, 0, -2)
	_confere(sel.peca() == a and n[0] == antes, "entrar uma peça não mexe na seleção")
	var tirada_c: Peca = lista.remover(c.id)
	_confere(tirada_c == c and sel.peca() == a and n[0] == antes, "sair outra peça não mexe na seleção")
	c.free()

	# Remover a peça selecionada limpa sozinho, com 1 sinal; a peça que saiu não volta selecionada ao reentrar.
	var tirada: Peca = lista.remover(a.id)
	_confere(tirada == a, "controle: remover devolve a peça")
	_confere(not sel.tem() and sel.peca() == null and sel.id() == 0, "remover a selecionada limpa a seleção")
	_confere(n[0] == antes + 1, "remover a selecionada: 1 sinal (de %d para %d)" % [antes, n[0]])
	_confere(not sel.selecionar(a), "peça que saiu da lista não se seleciona")
	_confere(lista.adicionar(a), "controle: a peça volta para a lista")
	_confere(not sel.tem(), "peça que voltou à lista não volta selecionada")
	_confere(sel.selecionar(a) and sel.peca() == a, "depois de voltar, seleciona normalmente")

	# Peça liberada (free) com a seleção em cima: some da seleção, sem quebrar.
	sel.selecionar(b)
	b.free()
	_confere(not sel.tem() and sel.peca() == null and sel.id() == 0, "peça liberada: seleção vazia")
	_confere(sel.selecionar(a) and sel.id() == a.id, "depois da liberada, seleciona outra normalmente")

	# carregar troca as instâncias (mesmos ids): a seleção velha não vale mais.
	var id_antigo: int = a.id
	var antes_carregar: int = n[0]
	_confere(lista.carregar({"proximo_id": 99, "pecas": [{"tipo": "cilindro"}]}) != "", "controle: carregar com dados incompletos é recusado")
	_confere(sel.tem() and sel.id() == id_antigo and n[0] == antes_carregar, "carregar recusado deixa a seleção e não emite sinal")
	var d: Dictionary = lista.dados()
	_confere(lista.carregar(d) == "", "controle: carregar os próprios dados dá certo")
	_confere(not sel.tem() and sel.peca() == null, "carregar troca as peças: a seleção some")
	_confere(n[0] == antes_carregar + 1, "carregar: 1 sinal (de %d para %d)" % [antes_carregar, n[0]])
	var nova: Peca = lista.por_id(id_antigo)
	_confere(nova != null and sel.selecionar(nova) and sel.id() == id_antigo, "a peça nova (mesmo id) se seleciona")
	lista.free()


func _clique_no_raio() -> void:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var a: PecaCilindro = _cilindro_em(lista, 0, 0, 0)
	var b: PecaCilindro = _cilindro_em(lista, 0, 0, -1)
	var n: Array = _contar(sel)

	_confere(sel.escolher_no_raio(Vector3(0, 0, 5), Vector3(0, 0, -1)) == a, "clique em A devolve A")
	_confere(sel.peca() == a and n[0] == 1, "clique em A seleciona A, 1 sinal")
	_confere(sel.escolher_no_raio(Vector3(0, 0, 5), Vector3(0, 0, -1)) == a and n[0] == 1, "clicar de novo em A: continua A, sem sinal novo")
	_confere(sel.escolher_no_raio(Vector3(0, 0, -5), Vector3(0, 0, 1)) == b, "clique do outro lado devolve B")
	_confere(sel.peca() == b and n[0] == 2, "clique em B troca para B, 1 sinal")
	_confere(sel.escolher_no_raio(Vector3(3, 3, 5), Vector3(0, 0, -1)) == null, "clique no vazio devolve null")
	_confere(not sel.tem() and n[0] == 3, "clique no vazio desmarca, 1 sinal")
	_confere(sel.escolher_no_raio(Vector3(3, 3, 5), Vector3(0, 0, -1)) == null and n[0] == 3, "clique no vazio sem seleção: sem sinal")
	sel.selecionar(a)
	_confere(sel.escolher_no_raio(Vector3(NAN, 0, 5), Vector3(0, 0, -1)) == null and not sel.tem(), "raio inválido não quebra e desmarca")
	lista.free()
