extends SceneTree
## Teste de integração da 2.1-4: botões “Mancal” e “Eixo” e arrasto das setas com o mouse (janela virtual 800×600).
## Uso como em `testes.md`, item 6b. Foto `man_0_encaixado.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null
var _camera: CameraOrbital = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_mancal_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	for f in _principal.get_children():
		if f is CameraOrbital:
			_camera = f
	var lista: ListaPecas = _principal.pecas
	_camera.alvo = Vector3(2.5, 0.3, 2.0) # longe do cilindro de teste
	_camera.distancia = 1.6
	_camera.zoom(0.0)
	await _quadros(3)

	var botao: Button = _principal.botoes_adicionar.botao("mancal")
	_conf(botao != null and Rect2(0, 0, 800, 600).encloses(botao.get_global_rect()), "botão Mancal na tela")
	await _clicar(botao.get_global_rect().get_center())
	var mancal := _principal.selecao.peca() as PecaMancal
	_conf(mancal != null, "o clique cria um mancal")
	await _clicar(_principal.botoes_adicionar.botao("eixo").get_global_rect().get_center())
	var eixo := _principal.selecao.peca() as PecaEixo
	_conf(eixo != null and eixo.preso_a == 0, "criar o eixo não prende")
	if mancal == null or eixo == null:
		_fim()
		return
	var furo: Vector3 = mancal.position
	# Peças à esquerda do centro: o painel cobre a direita da tela.
	_camera.alvo = furo + Vector3(0.35, 0.0, 0.0)
	_camera.zoom(0.0)
	await _quadros(3)

	# Eixo a 10 cm de lado; arrastar X até 2 cm do furo encaixa.
	eixo.position = furo + Vector3(0.10, 0.0, -0.1)
	await _quadros(3)
	await _arrastar(0, -0.08)
	_conf(eixo.preso_a == mancal.id and eixo.position.distance_to(furo + Vector3(0, 0, -0.1)) < 1.0e-5, "soltou perto: encaixa (%s, %d)" % [eixo.position - furo, eixo.preso_a])
	# De perto e sem as setas, para ver o furo.
	_principal.selecao.limpar()
	var alvo: Vector3 = _camera.alvo
	_camera.alvo = furo
	_camera.distancia = 0.35
	_camera.zoom(0.0)
	await _foto("man_0_encaixado.png")
	_camera.alvo = alvo
	_camera.distancia = 1.6
	_camera.zoom(0.0)
	_principal.selecao.selecionar(eixo)
	await _quadros(3)
	await _ctrl(KEY_Z)
	_conf(eixo.preso_a == 0 and eixo.position.distance_to(furo + Vector3(0.10, 0.0, -0.1)) < 1.0e-5, "um Ctrl+Z volta tudo (%s)" % str(eixo.position - furo))
	await _ctrl(KEY_Y)
	_conf(eixo.preso_a == mancal.id and eixo.position.distance_to(furo + Vector3(0, 0, -0.1)) < 1.0e-5, "Ctrl+Y encaixa de novo")

	# Puxão curto volta para o furo; puxão longo solta.
	var passos: int = _principal.ligacao.historico.quantos_para_desfazer()
	await _arrastar(0, 0.02)
	_conf(eixo.preso_a == mancal.id and eixo.position.distance_to(furo + Vector3(0, 0, -0.1)) < 1.0e-5, "2 cm: volta ao furo")
	_conf(_principal.ligacao.historico.quantos_para_desfazer() == passos, "sem mudança, sem passo")
	await _arrastar(0, 0.15)
	_conf(eixo.preso_a == 0 and absf(eixo.position.x - furo.x - 0.15) < 0.011, "15 cm: solta")
	await _ctrl(KEY_Z)
	_conf(eixo.preso_a == mancal.id, "Ctrl+Z prende de novo")

	# Valor digitado longe solta no mesmo passo.
	var campo: CampoUnidade = _principal.painel_propriedades.campos_posicao().campo_eixo(1)
	campo.digitar("1 m")
	await _quadros(2)
	_conf(eixo.preso_a == 0 and eixo.position.y == 1.0, "digitar longe solta")
	await _ctrl(KEY_Z)
	_conf(eixo.preso_a == mancal.id and absf(eixo.position.y - furo.y) < 1.0e-5, "um Ctrl+Z desfaz o digitado")

	# Mover o mancal solta o eixo; um Ctrl+Z volta os dois.
	_principal.selecao.selecionar(mancal)
	await _quadros(3)
	await _arrastar(0, -0.06)
	_conf(absf(mancal.position.x - furo.x + 0.06) < 0.011 and eixo.preso_a == 0, "mancal movido solta o eixo (%s)" % str(mancal.position - furo))
	await _ctrl(KEY_Z)
	_conf(eixo.preso_a == mancal.id and mancal.position.distance_to(furo) < 1.0e-5, "Ctrl+Z volta mancal e ligação")
	_fim()


## Arrasta a seta `qual` da peça selecionada por `quanto` metros.
func _arrastar(qual: int, quanto: float) -> void:
	var man: Manipulador = _principal.manipulador
	var dir: Vector3 = Manipulador.direcao_do_eixo(qual)
	var de: Vector2 = _camera.unproject_position(man.position + dir * 0.85 * man.scale.x)
	var para: Vector2 = _camera.unproject_position(man.position + dir * (0.85 * man.scale.x + quanto))
	await _botao(de, true)
	_conf(man.arrastando and man.eixo_do_arrasto() == qual, "pegou a seta %d" % qual)
	for p: Vector2 in [de.lerp(para, 0.5), para]:
		var mov := InputEventMouseMotion.new()
		mov.position = p
		mov.global_position = p
		mov.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(mov)
		await _quadros(2)
	await _botao(para, false)


func _botao(p: Vector2, apertado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.global_position = p
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = apertado
	e.button_mask = MOUSE_BUTTON_MASK_LEFT if apertado else 0
	Input.parse_input_event(e)
	await _quadros(2)


func _clicar(p: Vector2) -> void:
	var mov := InputEventMouseMotion.new()
	mov.position = p
	mov.global_position = p
	Input.parse_input_event(mov)
	await _quadros(1)
	await _botao(p, true)
	await _botao(p, false)


func _ctrl(codigo: Key) -> void:
	root.gui_release_focus()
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
		print("FALHA ", mensagem)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _foto(nome: String) -> void:
	await _quadros(3)
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + "/" + nome)


func _fim() -> void:
	DirAccess.remove_absolute(_principal.caminho_autosave)
	if _falhas.is_empty():
		print("ok    integracao_mancal (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		quit(1)
