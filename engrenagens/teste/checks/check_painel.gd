extends RefCounted
## Check da 1.5-1: painel de propriedades (`PainelPropriedades`), sem janela. O clique no painel e a ligação na cena
## principal são conferidos à parte, com janela virtual (`integracao_painel.gd`).
## Confere: começa escondido; mostra o nome da peça selecionada; some ao limpar, ao remover a peça da lista e ao
## liberá-la (`free`, que não avisa: vale o `atualizar` do quadro); troca de nome ao trocar de peça ou renomear;
## nome vazio; sem seleção (null); o painel segura o clique; `corpo()` existe para os campos futuros.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_comeca_escondido()
	_segue_a_selecao()
	_troca_e_renomeia()
	_peca_sai_da_lista()
	_peca_liberada()
	_sem_selecao()
	_segura_o_clique()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _cilindro_em(lista: ListaPecas, z: float) -> PecaCilindro:
	var p := PecaCilindro.new()
	p.position = Vector3(0, 0, z)
	_confere(lista.adicionar(p), "controle: a peça não entrou na lista (z = %s)" % z)
	return p


func _comeca_escondido() -> void:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var painel := PainelPropriedades.new(sel)
	_confere(not painel.visible, "sem seleção o painel começa escondido")
	_confere(painel.texto_nome() == "", "sem seleção o texto do nome é vazio")
	# Já nasce certo se a seleção existe antes do painel.
	var a: PecaCilindro = _cilindro_em(lista, 0.0)
	sel.selecionar(a)
	var painel2 := PainelPropriedades.new(sel)
	_confere(painel2.visible and painel2.texto_nome() == a.nome, "painel criado com a peça já selecionada já mostra o nome")
	painel.free()
	painel2.free()
	lista.free()


func _segue_a_selecao() -> void:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var painel := PainelPropriedades.new(sel)
	var a: PecaCilindro = _cilindro_em(lista, 0.0)
	_confere(a.nome == "Cilindro 1", "controle: o nome padrão da primeira peça é \"Cilindro 1\" (veio \"%s\")" % a.nome)
	_confere(not painel.visible, "entrar peça na lista sem selecionar não mostra o painel")

	# Sem chamar atualizar(): o sinal da seleção basta.
	sel.selecionar(a)
	_confere(painel.visible, "selecionar a peça mostra o painel (só pelo sinal)")
	_confere(painel.texto_nome() == "Cilindro 1", "o painel mostra o nome \"Cilindro 1\" (mostrou \"%s\")" % painel.texto_nome())
	sel.limpar()
	_confere(not painel.visible, "limpar a seleção esconde o painel (só pelo sinal)")
	_confere(painel.texto_nome() == "", "limpar a seleção esvazia o texto")
	sel.selecionar(a)
	_confere(painel.visible and painel.texto_nome() == "Cilindro 1", "selecionar de novo mostra de novo")
	painel.free()
	lista.free()


func _troca_e_renomeia() -> void:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var painel := PainelPropriedades.new(sel)
	var a: PecaCilindro = _cilindro_em(lista, 0.0)
	var b: PecaCilindro = _cilindro_em(lista, -1.0)
	b.nome = "Eixo traseiro"
	sel.selecionar(a)
	_confere(painel.texto_nome() == "Cilindro 1", "A selecionada: nome da A")
	sel.selecionar(b)
	_confere(painel.visible and painel.texto_nome() == "Eixo traseiro", "trocar para B: nome da B (mostrou \"%s\")" % painel.texto_nome())
	sel.selecionar(a)
	_confere(painel.texto_nome() == "Cilindro 1", "voltar para A: nome da A de novo")

	# Renomear a peça selecionada não avisa a seleção: vale o atualizar() do quadro.
	a.nome = "Roda de 30 cm"
	painel.atualizar()
	_confere(painel.texto_nome() == "Roda de 30 cm", "renomear a selecionada: o painel acompanha (mostrou \"%s\")" % painel.texto_nome())
	# Nome com acento e vírgula (unidades do Brasil) passa inteiro.
	a.nome = "Polia Ø 2,5 cm — ação"
	painel.atualizar()
	_confere(painel.texto_nome() == "Polia Ø 2,5 cm — ação", "nome com acento, vírgula e travessão passa inteiro")
	# Nome vazio: o painel mostra um texto no lugar, nunca uma caixa em branco.
	a.nome = ""
	painel.atualizar()
	_confere(painel.visible and painel.texto_nome() == PainelPropriedades.TEXTO_SEM_NOME, "nome vazio mostra \"%s\" (mostrou \"%s\")" % [PainelPropriedades.TEXTO_SEM_NOME, painel.texto_nome()])
	painel.free()
	lista.free()


func _peca_sai_da_lista() -> void:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var painel := PainelPropriedades.new(sel)
	var a: PecaCilindro = _cilindro_em(lista, 0.0)
	var b: PecaCilindro = _cilindro_em(lista, -1.0)
	sel.selecionar(a)
	lista.remover(b.id)
	_confere(painel.visible and painel.texto_nome() == "Cilindro 1", "sair outra peça não mexe no painel")
	lista.remover(a.id)
	_confere(not painel.visible, "remover a peça selecionada da lista esconde o painel (só pelo sinal)")
	_confere(painel.texto_nome() == "", "remover a selecionada esvazia o texto")
	a.free()
	b.free()
	painel.free()
	lista.free()


func _peca_liberada() -> void:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var painel := PainelPropriedades.new(sel)
	var a: PecaCilindro = _cilindro_em(lista, 0.0)
	sel.selecionar(a)
	_confere(painel.visible, "(preparo) painel visível")
	a.free() # sem sinal: quem confere é o atualizar() do quadro
	painel.atualizar()
	_confere(not painel.visible and painel.texto_nome() == "", "peça liberada: o painel esconde no quadro seguinte, sem quebrar")
	var b: PecaCilindro = _cilindro_em(lista, -1.0)
	sel.selecionar(b)
	_confere(painel.visible and painel.texto_nome() == b.nome, "depois da liberada, selecionar outra peça mostra o painel de novo")
	painel.free()
	lista.free()


func _sem_selecao() -> void:
	var painel := PainelPropriedades.new(null)
	_confere(not painel.visible and painel.texto_nome() == "", "sem objeto Selecao (null): escondido e sem quebrar")
	painel.atualizar()
	_confere(not painel.visible, "sem objeto Selecao: atualizar() continua escondido")
	painel.free()


func _segura_o_clique() -> void:
	var painel := PainelPropriedades.new(null)
	_confere(painel.mouse_filter == Control.MOUSE_FILTER_STOP, "o painel segura o clique do mouse (STOP), senão o clique desmarca a peça")
	_confere(painel.corpo() != null and painel.corpo().get_parent() != null, "corpo() existe e está dentro do painel (lugar dos campos das próximas partes)")
	_confere(painel.custom_minimum_size.x == PainelPropriedades.LARGURA, "largura mínima do painel é %s px" % PainelPropriedades.LARGURA)
	painel.free()
