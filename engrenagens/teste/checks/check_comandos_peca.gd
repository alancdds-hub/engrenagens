extends RefCounted
## Check da 1.7-2, sem janela: `ComandoCriarPeca` e `ComandoExcluirPeca` com a `ListaPecas` e o `HistoricoComandos`.
## Confere: excluir e desfazer devolvem a peça igual (id, dados, lugar na ordem, próximo id), refazer tira de novo,
## criar com peça colada ou solta (ida e volta, id não reaproveitado), peça liberada de verdade, recusas (nula, solta,
## de outra lista, id ocupado) sem entrar no histórico, dados da hora do `aplicar` e uma sequência inteira desfeita
## e refeita contra fotos das peças (`lista.dados()["pecas"]`) tiradas a cada passo; o próximo id nunca desce.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_excluir_e_voltar()
	_ordem_nas_pontas()
	_excluir_recusas()
	_dados_da_hora_do_aplicar()
	_criar_colada()
	_criar_solta()
	_criar_recusas()
	_sequencia()
	return _erros


func _lista_com(n: int) -> ListaPecas:
	var lista := ListaPecas.new()
	for i in n:
		var c := PecaCilindro.new()
		c.position = Vector3(float(i) * 0.5, 0.15, 1.0 + float(i))
		c.rotation.z = 0.1 * float(i)
		c.definir_raio(0.05 + 0.01 * float(i))
		c.definir_material("Aço" if i % 2 == 0 else "Madeira")
		lista.adicionar(c)
	return lista


func _ids(lista: ListaPecas) -> Array:
	var r: Array = []
	for p in lista.todas():
		r.append(p.id)
	return r


func _excluir_e_voltar() -> void:
	var lista := _lista_com(3)
	var h := HistoricoComandos.new()
	var antes: Dictionary = lista.dados().duplicate(true)
	var meio: Peca = lista.por_id(2)
	var cmd := ComandoExcluirPeca.new(lista, meio)
	_confere(cmd.nome == "excluir " + meio.nome, "nome do excluir (%s)" % cmd.nome)
	var avisos: Array[int] = [0]
	lista.mudou.connect(func() -> void: avisos[0] += 1)
	_confere(h.executar(cmd), "excluir: executa")
	_confere(lista.quantidade() == 2 and lista.por_id(2) == null, "excluir: a peça 2 saiu")
	_confere(_ids(lista) == [1, 3], "excluir: ficaram 1 e 3 (%s)" % [_ids(lista)])
	_confere(not is_instance_valid(meio), "excluir: o nó foi liberado")
	_confere(avisos[0] == 1, "excluir: a lista avisa uma vez (%d)" % avisos[0])
	_confere(h.desfazer() == cmd, "desfazer devolve o comando")
	_confere(lista.quantidade() == 3 and _ids(lista) == [1, 2, 3], "desfazer: voltou no meio (%s)" % [_ids(lista)])
	_confere(lista.dados() == antes, "desfazer: dados da lista idênticos aos de antes")
	_confere(lista.proximo_id() == 4, "desfazer: próximo id continua 4")
	_confere(lista.por_id(2) != null and lista.por_id(2) != meio, "desfazer: nó novo (o velho foi liberado)")
	_confere(h.refazer() == cmd and _ids(lista) == [1, 3], "refazer: sai de novo")
	_confere(h.desfazer() == cmd and lista.dados() == antes, "desfazer de novo: igual a antes")
	lista.free()


func _ordem_nas_pontas() -> void:
	var lista := _lista_com(4)
	var h := HistoricoComandos.new()
	var antes: Dictionary = lista.dados().duplicate(true)
	for id in [1, 4, 2]:
		_confere(h.executar(ComandoExcluirPeca.new(lista, lista.por_id(id))), "pontas: exclui %d" % id)
	_confere(_ids(lista) == [3], "pontas: sobrou a 3 (%s)" % [_ids(lista)])
	for i in 3:
		_confere(h.desfazer() != null, "pontas: desfaz %d" % (i + 1))
	_confere(_ids(lista) == [1, 2, 3, 4] and lista.dados() == antes, "pontas: ordem original (%s)" % [_ids(lista)])
	lista.free()


func _excluir_recusas() -> void:
	var lista := _lista_com(2)
	var h := HistoricoComandos.new()
	var outra := _lista_com(1)
	var solta := PecaCilindro.new()
	_confere(not h.executar(ComandoExcluirPeca.new(lista, null)), "recusa: peça nula")
	_confere(not h.executar(ComandoExcluirPeca.new(null, lista.por_id(1))), "recusa: lista nula")
	_confere(not h.executar(ComandoExcluirPeca.new(lista, solta)), "recusa: peça solta")
	_confere(not h.executar(ComandoExcluirPeca.new(lista, outra.por_id(1))), "recusa: peça de outra lista")
	_confere(lista.quantidade() == 2 and not h.pode_desfazer(), "recusa: nada mudou e nada entrou no histórico")
	# Excluída por fora antes de executar: não dá para excluir de novo.
	var cmd := ComandoExcluirPeca.new(lista, lista.por_id(1))
	lista.remover(1).free()
	_confere(not h.executar(cmd), "recusa: a peça já não existe")
	# Id ocupado ao desfazer: não cria duplicata.
	var cmd2 := ComandoExcluirPeca.new(lista, lista.por_id(2))
	_confere(h.executar(cmd2), "(preparo) excluir a 2")
	var intrusa := PecaCilindro.new()
	var d: Dictionary = intrusa.dados()
	d["id"] = 2
	intrusa.carregar(d)
	lista.adicionar(intrusa)
	_confere(h.desfazer() == null and lista.quantidade() == 1, "id ocupado: desfazer recusa e não duplica")
	_confere(not h.pode_desfazer(), "id ocupado: o passo que falhou sai do histórico")
	solta.free()
	lista.free()
	outra.free()


func _dados_da_hora_do_aplicar() -> void:
	var lista := _lista_com(2)
	var h := HistoricoComandos.new()
	var p: PecaCilindro = lista.por_id(1) as PecaCilindro
	var cmd := ComandoExcluirPeca.new(lista, p)
	p.position = Vector3(7.0, 0.15, 3.0)
	p.nome = "Editada"
	p.definir_massa_manual(12.5)
	var esperado: Dictionary = p.dados().duplicate(true)
	_confere(h.executar(cmd), "hora: executa")
	h.desfazer()
	_confere(lista.por_id(1).dados() == esperado, "hora: voltou com a edição feita antes de executar")
	_confere(not lista.por_id(1).massa_automatica and is_equal_approx(lista.por_id(1).massa(), 12.5), "hora: massa manual voltou")
	lista.free()


func _criar_colada() -> void:
	var lista := _lista_com(2)
	var h := HistoricoComandos.new()
	var area := AreaTransferencia.new()
	area.copiar(lista.por_id(1))
	var nova: Peca = area.colar(lista)
	_confere(nova != null and nova.id == 3, "colada: peça 3 criada pelo colar")
	var depois: Dictionary = lista.dados().duplicate(true)
	var cmd := ComandoCriarPeca.new(lista, nova)
	_confere(h.executar(cmd), "colada: executa sem criar outra")
	_confere(lista.quantidade() == 3 and lista.por_id(3) == nova, "colada: continua a mesma peça, só 3 na lista")
	_confere(cmd.nome == "criar " + nova.nome, "colada: nome (%s)" % cmd.nome)
	_confere(h.desfazer() == cmd and lista.quantidade() == 2 and lista.por_id(3) == null, "colada: desfazer tira a peça")
	_confere(not is_instance_valid(nova), "colada: o nó foi liberado")
	_confere(lista.proximo_id() == 4, "colada: o próximo id não volta (%d)" % lista.proximo_id())
	_confere(h.refazer() == cmd and lista.quantidade() == 3, "colada: refazer cria de novo")
	_confere(lista.dados() == depois, "colada: dados idênticos aos de depois do colar")
	_confere(String(lista.por_id(3).nome).ends_with(AreaTransferencia.SUFIXO_COPIA), "colada: nome com (cópia)")
	h.desfazer()
	area.copiar(lista.por_id(2))
	var outra: Peca = area.colar(lista)
	_confere(outra != null and outra.id == 4, "colada: o id 3 não é reaproveitado (veio %d)" % [outra.id if outra else -1])
	lista.free()


func _criar_solta() -> void:
	var lista := _lista_com(1)
	var h := HistoricoComandos.new()
	var solta := PecaCilindro.new()
	solta.position = Vector3(2.0, 0.15, 2.0)
	var cmd := ComandoCriarPeca.new(lista, solta)
	_confere(lista.quantidade() == 1, "solta: antes de executar a lista não muda")
	_confere(h.executar(cmd), "solta: executa")
	_confere(solta.id == 2 and lista.por_id(2) == solta, "solta: entrou com id 2")
	_confere(cmd.nome == "criar " + solta.nome and solta.nome != "", "solta: nome (%s)" % cmd.nome)
	var com_ela: Dictionary = lista.dados().duplicate(true)
	h.desfazer()
	_confere(lista.quantidade() == 1 and not is_instance_valid(solta), "solta: desfazer tira e libera")
	h.refazer()
	_confere(lista.dados() == com_ela and lista.proximo_id() == 3, "solta: refazer volta igual, com o mesmo id")
	lista.free()


func _criar_recusas() -> void:
	var lista := _lista_com(1)
	var outra := _lista_com(1)
	var h := HistoricoComandos.new()
	var noutro_no := PecaCilindro.new()
	var pai := Node3D.new()
	pai.add_child(noutro_no)
	_confere(not h.executar(ComandoCriarPeca.new(lista, null)), "criar recusa: peça nula")
	_confere(not h.executar(ComandoCriarPeca.new(null, PecaCilindro.new())), "criar recusa: lista nula")
	_confere(not h.executar(ComandoCriarPeca.new(lista, outra.por_id(1))), "criar recusa: peça de outra lista")
	_confere(not h.executar(ComandoCriarPeca.new(lista, noutro_no)), "criar recusa: peça já em outro nó")
	_confere(lista.quantidade() == 1 and not h.pode_desfazer(), "criar recusa: nada mudou, nada no histórico")
	var cmd := ComandoCriarPeca.new(lista, PecaCilindro.new())
	_confere(not cmd.desfazer(), "criar: desfazer antes de aplicar recusa")
	cmd._solta.free()
	pai.free()
	lista.free()
	outra.free()


func _sequencia() -> void:
	var lista := _lista_com(3)
	var h := HistoricoComandos.new()
	var area := AreaTransferencia.new()
	var fotos: Array = [lista.dados().duplicate(true)]
	area.copiar(lista.por_id(2))
	var c1: Peca = area.colar(lista)
	h.executar(ComandoCriarPeca.new(lista, c1))
	fotos.append(lista.dados().duplicate(true))
	h.executar(ComandoExcluirPeca.new(lista, lista.por_id(1)))
	fotos.append(lista.dados().duplicate(true))
	var solta := PecaCilindro.new()
	solta.nome = "Solta"
	h.executar(ComandoCriarPeca.new(lista, solta))
	fotos.append(lista.dados().duplicate(true))
	h.executar(ComandoExcluirPeca.new(lista, lista.por_id(4)))
	fotos.append(lista.dados().duplicate(true))
	h.executar(ComandoExcluirPeca.new(lista, lista.por_id(3)))
	fotos.append(lista.dados().duplicate(true))
	var proximo: int = lista.proximo_id()
	for rodada in 2:
		for i in range(fotos.size() - 2, -1, -1):
			h.desfazer()
			_confere(lista.dados()["pecas"] == fotos[i]["pecas"], "sequência (rodada %d): desfazer até o passo %d" % [rodada, i])
		for i in range(1, fotos.size()):
			h.refazer()
			_confere(lista.dados()["pecas"] == fotos[i]["pecas"], "sequência (rodada %d): refazer até o passo %d" % [rodada, i])
		_confere(lista.proximo_id() == proximo, "sequência (rodada %d): o próximo id nunca desce (%d)" % [rodada, lista.proximo_id()])
	lista.free()


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)
