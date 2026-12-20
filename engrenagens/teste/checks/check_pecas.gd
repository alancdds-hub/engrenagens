extends RefCounted
## Check da 1.1: peça base, cilindro de teste e lista de peças.
## Confere ids, tipo por nome, dados salváveis (ida e volta, inclusive por JSON), validação sem mudar nada,
## troca atômica da lista, geometria do cilindro (eixo em Z) e os sinais.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_cilindro_basico()
	_cilindro_limites()
	_dados_ida_e_volta()
	_validacao_nao_muda_nada()
	_lista_ids()
	_lista_recusas()
	_lista_remover()
	_lista_ida_e_volta()
	_lista_carregar_com_erro()
	_lista_substitui()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float, tol: float = 1.0e-6) -> bool:
	return absf(a - b) <= tol


# ---------- cilindro ----------

func _cilindro_basico() -> void:
	var c := PecaCilindro.new()
	_confere(c.tipo == "cilindro", "tipo do cilindro: %s" % c.tipo)
	_confere(c.id == 0, "peça nova deve ter id 0, tem %d" % c.id)
	_confere(c.nome == "", "peça nova deve ter nome vazio")
	_confere(_perto(c.raio, 0.15) and _perto(c.comprimento, 0.10), "medidas padrão do cilindro")
	# Geometria: eixo ao longo de Z, diâmetro em X e Y (AABB da malha no espaço da peça).
	var caixa: AABB = c.malha.transform * c.malha.mesh.get_aabb()
	_confere(_perto(caixa.size.x, 0.30, 1.0e-4), "largura X do cilindro %s, esperado 0,30" % caixa.size.x)
	_confere(_perto(caixa.size.y, 0.30, 1.0e-4), "altura Y do cilindro %s, esperado 0,30" % caixa.size.y)
	_confere(_perto(caixa.size.z, 0.10, 1.0e-4), "comprimento Z do cilindro %s, esperado 0,10" % caixa.size.z)
	_confere(_perto(caixa.get_center().length(), 0.0, 1.0e-5), "cilindro deve estar centrado na peça")
	# Mudar medida muda a malha.
	_confere(c.definir_raio(0.5) and c.definir_comprimento(2.0), "definir medidas válidas")
	caixa = c.malha.transform * c.malha.mesh.get_aabb()
	_confere(_perto(caixa.size.x, 1.0, 1.0e-4) and _perto(caixa.size.z, 2.0, 1.0e-4), "malha não acompanhou as medidas")
	# Transformação: a peça é um Node3D comum.
	c.position = Vector3(1.0, 2.0, 3.0)
	c.rotation = Vector3(0.0, 0.0, 0.5)
	var d: Dictionary = c.dados()
	_confere(d["posicao"] == [1.0, 2.0, 3.0], "posição salva %s" % [d["posicao"]])
	_confere(d["rotacao"] == [0.0, 0.0, 0.5], "rotação salva %s" % [d["rotacao"]])
	c.free()


func _cilindro_limites() -> void:
	var c := PecaCilindro.new()
	var raio0: float = c.raio
	for ruim in [NAN, INF, -INF, 0.0, -0.1, 0.0009, 10.001]:
		_confere(not c.definir_raio(ruim), "raio %s devia ser recusado" % ruim)
		_confere(not c.definir_comprimento(ruim), "comprimento %s devia ser recusado" % ruim)
	_confere(_perto(c.raio, raio0), "raio mudou numa recusa")
	_confere(c.definir_raio(0.001) and c.definir_raio(10.0), "limites do raio devem valer (1 mm e 10 m)")
	_confere(c.definir_comprimento(0.001) and c.definir_comprimento(10.0), "limites do comprimento devem valer")
	c.free()


# ---------- dados ----------

func _dados_ida_e_volta() -> void:
	var a := PecaCilindro.new()
	a.id = 7
	a.nome = "Meu cilindro"
	a.position = Vector3(1.25, -0.5, 3.0)
	a.rotation = Vector3(0.0, 0.0, 1.5)
	a.definir_raio(0.0375)
	a.definir_comprimento(0.8)
	a.definir_cor(Color.html("#ff8000"))
	var d: Dictionary = a.dados()
	for chave in ["tipo", "id", "nome", "posicao", "rotacao", "raio", "comprimento", "cor"]:
		_confere(d.has(chave), "dados sem o campo %s" % chave)
	_confere(d["cor"] == "ff8000", "cor salva %s, esperado ff8000" % d["cor"])

	# Direto.
	var b := PecaCilindro.new()
	var erro: String = b.carregar(d)
	_confere(erro == "", "carregar dados válidos: %s" % erro)
	_confere(b.dados() == d, "dados mudaram na ida e volta direta")
	# Pelo JSON (inteiros voltam como decimais).
	var texto: String = JSON.stringify(d)
	var lido: Variant = JSON.parse_string(texto)
	_confere(typeof(lido) == TYPE_DICTIONARY, "JSON não voltou dicionário")
	var c := PecaCilindro.new()
	erro = c.carregar(lido as Dictionary)
	_confere(erro == "", "carregar via JSON: %s" % erro)
	_confere(c.dados() == d, "dados mudaram na ida e volta por JSON")
	_confere(c.id == 7 and c.nome == "Meu cilindro", "id e nome após carregar")
	_confere(_perto(c.position.x, 1.25) and _perto(c.rotation.z, 1.5), "transformação após carregar")
	_confere(c.name == "peca_7", "nome do nó fora da lista: %s" % c.name)
	a.free()
	b.free()
	c.free()


func _validacao_nao_muda_nada() -> void:
	var base := PecaCilindro.new()
	base.id = 3
	base.nome = "Base"
	var bom: Dictionary = base.dados()
	var c := PecaCilindro.new()
	c.carregar(bom)
	var antes: Dictionary = c.dados()
	var casos: Array = []
	var f := func(chave: String, valor: Variant) -> Dictionary:
		var x: Dictionary = bom.duplicate(true)
		x[chave] = valor
		return x
	casos.append(["tipo errado", f.call("tipo", "engrenagem")])
	casos.append(["tipo número", f.call("tipo", 5)])
	casos.append(["id zero", f.call("id", 0)])
	casos.append(["id negativo", f.call("id", -2)])
	casos.append(["id decimal", f.call("id", 1.5)])
	casos.append(["id texto", f.call("id", "3")])
	casos.append(["nome número", f.call("nome", 12)])
	casos.append(["nome enorme", f.call("nome", "x".repeat(81))])
	casos.append(["posição curta", f.call("posicao", [1.0, 2.0])])
	casos.append(["posição texto", f.call("posicao", [1.0, "a", 3.0])])
	casos.append(["posição NaN", f.call("posicao", [1.0, NAN, 3.0])])
	casos.append(["posição infinita", f.call("posicao", [1.0, INF, 3.0])])
	casos.append(["posição absurda", f.call("posicao", [1.0e30, 0.0, 0.0])])
	casos.append(["posição não é lista", f.call("posicao", "0,0,0")])
	casos.append(["rotação NaN", f.call("rotacao", [NAN, 0.0, 0.0])])
	casos.append(["raio zero", f.call("raio", 0.0)])
	casos.append(["raio negativo", f.call("raio", -1.0)])
	casos.append(["raio NaN", f.call("raio", NAN)])
	casos.append(["raio texto", f.call("raio", "0,1")])
	casos.append(["raio grande", f.call("raio", 11.0)])
	casos.append(["comprimento zero", f.call("comprimento", 0.0)])
	casos.append(["comprimento infinito", f.call("comprimento", INF)])
	casos.append(["cor inválida", f.call("cor", "zzz")])
	casos.append(["cor número", f.call("cor", 255)])
	casos.append(["booleano no raio", f.call("raio", true)])
	for campo in ["tipo", "id", "nome", "posicao", "rotacao", "raio", "comprimento", "cor"]:
		var sem: Dictionary = bom.duplicate(true)
		sem.erase(campo)
		casos.append(["sem " + campo, sem])
	for caso in casos:
		var erro: String = c.carregar(caso[1] as Dictionary)
		_confere(erro != "", "dados ruins (%s) foram aceitos" % caso[0])
		_confere(c.dados() == antes, "peça mudou com dados ruins (%s)" % caso[0])
	# Uma peça que já está numa lista não troca de id.
	var lista := ListaPecas.new()
	var na_lista := PecaCilindro.new()
	lista.adicionar(na_lista)
	var outro: Dictionary = na_lista.dados()
	outro["id"] = 99
	_confere(na_lista.carregar(outro) != "", "peça na lista aceitou trocar de id")
	_confere(na_lista.id == 1, "id da peça na lista mudou")
	var mesmo: Dictionary = na_lista.dados()
	mesmo["nome"] = "Novo nome"
	_confere(na_lista.carregar(mesmo) == "" and na_lista.nome == "Novo nome", "peça na lista devia aceitar dados com o mesmo id")
	lista.free()
	base.free()
	c.free()


# ---------- lista ----------

func _lista_ids() -> void:
	var lista := ListaPecas.new()
	var contagem: Array = [0]
	lista.mudou.connect(func() -> void: contagem[0] += 1)
	_confere(lista.quantidade() == 0 and lista.proximo_id() == 1, "lista nova deve estar vazia")
	var a := PecaCilindro.new()
	var b := PecaCilindro.new()
	var c := PecaCilindro.new()
	b.nome = "Roda"
	_confere(lista.adicionar(a) and lista.adicionar(b) and lista.adicionar(c), "adicionar peças novas")
	_confere(a.id == 1 and b.id == 2 and c.id == 3, "ids %d %d %d, esperado 1 2 3" % [a.id, b.id, c.id])
	_confere(a.nome == "Cilindro 1" and b.nome == "Roda" and c.nome == "Cilindro 3", "nomes: %s | %s | %s" % [a.nome, b.nome, c.nome])
	_confere(a.name == "peca_1" and c.name == "peca_3", "nomes dos nós")
	_confere(a.get_parent() == lista, "peça deve ser filha da lista")
	_confere(lista.por_id(2) == b and lista.por_id(9) == null and lista.por_id(0) == null, "por_id")
	_confere(lista.quantidade() == 3 and lista.proximo_id() == 4, "quantidade e próximo id")
	_confere(lista.todas() == [a, b, c], "ordem de todas()")
	_confere(contagem[0] == 3, "sinal mudou %d vezes, esperado 3" % contagem[0])
	# Peça que veio de arquivo mantém o id e empurra o próximo.
	var d := PecaCilindro.new()
	d.id = 10
	_confere(lista.adicionar(d) and d.id == 10 and lista.proximo_id() == 11, "id vindo de arquivo")
	var e := PecaCilindro.new()
	lista.adicionar(e)
	_confere(e.id == 11, "peça seguinte deve ter id 11, tem %d" % e.id)
	lista.free()


func _lista_recusas() -> void:
	var lista := ListaPecas.new()
	var contagem: Array = [0]
	lista.mudou.connect(func() -> void: contagem[0] += 1)
	var a := PecaCilindro.new()
	lista.adicionar(a)
	var antes: int = contagem[0]
	_confere(not lista.adicionar(null), "adicionar null deve falhar")
	_confere(not lista.adicionar(a), "peça já na lista deve ser recusada")
	var repetida := PecaCilindro.new()
	repetida.id = a.id
	_confere(not lista.adicionar(repetida), "id repetido deve ser recusado")
	_confere(repetida.get_parent() == null, "peça recusada não pode entrar na cena")
	var negativa := PecaCilindro.new()
	negativa.id = -4
	_confere(not lista.adicionar(negativa), "id negativo deve ser recusado")
	var em_outro := PecaCilindro.new()
	var outro_no := Node3D.new()
	outro_no.add_child(em_outro)
	_confere(not lista.adicionar(em_outro), "peça de outro nó deve ser recusada")
	_confere(lista.quantidade() == 1 and contagem[0] == antes, "recusas não mudam a lista nem emitem o sinal")
	repetida.free()
	negativa.free()
	outro_no.free()
	lista.free()


func _lista_remover() -> void:
	var lista := ListaPecas.new()
	var contagem: Array = [0]
	var a := PecaCilindro.new()
	var b := PecaCilindro.new()
	lista.adicionar(a)
	lista.adicionar(b)
	lista.mudou.connect(func() -> void: contagem[0] += 1)
	_confere(lista.remover(99) == null and contagem[0] == 0, "remover id inexistente")
	var tirada: Peca = lista.remover(1)
	_confere(tirada == a and a.get_parent() == null, "remover devolve a peça fora da cena")
	_confere(lista.quantidade() == 1 and lista.por_id(1) == null and contagem[0] == 1, "estado após remover")
	var c := PecaCilindro.new()
	lista.adicionar(c)
	_confere(c.id == 3, "id removido não pode ser reaproveitado (veio %d)" % c.id)
	# Peça removida pode voltar com o mesmo id (desfazer da 1.7).
	_confere(lista.adicionar(a) and a.id == 1, "peça removida volta com o mesmo id")
	_confere(lista.todas() == [b, c, a], "ordem após voltar")
	lista.free()


func _lista_ida_e_volta() -> void:
	var lista := ListaPecas.new()
	for i in 3:
		var p := PecaCilindro.new()
		p.position = Vector3(i, 0.5 * i, -i)
		p.definir_raio(0.1 + 0.05 * i)
		lista.adicionar(p)
	lista.remover(2).free() # buraco nos ids: 1 e 3
	var d: Dictionary = lista.dados()
	_confere((d["pecas"] as Array).size() == 2 and int(d["proximo_id"]) == 4, "dados da lista")
	var outra := ListaPecas.new()
	var erro: String = outra.carregar(JSON.parse_string(JSON.stringify(d)) as Dictionary)
	_confere(erro == "", "carregar lista por JSON: %s" % erro)
	_confere(outra.dados() == d, "lista mudou na ida e volta por JSON")
	_confere(outra.por_id(3) != null and outra.por_id(2) == null and outra.proximo_id() == 4, "ids após carregar")
	_confere(outra.por_id(3).get_parent() == outra, "peças carregadas devem estar na cena")
	var nova := PecaCilindro.new()
	outra.adicionar(nova)
	_confere(nova.id == 4, "primeira peça nova após carregar deve ter id 4, tem %d" % nova.id)
	# proximo_id menor que o maior id do arquivo: corrige para maior + 1.
	var curto: Dictionary = d.duplicate(true)
	curto["proximo_id"] = 1
	var terceira := ListaPecas.new()
	_confere(terceira.carregar(curto) == "" and terceira.proximo_id() == 4, "proximo_id menor que o maior id")
	lista.free()
	outra.free()
	terceira.free()


func _lista_carregar_com_erro() -> void:
	var lista := ListaPecas.new()
	var a := PecaCilindro.new()
	a.nome = "A"
	lista.adicionar(a)
	var antes: Dictionary = lista.dados()
	var origem := ListaPecas.new()
	origem.adicionar(PecaCilindro.new())
	origem.adicionar(PecaCilindro.new())
	var bom: Dictionary = origem.dados()
	var casos: Array = []
	var ruim: Dictionary
	ruim = bom.duplicate(true)
	(ruim["pecas"] as Array)[1]["raio"] = -1.0
	casos.append(["segunda peça com raio inválido", ruim])
	ruim = bom.duplicate(true)
	(ruim["pecas"] as Array)[1]["tipo"] = "tipo_que_nao_existe"
	casos.append(["tipo desconhecido", ruim])
	ruim = bom.duplicate(true)
	(ruim["pecas"] as Array)[1]["id"] = 1
	casos.append(["id repetido", ruim])
	ruim = bom.duplicate(true)
	(ruim["pecas"] as Array)[0] = 5
	casos.append(["item que não é dicionário", ruim])
	ruim = bom.duplicate(true)
	(ruim["pecas"] as Array)[0].erase("tipo")
	casos.append(["item sem tipo", ruim])
	ruim = bom.duplicate(true)
	(ruim["pecas"] as Array)[0]["tipo"] = 7
	casos.append(["tipo que não é texto", ruim])
	ruim = bom.duplicate(true)
	ruim.erase("pecas")
	casos.append(["sem lista de peças", ruim])
	ruim = bom.duplicate(true)
	ruim["pecas"] = "nada"
	casos.append(["lista de peças em texto", ruim])
	ruim = bom.duplicate(true)
	ruim.erase("proximo_id")
	casos.append(["sem proximo_id", ruim])
	ruim = bom.duplicate(true)
	ruim["proximo_id"] = 0
	casos.append(["proximo_id zero", ruim])
	for caso in casos:
		var erro: String = lista.carregar(caso[1] as Dictionary)
		_confere(erro != "", "lista ruim (%s) foi aceita" % caso[0])
		_confere(lista.dados() == antes, "lista mudou com arquivo ruim (%s)" % caso[0])
		_confere(lista.por_id(1) == a and a.get_parent() == lista, "peça original saiu da lista (%s)" % caso[0])
	_confere(lista.carregar({}) != "", "dicionário vazio deve ser recusado")
	lista.free()
	origem.free()


func _lista_substitui() -> void:
	var lista := ListaPecas.new()
	var velha := PecaCilindro.new()
	lista.adicionar(velha)
	var origem := ListaPecas.new()
	var p := PecaCilindro.new()
	p.nome = "Nova"
	origem.adicionar(p)
	var contagem: Array = [0]
	lista.mudou.connect(func() -> void: contagem[0] += 1)
	var erro: String = lista.carregar(origem.dados())
	_confere(erro == "", "carregar lista: %s" % erro)
	_confere(contagem[0] == 1, "carregar deve emitir mudou uma vez, emitiu %d" % contagem[0])
	_confere(lista.quantidade() == 1 and lista.por_id(1).nome == "Nova", "lista depois de carregar")
	_confere(lista.por_id(1) != velha, "a peça velha deve ter sido trocada")
	_confere(lista.carregar({"proximo_id": 1, "pecas": []}) == "" and lista.quantidade() == 0, "carregar lista vazia")
	lista.free()
	origem.free()
	# Tipos conhecidos.
	var criada: Peca = ListaPecas.criar_por_tipo("cilindro")
	_confere(criada != null and criada.tipo == "cilindro" and criada.id == 0, "criar_por_tipo cilindro")
	if criada != null:
		criada.free()
	var desconhecido: Peca = ListaPecas.criar_por_tipo("xyz")
	_confere(desconhecido == null, "criar_por_tipo desconhecido devia dar null")
	_confere(ListaPecas.tipos().has("cilindro"), "tipos() sem cilindro")
