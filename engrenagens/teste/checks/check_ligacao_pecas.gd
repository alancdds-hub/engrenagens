extends RefCounted
## Check da 2.1-3, sem janela: `Peca.preso_a`, `LigacaoPecas`, `ComandoLigarPeca` e o que a ligação faz ao salvar,
## abrir (projeto novo, antigo e estragado), excluir, desfazer e copiar.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_ligar_e_recusar()
	_salvar_e_abrir()
	_arquivo_estragado()
	_peca_na_lista()
	_desfazer_ligacao()
	_excluir()
	_sequencia()
	_copiar()
	_mover_e_prender()
	return _erros


## Lista com `n` eixos (ids 1..n), todos soltos.
func _montar(n: int) -> ListaPecas:
	var lista := ListaPecas.new()
	for i in n:
		var p := PecaEixo.new()
		p.position = Vector3(0.0, 0.2, 0.1 * i)
		lista.adicionar(p)
	return lista


## `preso_a` de todas, na ordem da lista.
func _presos(lista: ListaPecas) -> Array:
	return lista.todas().map(func(p: Peca) -> int: return p.preso_a)


func _foto(lista: ListaPecas) -> Array:
	return (lista.dados()["pecas"] as Array).duplicate(true)


func _ligar_e_recusar() -> void:
	var l := _montar(4)
	_confere(_presos(l) == [0, 0, 0, 0] and l.por_id(1).dados().get("preso_a") == 0, "peça nova nasce solta")
	_confere(LigacaoPecas.ligar(l, 2, 1) and LigacaoPecas.ligar(l, 3, 2), "prende 2 em 1 e 3 em 2")
	_confere(l.por_id(2).dados()["preso_a"] == 1, "dados() leva o preso_a")
	var recusas: Array = [[1, 1], [1, 2], [1, 3], [1, 99], [1, -1], [99, 1], [99, 0], [0, 1]]
	for r: Array in recusas:
		_confere(not LigacaoPecas.ligar(l, r[0], r[1]), "recusa prender %d em %d" % r)
		_confere(LigacaoPecas.problema(l, r[0], r[1]) != "", "diz por que recusou %d em %d" % r)
	_confere(not LigacaoPecas.ligar(null, 1, 2), "lista nula recusa")
	_confere(_presos(l) == [0, 1, 2, 0], "recusa não muda nada: %s" % [_presos(l)])
	_confere(LigacaoPecas.ligar(l, 4, 1), "duas presas na mesma")
	_confere(LigacaoPecas.presas_em(l, 1) == [2, 4], "presas em 1: só as diretas, na ordem")
	_confere(LigacaoPecas.presas_em(l, 3).is_empty() and LigacaoPecas.presas_em(l, 0).is_empty(), "sem presas")
	_confere(LigacaoPecas.ligar(l, 3, 4) and l.por_id(3).preso_a == 4, "troca de destino")
	_confere(LigacaoPecas.ligar(l, 3, 0) and l.por_id(3).preso_a == 0, "soltar")
	l.free()


func _salvar_e_abrir() -> void:
	var l := _montar(4)
	LigacaoPecas.ligar(l, 1, 4) # a presa vem ANTES do destino na lista
	LigacaoPecas.ligar(l, 2, 1)
	LigacaoPecas.ligar(l, 3, 1)
	var texto: String = FormatoProjeto.para_texto(l)
	var nova := ListaPecas.new()
	var erro: String = FormatoProjeto.carregar(texto, nova)
	_confere(erro == "" and _presos(nova) == [4, 1, 1, 0], "abre com as ligações: %s %s" % [erro, _presos(nova)])
	_confere(FormatoProjeto.para_texto(nova) == texto, "salvar de novo dá o mesmo texto")

	# Projeto salvo antes da 2.1-3: sem o campo, tem que abrir com tudo solto.
	var antigo: Dictionary = FormatoProjeto.para_dicionario(l).duplicate(true)
	for item: Dictionary in antigo["projeto"]["pecas"]:
		item.erase("preso_a")
	erro = FormatoProjeto.carregar(JSON.stringify(antigo), nova)
	_confere(erro == "" and _presos(nova) == [0, 0, 0, 0], "projeto antigo abre solto: %s" % erro)
	l.free()
	nova.free()


func _arquivo_estragado() -> void:
	var l := _montar(3)
	LigacaoPecas.ligar(l, 2, 1)
	var antes: String = FormatoProjeto.para_texto(l)
	# Cada caso: o preso_a das peças 1, 2 e 3 no arquivo.
	var casos: Array = [
		[99, 0, 0], [1, 0, 0], [2, 1, 0], [2, 3, 1], [0, 3, 2],
		[-1, 0, 0], [0, 1.5, 0], [0, "1", 0], [null, 0, 0], [true, 0, 0],
	]
	for caso: Array in casos:
		var d: Dictionary = FormatoProjeto.para_dicionario(l).duplicate(true)
		for i in 3:
			d["projeto"]["pecas"][i]["preso_a"] = caso[i]
		var erro: String = FormatoProjeto.carregar(JSON.stringify(d), l)
		_confere(erro != "", "recusa o arquivo com preso_a %s" % [caso])
		_confere(FormatoProjeto.para_texto(l) == antes, "projeto atual intacto após %s" % [caso])
	_confere(LigacaoPecas.conferir({1: 0, 2: 1, 3: 2, 4: 2}) == "", "árvore válida passa")
	_confere(LigacaoPecas.conferir({1: 1}) != "" and LigacaoPecas.conferir({1: 0, 2: 3, 3: 2}) != "", "ciclo não passa")
	l.free()


func _peca_na_lista() -> void:
	var l := _montar(3)
	LigacaoPecas.ligar(l, 2, 1)
	var p: Peca = l.por_id(1)
	for alvo: int in [1, 2, 77]:
		var d: Dictionary = p.dados()
		d["preso_a"] = alvo
		d["nome"] = "outro"
		_confere(p.carregar(d) != "" and p.preso_a == 0 and p.nome == "Eixo 1", "carregar na lista recusa %d" % alvo)
	var bom: Dictionary = p.dados()
	bom["preso_a"] = 3
	_confere(p.carregar(bom) == "" and p.preso_a == 3, "carregar na lista aceita ligação válida")

	# Peça que entra com ligação para fora da lista (ou para ela mesma) entra solta.
	var fora := PecaEixo.new()
	fora.preso_a = 50
	_confere(l.adicionar(fora) and fora.preso_a == 0, "adicionar solta a ligação a id inexistente")
	var nela := PecaEixo.new()
	nela.preso_a = l.proximo_id() # o id que ela mesma vai receber
	_confere(l.adicionar(nela) and nela.preso_a == 0, "adicionar solta a ligação nela mesma")
	var certa := PecaEixo.new()
	certa.preso_a = 3
	_confere(l.adicionar(certa) and certa.preso_a == 3, "adicionar mantém ligação válida")

	# Tirar da lista (qualquer caminho) solta as presas.
	l.remover(3).free()
	_confere(l.por_id(1).preso_a == 0 and certa.preso_a == 0, "remover solta as presas")
	_confere(l.por_id(2).preso_a == 1, "remover não mexe nas outras ligações")
	l.free()


func _desfazer_ligacao() -> void:
	var l := _montar(3)
	var h := HistoricoComandos.new()
	var p: Peca = l.por_id(2)
	var prender := ComandoLigarPeca.new(l, p, 1)
	_confere(not prender.desfazer() and p.preso_a == 0, "desfazer antes de aplicar não faz nada")
	_confere(h.executar(prender) and p.preso_a == 1 and prender.nome == "prender Eixo 2", "prender")
	_confere(h.executar(ComandoLigarPeca.new(l, p, 3)) and p.preso_a == 3, "trocar de destino")
	var soltar := ComandoLigarPeca.new(l, p, 0)
	_confere(h.executar(soltar) and p.preso_a == 0 and soltar.nome == "soltar Eixo 2", "soltar")
	for esperado: int in [3, 1, 0]:
		_confere(h.desfazer() != null and p.preso_a == esperado, "desfazer volta a %d" % esperado)
	for esperado: int in [1, 3, 0]:
		_confere(h.refazer() != null and p.preso_a == esperado, "refazer volta a %d" % esperado)

	LigacaoPecas.ligar(l, 3, 2)
	var passos: int = h.quantos_para_desfazer()
	var outra := _montar(2)
	_confere(not h.executar(ComandoLigarPeca.new(l, p, 3)), "ciclo não entra no histórico")
	_confere(not h.executar(ComandoLigarPeca.new(l, p, 0)), "já solta não entra no histórico")
	_confere(not h.executar(ComandoLigarPeca.new(l, p, 9)), "destino inexistente não entra")
	_confere(not h.executar(ComandoLigarPeca.new(l, null, 1)), "peça nula não entra")
	_confere(not h.executar(ComandoLigarPeca.new(l, outra.por_id(1), 1)), "peça de outra lista não entra")
	_confere(h.quantos_para_desfazer() == passos and p.preso_a == 0, "recusas não mudam nada")
	l.free()
	outra.free()


func _excluir() -> void:
	# 1 presa em 5; 2 e 3 presas em 1; 4 presa em 2. Exclui a 1 pelo caminho do jogo (`LigacaoHistorico`).
	var l := _montar(5)
	for par: Array in [[1, 5], [2, 1], [3, 1], [4, 2]]:
		LigacaoPecas.ligar(l, par[0], par[1])
	var sel := Selecao.new(l)
	var lig := LigacaoHistorico.new(l, sel)
	var antes: Array = _foto(l)
	sel.selecionar(l.por_id(1))
	_confere(lig.excluir(l.por_id(1)), "exclui a 1")
	_confere(_presos(l) == [0, 0, 2, 0], "as presas na 1 ficam soltas: %s" % [_presos(l)])
	_confere(lig.historico.desfazer() != null and _foto(l) == antes, "desfazer volta peça, ordem e ligações")
	_confere(lig.historico.refazer() != null and _presos(l) == [0, 0, 2, 0], "refazer solta de novo")
	_confere(lig.historico.desfazer() != null and _foto(l) == antes, "desfazer de novo")
	l.free()


func _sequencia() -> void:
	var l := _montar(2)
	var h := HistoricoComandos.new()
	var fotos: Array = [_foto(l)]
	var nova := PecaEixo.new()
	var passos: Array[Callable] = [
		func() -> Comando: return ComandoCriarPeca.new(l, nova), # id 3
		func() -> Comando: return ComandoLigarPeca.new(l, l.por_id(1), 3),
		func() -> Comando: return ComandoLigarPeca.new(l, l.por_id(2), 1),
		func() -> Comando: return ComandoExcluirPeca.new(l, l.por_id(1)),
		func() -> Comando: return ComandoExcluirPeca.new(l, l.por_id(3)),
	]
	for passo in passos:
		_confere(h.executar(passo.call()), "sequência: passo %d" % fotos.size())
		fotos.append(_foto(l))
	for i in range(passos.size() - 1, -1, -1):
		_confere(h.desfazer() != null and _foto(l) == fotos[i], "sequência: desfazer até o passo %d" % i)
	for i in range(1, passos.size() + 1):
		_confere(h.refazer() != null and _foto(l) == fotos[i], "sequência: refazer até o passo %d" % i)
	l.free()


func _copiar() -> void:
	var l := _montar(2)
	LigacaoPecas.ligar(l, 2, 1)
	var area := AreaTransferencia.new()
	area.copiar(l.por_id(2))
	var copia: Peca = area.colar(l)
	_confere(copia != null and copia.preso_a == 0, "a cópia de uma presa nasce solta")
	_confere(l.por_id(2).preso_a == 1, "a original continua presa")
	area.copiar(l.por_id(1))
	copia = area.colar(l)
	_confere(copia != null and LigacaoPecas.presas_em(l, copia.id).is_empty(), "a cópia não leva as presas")
	_confere(LigacaoPecas.presas_em(l, 1) == [2], "as presas continuam na original")
	l.free()


## Como o mancal (2.1-4) vai usar: mover e prender ao vivo e guardar um passo só.
func _mover_e_prender() -> void:
	var l := _montar(2)
	var h := HistoricoComandos.new()
	var p: Peca = l.por_id(2)
	var antes: Dictionary = p.dados().duplicate(true)
	p.position.x = 0.5
	LigacaoPecas.ligar(l, 2, 1)
	_confere(h.executar(ComandoMudarPropriedade.new(l, p, "posicao", antes)), "um passo com posição e ligação")
	_confere(h.desfazer() != null and p.preso_a == 0 and p.position.x == 0.0, "desfazer volta os dois")
	_confere(h.refazer() != null and p.preso_a == 1 and p.position.x == 0.5, "refazer faz os dois")
	antes = p.dados().duplicate(true)
	p.position.x = 0.8
	h.fechar_passo()
	h.executar(ComandoMudarPropriedade.new(l, p, "posicao", antes))
	_confere(h.desfazer() != null and p.preso_a == 1 and p.position.x == 0.5, "desfazer um mover não solta a peça")
	l.free()


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)
