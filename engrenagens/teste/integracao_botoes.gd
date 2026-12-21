extends SceneTree
## Teste de integração da 1.6-3: botões Copiar, Colar e Excluir do painel na cena principal (janela virtual 800×600),
## com clique de verdade. Uso como em `testes.md`, item 6b. Fotos `bot_*.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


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
	var original_x: float = peca.position.x
	var painel: PainelPropriedades = _principal.painel_propriedades
	var botoes: BotoesEdicao = painel.botoes_edicao()
	camera.definir_vista(CameraOrbital.Vista.LIVRE)
	camera.alvo = peca.centro_no_mundo()
	camera.distancia = 2.2
	camera.zoom(0.0)
	camera.alvo += camera.global_transform.basis.x * 0.6
	camera.zoom(0.0)
	await _quadros(4)
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	_conf(_principal.selecao.peca() == peca and painel.visible, "(preparo) o clique seleciona")

	var tela: Rect2 = root.get_visible_rect()
	for b: Button in [botoes.botao_copiar(), botoes.botao_colar(), botoes.botao_excluir()]:
		_conf(b.is_visible_in_tree() and tela.encloses(b.get_global_rect()), "botão inteiro na tela: " + b.text)
		_conf(painel.get_global_rect().encloses(b.get_global_rect()), "botão dentro do painel: " + b.text)
	await _foto("bot_0_sem_copia.png")

	# Colar desligado: clicar não faz nada (nem desmarca a peça).
	await _apertar(botoes.botao_colar())
	_conf(lista.quantidade() == 1 and _principal.selecao.peca() == peca, "Colar desligado não faz nada")

	await _apertar(botoes.botao_copiar())
	_conf(lista.quantidade() == 1 and _principal.area_transferencia.tem(), "Copiar guarda sem criar peça")
	_conf(_principal.selecao.peca() == peca, "Copiar mantém a seleção")
	_conf(not botoes.botao_colar().disabled, "Colar liga depois de copiar")

	await _apertar(botoes.botao_colar())
	_conf(lista.quantidade() == 2, "Colar cria uma peça (%d)" % lista.quantidade())
	if lista.quantidade() != 2:
		_fim() # sem a colada, o resto mexeria em peça errada
		return
	var nova: Peca = _principal.selecao.peca()
	_conf(nova != null and nova != peca and absf(nova.position.x - (original_x + 0.1)) < 1e-6, "colada selecionada, 10 cm ao lado")

	await _apertar(botoes.botao_excluir())
	_conf(lista.quantidade() == 1 and lista.todas()[0] == peca, "Excluir tira só a selecionada")
	if not is_instance_valid(peca) or lista.quantidade() != 1:
		_fim()
		return
	_conf(_principal.selecao.peca() == null and not painel.visible, "sem seleção depois de excluir")

	# Campo em edição (sem Enter): o clique no Copiar confirma antes de copiar.
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	var nome: LineEdit = painel.campo_nome().caixa()
	await _clicar(nome.get_global_rect().get_center())
	_conf(nome.has_focus(), "(preparo) o campo do nome tem foco")
	nome.text = "Rolo"
	await _apertar(botoes.botao_copiar())
	_conf(peca.nome == "Rolo" and not nome.has_focus(), "o clique confirma o nome (%s)" % peca.nome)
	await _apertar(botoes.botao_colar())
	nova = _principal.selecao.peca()
	_conf(nova != null and nova.nome == "Rolo (cópia)", "copiou o nome novo")
	await _foto("bot_1_colada.png")

	# Excluir com o foco num campo: o botão vale (diferente da tecla Delete).
	await _clicar(painel.campo_nome().caixa().get_global_rect().get_center())
	await _apertar(botoes.botao_excluir())
	_conf(lista.quantidade() == 1 and lista.todas()[0] == peca, "Excluir vale com o campo em foco")

	# Excluir a última e colar pelo teclado continua funcionando.
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	await _apertar(botoes.botao_excluir())
	_conf(lista.quantidade() == 0 and not painel.visible, "Excluir a última peça")
	_fim()


func _fim() -> void:
	if _falhas.is_empty():
		print("ok    integracao_botoes (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		quit(1)


func _conf(condicao: bool, mensagem: String) -> void:
	_conferidas += 1
	if not condicao:
		_falhas.append(mensagem)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _apertar(b: Button) -> void:
	await _clicar(b.get_global_rect().get_center())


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


func _foto(nome: String) -> void:
	await _quadros(3)
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + "/" + nome)
