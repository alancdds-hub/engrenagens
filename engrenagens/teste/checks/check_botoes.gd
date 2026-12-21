extends RefCounted
## Check dos botões Copiar, Colar e Excluir (parte 1.6-3), sem janela: sinais, lugar no painel e o Colar desligado
## enquanto não há cópia.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var p := PecaCilindro.new()
	lista.adicionar(p)
	sel.selecionar(p)
	var area := AreaTransferencia.new()
	var painel := PainelPropriedades.new(sel, null, area)
	var b: BotoesEdicao = painel.botoes_edicao()
	_confere(b.get_parent() == painel.rolagem().get_parent(), "os botões ficam fora da rolagem")
	_confere(b.get_index() == painel.rolagem().get_index() - 1, "os botões ficam logo acima do corpo")
	for botao: Button in [b.botao_copiar(), b.botao_colar(), b.botao_excluir()]:
		_confere(botao.focus_mode == Control.FOCUS_NONE, "botão sem foco: " + botao.text)
	_confere(b.botao_colar().disabled, "sem cópia, Colar desligado")
	_confere(not b.botao_copiar().disabled and not b.botao_excluir().disabled, "Copiar e Excluir ligados")

	var ouvidos: Array[String] = []
	b.copiar.connect(func() -> void: ouvidos.append("copiar"))
	b.colar.connect(func() -> void: ouvidos.append("colar"))
	b.excluir.connect(func() -> void: ouvidos.append("excluir"))
	for botao: Button in [b.botao_copiar(), b.botao_colar(), b.botao_excluir()]:
		botao.pressed.emit()
	_confere(ouvidos == ["copiar", "colar", "excluir"], "cada botão emite o seu sinal: %s" % [ouvidos])

	area.copiar(p)
	painel.atualizar()
	_confere(not b.botao_colar().disabled, "com cópia, Colar ligado")
	sel.selecionar(null)
	_confere(not painel.visible, "sem seleção o painel some")

	# Painel sem área de transferência: Colar fica desligado.
	sel.selecionar(p)
	var sozinho := PainelPropriedades.new(sel)
	_confere(sozinho.botoes_edicao().botao_colar().disabled, "sem área, Colar desligado")
	sozinho.free()
	painel.free()
	lista.free()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)
