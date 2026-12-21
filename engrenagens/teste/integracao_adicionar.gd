extends SceneTree
## Teste de integração da 2.1-2: botão “Adicionar: Eixo” na cena principal (janela virtual 800×600), com clique e
## teclado de verdade. Uso como em `testes.md`, item 6b. Fotos `adi_*.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_adicionar_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	var camera: CameraOrbital = null
	for f in _principal.get_children():
		if f is CameraOrbital:
			camera = f
	var lista: ListaPecas = _principal.pecas
	var cilindro: Peca = lista.todas()[0]
	var painel: PainelPropriedades = _principal.painel_propriedades
	var botao: Button = _principal.botoes_adicionar.botao("eixo")
	var tela := Rect2(Vector2.ZERO, Vector2(800.0, 600.0))
	_conf(botao.is_visible_in_tree() and not painel.visible, "o botão aparece sem seleção")
	_conf(tela.encloses(botao.get_global_rect()), "o botão cabe na tela")

	# Vista inicial: o alvo está dentro do cubo de escala, o eixo nasce em cima dele.
	await _clicar(botao.get_global_rect().get_center())
	_conf(lista.quantidade() == 2, "o clique cria uma peça")
	var eixo: Peca = _principal.selecao.peca()
	_conf(eixo != null and eixo.tipo == "eixo" and painel.visible, "o eixo novo fica selecionado")
	if eixo == null:
		_fim()
		return
	var id: int = eixo.id
	var onde: Vector3 = eixo.position
	_conf(onde.distance_to(Vector3(0.5, 1.0125, 0.5)) < 1.0e-5, "em cima do cubo (%s)" % str(onde))
	var na_tela: Vector2 = camera.unproject_position(onde)
	_conf(tela.has_point(na_tela) and not painel.get_global_rect().has_point(na_tela), "à vista, fora do painel")
	_conf(painel.get_global_rect().end.y <= 600.0, "o painel não passa da tela (%s)" % str(painel.get_global_rect()))
	await _foto("adi_0_em_cima_do_cubo.png")

	await _ctrl(KEY_Z)
	_conf(lista.quantidade() == 1 and lista.por_id(id) == null, "Ctrl+Z tira o eixo")
	await _ctrl(KEY_Y)
	var volta: Peca = lista.por_id(id)
	_conf(volta != null and volta.tipo == "eixo" and volta.position.distance_to(onde) < 1.0e-5, "Ctrl+Y o traz de volta")

	# Espaço simula e não aperta o botão.
	await _tecla(KEY_SPACE)
	_conf(lista.quantidade() == 2 and _principal.relogio.rodando, "o Espaço não cria peça")
	await _tecla(KEY_SPACE)

	# Outra vista: nasce no centro da tela.
	camera.alvo = Vector3(2.5, 0.3, 2.0)
	camera.distancia = 2.0
	camera.zoom(0.0)
	await _quadros(3)
	await _clicar(botao.get_global_rect().get_center())
	var segundo: Peca = _principal.selecao.peca()
	_conf(lista.quantidade() == 3 and segundo != null and segundo.position.distance_to(camera.alvo) < 1.0e-5, "no alvo da câmera")
	if segundo != null:
		_conf(camera.unproject_position(segundo.position).distance_to(Vector2(400.0, 300.0)) < 1.0, "no centro da tela")
	await _foto("adi_1_no_centro.png")

	# Nome digitado sem Enter fica na peça que estava selecionada.
	_principal.selecao.selecionar(cilindro)
	await _quadros(3)
	var nome: LineEdit = painel.campo_nome().caixa()
	await _clicar(nome.get_global_rect().get_center())
	nome.text = "Polia"
	await _clicar(botao.get_global_rect().get_center())
	var terceiro: Peca = _principal.selecao.peca()
	_conf(cilindro.nome == "Polia", "o nome ficou no cilindro (%s)" % cilindro.nome)
	_conf(terceiro != null and terceiro != cilindro and terceiro.nome == "Eixo %d" % terceiro.id, "o novo tem o nome padrão")
	await _ctrl(KEY_Z)
	_conf(lista.quantidade() == 3 and cilindro.nome == "Polia", "o primeiro Ctrl+Z tira só o eixo")
	_fim()


func _fim() -> void:
	DirAccess.remove_absolute(_principal.caminho_autosave)
	if _falhas.is_empty():
		print("ok    integracao_adicionar (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		quit(1)


func _ctrl(codigo: Key) -> void:
	for apertado: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.ctrl_pressed = true
		e.pressed = apertado
		Input.parse_input_event(e)
	await _quadros(3)


func _conf(condicao: bool, mensagem: String) -> void:
	_conferidas += 1
	if not condicao:
		_falhas.append(mensagem)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _clicar(p: Vector2) -> void:
	var mov := InputEventMouseMotion.new()
	mov.position = p
	mov.global_position = p
	Input.parse_input_event(mov)
	await _quadros(1)
	for apertado: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.position = p
		e.global_position = p
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = apertado
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if apertado else 0
		Input.parse_input_event(e)
		await _quadros(2)


func _tecla(codigo: Key) -> void:
	for apertado: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertado
		Input.parse_input_event(e)
	await _quadros(2)


func _foto(nome: String) -> void:
	await _quadros(3)
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + "/" + nome)
