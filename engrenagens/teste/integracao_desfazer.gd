extends "res://teste/integracao_historico.gd"
## Teste de integração da 1.7-5: Ctrl+Z, Ctrl+Y, os botões e o texto “Desfeito: …” por entrada de verdade.
## Fotos `des_0.png` e `des_1.png`. Sai com 0 ou 1. Reusa os ajudantes de `integracao_historico.gd`.


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	root.add_child(_principal)
	await _quadros(4)
	var camera: CameraOrbital = null
	for f in _principal.get_children():
		if f is CameraOrbital:
			camera = f
	var lista: ListaPecas = _principal.pecas
	var peca: Peca = lista.todas()[0]
	var id: int = peca.id
	var man: Manipulador = _principal.manipulador
	var h: HistoricoComandos = _principal.ligacao.historico
	var bh: BotoesHistorico = _principal.botoes_historico
	var painel: PainelPropriedades = _principal.painel_propriedades
	var texto: Label = _principal.texto_historico
	camera.definir_vista(CameraOrbital.Vista.LIVRE)
	camera.alvo = peca.centro_no_mundo()
	camera.distancia = 2.2
	camera.zoom(0.0)
	camera.alvo += camera.global_transform.basis.x * 0.6
	camera.zoom(0.0)
	await _quadros(4)
	_conf(bh.botao_desfazer().disabled and bh.botao_refazer().disabled and texto.text == "", "começa desligado e sem texto")
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	_conf(_principal.selecao.peca() == peca, "(preparo) o clique seleciona")
	await _apertar(bh.botao_desfazer())
	_conf(_principal.selecao.peca() == peca, "clicar no botão desligado não desmarca")
	await _ctrl(KEY_Z)
	_conf(texto.text == "" and lista.quantidade() == 1, "Ctrl+Z sem histórico não faz nada")

	# Renomear: desfaz, e o texto do canto acompanha.
	var original: String = peca.nome
	var nome: LineEdit = painel.campo_nome().caixa()
	await _clicar(nome.get_global_rect().get_center())
	nome.text = "Rolo"
	await _tecla(KEY_ENTER)
	_conf(h.quantos_para_desfazer() == 1 and not bh.botao_desfazer().disabled, "liga o Desfazer")
	# No campo de texto e na caixa de só leitura, Ctrl+Z não mexe nas peças.
	await _clicar(nome.get_global_rect().get_center())
	await _ctrl(KEY_Z)
	_conf(h.quantos_para_desfazer() == 1 and peca.nome == "Rolo", "no campo de nome não desfaz")
	nome.release_focus()
	var leitura: LineEdit = _so_leitura(painel)
	leitura.focus_mode = Control.FOCUS_ALL
	leitura.grab_focus()
	await _ctrl(KEY_Z)
	_conf(leitura.has_focus() and h.quantos_para_desfazer() == 1, "na caixa de só leitura não desfaz")
	leitura.release_focus()
	# Outras combinações não desfazem.
	await _ctrl(KEY_Z, true)
	await _ctrl(KEY_Z, false, true)
	await _tecla(KEY_Z)
	await _eco(KEY_Z)
	_conf(h.quantos_para_desfazer() == 1, "Shift, Alt, Z sozinho e repetição não desfazem")
	await _ctrl(KEY_Z)
	_conf(peca.nome == original and texto.text == "Desfeito: renomear " + original, "Ctrl+Z renomear: “%s”" % texto.text)
	_conf(_principal._info.text.contains("Selecionada: %s (" % original), "o texto do canto volta o nome")
	_conf(bh.botao_desfazer().disabled and not bh.botao_refazer().disabled, "só o Refazer ligado")
	await _ctrl(KEY_Y)
	_conf(peca.nome == "Rolo" and texto.text == "Refeito: renomear " + original, "Ctrl+Y: “%s”" % texto.text)
	_conf(_principal._info.text.contains("Selecionada: Rolo ("), "o texto do canto acompanha o refazer")

	# Excluir: desfazer pelo botão sem nada selecionado.
	await _tecla(KEY_DELETE)
	_conf(lista.quantidade() == 0 and texto.text == "", "edição nova apaga o texto")
	await _apertar(bh.botao_desfazer())
	_conf(lista.quantidade() == 1 and texto.text == "Desfeito: excluir Rolo", "botão desfaz o Delete: “%s”" % texto.text)
	await _foto("des_0.png")
	await _apertar(bh.botao_refazer())
	_conf(lista.quantidade() == 0 and texto.text == "Refeito: excluir Rolo", "botão refaz o Delete")
	await _apertar(bh.botao_desfazer())
	peca = lista.por_id(id)

	# Ctrl+Z no meio de um arrasto: o arrasto termina e é o passo desfeito.
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	var antes: Vector3 = peca.position
	var de: Vector2 = camera.unproject_position(man.position + Vector3.RIGHT * 0.7 * man.scale.x)
	var para: Vector2 = camera.unproject_position(man.position + Vector3.RIGHT * (0.7 * man.scale.x + 0.3))
	await _botao(de, true)
	await _mover(para, MOUSE_BUTTON_MASK_LEFT)
	_conf(man.arrastando and peca.position.x > antes.x + 0.2, "(preparo) arrastando")
	await _ctrl(KEY_Z)
	_conf(not man.arrastando and peca.position.is_equal_approx(antes), "Ctrl+Z encerra o arrasto e volta")
	await _mover(de.lerp(para, 1.3), MOUSE_BUTTON_MASK_LEFT)
	await _botao(para, false)
	_conf(peca.position.is_equal_approx(antes) and h.pode_refazer(), "o mouse não move mais a peça")
	_conf(texto.text.begins_with("Desfeito: mover "), "texto do mover: “%s”" % texto.text)

	# Colar e desfazer com a colada selecionada.
	await _ctrl(KEY_C)
	await _ctrl(KEY_V)
	_conf(lista.quantidade() == 2 and not h.pode_refazer() and bh.botao_refazer().disabled, "colar apaga o refazer")
	await _ctrl(KEY_Z)
	_conf(lista.quantidade() == 1 and _principal.selecao.peca() == null and texto.text == "Desfeito: criar Rolo (cópia)", "desfaz o colar: “%s”" % texto.text)
	await _foto("des_1.png")
	_fim()


func _so_leitura(no: Node) -> LineEdit:
	if no is LineEdit and not (no as LineEdit).editable and (no as LineEdit).is_visible_in_tree():
		return no
	for f in no.get_children():
		var achado: LineEdit = _so_leitura(f)
		if achado != null:
			return achado
	return null


func _ctrl(codigo: Key, shift: bool = false, alt: bool = false) -> void:
	for apertada: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.ctrl_pressed = true
		e.shift_pressed = shift
		e.alt_pressed = alt
		e.pressed = apertada
		Input.parse_input_event(e)
		await _quadros(2)


func _eco(codigo: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = codigo
	e.ctrl_pressed = true
	e.echo = true
	e.pressed = true
	Input.parse_input_event(e)
	await _quadros(2)
