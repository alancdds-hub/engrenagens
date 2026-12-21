extends SceneTree
## Teste de integração da 2.2-1: botão “Adicionar: Volante” na cena principal (janela virtual 800×600).
## Uso como em `testes.md`, item 6b. Fotos `vol_*.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_volante_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	var camera: CameraOrbital = null
	for f in _principal.get_children():
		if f is CameraOrbital:
			camera = f
	var lista: ListaPecas = _principal.pecas
	var painel: PainelPropriedades = _principal.painel_propriedades
	var botao: Button = _principal.botoes_adicionar.botao("volante")
	var tela := Rect2(Vector2.ZERO, Vector2(800.0, 600.0))
	_conf(tela.encloses(_principal.botoes_adicionar.get_global_rect()), "a linha Adicionar cabe na tela")
	camera.alvo = Vector3(-0.8, 0.3, 0.8)
	camera.distancia = 1.6
	camera.zoom(0.0)
	await _quadros(3)
	await _clicar(botao.get_global_rect().get_center())
	var v := _principal.selecao.peca() as PecaVolante
	_conf(lista.quantidade() == 2 and v != null and painel.visible, "o clique cria o volante selecionado")
	if v != null:
		var na_tela: Vector2 = camera.unproject_position(v.position)
		_conf(tela.has_point(na_tela) and not painel.get_global_rect().has_point(na_tela), "à vista, fora do painel")
		await _foto("vol_0_novo.png")
		v.rotation.z = PI * 0.5
		await _quadros(3)
		var ponta: Vector3 = v.risco[0].global_position - v.global_position
		_conf(ponta.y > 0.05 and absf(ponta.x + ponta.y) < 1.0e-5, "girado 90°, o risco vai de 45° para 135° (%s)" % str(ponta))
		await _foto("vol_1_girado.png")
		await _ctrl(KEY_Z)
		_conf(lista.quantidade() == 1, "Ctrl+Z tira o volante")
	DirAccess.remove_absolute(_principal.caminho_autosave)
	for f in _falhas:
		print("FALHA ", f)
	print("ok    integracao_volante" if _falhas.is_empty() else "FALHA integracao_volante")
	quit(0 if _falhas.is_empty() else 1)


func _clicar(onde: Vector2) -> void:
	for apertado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = apertado
		e.position = onde
		e.global_position = onde
		Input.parse_input_event(e)
		await _quadros(2)


func _ctrl(tecla: Key) -> void:
	for apertado in [true, false]:
		var e := InputEventKey.new()
		e.keycode = tecla
		e.physical_keycode = tecla
		e.ctrl_pressed = true
		e.pressed = apertado
		Input.parse_input_event(e)
		await _quadros(2)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://teste/saida")
	root.get_texture().get_image().save_png("res://teste/saida/" + nome)


func _conf(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append(mensagem)
