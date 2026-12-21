extends SceneTree
## Teste de integração da 2.1-5: atrito digitado no painel da cena e Ctrl+Z (janela virtual 800×600).
## Uso como em `testes.md`, item 6b. Foto `atr_0_painel.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	var principal: Node = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	principal.caminho_autosave = "user://teste_atrito_autosave.json"
	DirAccess.remove_absolute(principal.caminho_autosave)
	root.add_child(principal)
	await _quadros(4)
	var botao: Button = principal.botoes_adicionar.botao("mancal")
	await _clicar(botao.get_global_rect().get_center())
	var mancal := principal.selecao.peca() as PecaMancal
	_conf(mancal != null, "o clique cria um mancal")
	if mancal != null:
		var campos: CamposMancal = principal.painel_propriedades.campos_mancal()
		var rolagem: ScrollContainer = principal.painel_propriedades.rolagem()
		for par: Array in [[campos.campo_viscoso(), "0,0025"], [campos.campo_seco(), "0,015"]]:
			var caixa: LineEdit = par[0].caixa()
			rolagem.ensure_control_visible(caixa)
			await _quadros(2)
			await _clicar(caixa.get_global_rect().get_center())
			_conf(caixa.has_focus(), "a caixa pega o foco")
			caixa.text = par[1]
			await _tecla(KEY_ENTER, false)
		_conf(mancal.atrito_viscoso == 0.0025 and mancal.atrito_seco == 0.015, "Enter muda a peça")
		await _quadros(2)
		await RenderingServer.frame_post_draw
		DirAccess.make_dir_recursive_absolute("res://teste/saida")
		root.get_texture().get_image().save_png("res://teste/saida/atr_0_painel.png")
		await _tecla(KEY_Z, true)
		_conf(mancal.atrito_seco == 0.0 and mancal.atrito_viscoso == 0.0025, "Ctrl+Z desfaz o seco")
	print("integracao_atrito: ", "OK" if _falhas.is_empty() else "FALHA " + str(_falhas))
	quit(0 if _falhas.is_empty() else 1)


func _conf(ok: bool, texto: String) -> void:
	if not ok:
		_falhas.append(texto)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _clicar(onde: Vector2) -> void:
	for apertado: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if apertado else 0
		e.pressed = apertado
		e.position = onde
		e.global_position = onde
		Input.parse_input_event(e)
		await _quadros(2)


func _tecla(codigo: Key, ctrl: bool) -> void:
	for apertado: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.ctrl_pressed = ctrl
		e.pressed = apertado
		Input.parse_input_event(e)
		await _quadros(2)
