extends SceneTree
## Teste de integração da 2.2-4: volante encaixa no eixo, o eixo leva o volante, J do conjunto (janela virtual 800×600).
## Uso como em `testes.md`, item 6b. Foto `ve_0_conjunto.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null
var _camera: CameraOrbital = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_volante_eixo_autosave.json"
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

	await _clicar(_principal.botoes_adicionar.botao("eixo").get_global_rect().get_center())
	var eixo := _principal.selecao.peca() as PecaEixo
	await _clicar(_principal.botoes_adicionar.botao("volante").get_global_rect().get_center())
	var vol := _principal.selecao.peca() as PecaVolante
	_conf(eixo != null and vol != null and vol.preso_a == 0, "criar não prende")
	if eixo == null or vol == null:
		_fim()
		return
	var p := Vector3(2.5, 0.4, 2.0)
	eixo.position = p
	vol.position = p + Vector3(0.10, 0.0, 0.1)
	_camera.alvo = p + Vector3(0.35, 0.0, 0.0)
	_camera.zoom(0.0)
	_principal.selecao.limpar()
	_principal.selecao.selecionar(vol)
	await _quadros(3)
	var no_eixo: Vector3 = p + Vector3(0, 0, 0.1)
	await _arrastar(0, -0.08)
	_conf(vol.preso_a == eixo.id and vol.position.distance_to(no_eixo) < 1.0e-5, "volante solto perto encaixa (%s, %d)" % [vol.position - p, vol.preso_a])
	await _ctrl(KEY_Z)
	_conf(vol.preso_a == 0 and vol.position.distance_to(p + Vector3(0.10, 0, 0.1)) < 1.0e-5, "um Ctrl+Z desfaz o encaixe")
	await _ctrl(KEY_Y)
	_conf(vol.preso_a == eixo.id and vol.position.distance_to(no_eixo) < 1.0e-5, "Ctrl+Y encaixa de novo")

	_principal.selecao.selecionar(eixo)
	await _quadros(3)
	await _arrastar(0, 0.15)
	var passo: Vector3 = eixo.position - p
	_conf(absf(passo.x - 0.15) < 0.011 and vol.position.distance_to(no_eixo + passo) < 1.0e-5 and vol.preso_a == eixo.id, "arrastar o eixo leva o volante (%s)" % str(vol.position - eixo.position))
	await _ctrl(KEY_Z)
	_conf(eixo.position.distance_to(p) < 1.0e-5 and vol.position.distance_to(no_eixo) < 1.0e-5, "um Ctrl+Z volta os dois")
	await _ctrl(KEY_Y)
	_conf(vol.position.distance_to(no_eixo + passo) < 1.0e-5, "Ctrl+Y leva os dois")
	await _ctrl(KEY_Z)

	var campo: CampoUnidade = _principal.painel_propriedades.campos_posicao().campo_eixo(1)
	campo.digitar("1 m")
	await _quadros(2)
	_conf(vol.position.distance_to(Vector3(p.x, 1.0, p.z + 0.1)) < 1.0e-5 and vol.preso_a == eixo.id, "Y digitado no eixo leva o volante")
	await _ctrl(KEY_Z)
	_conf(vol.position.distance_to(no_eixo) < 1.0e-5, "um Ctrl+Z desfaz o digitado")

	# Encurtar o eixo deixa o volante além da ponta: solta, no mesmo passo.
	_principal.painel_propriedades.campos_cilindro().campo_comprimento().digitar("10 cm")
	await _quadros(2)
	_conf(vol.preso_a == 0, "eixo encurtado solta")
	await _ctrl(KEY_Z)
	_conf(vol.preso_a == eixo.id and eixo.comprimento == 0.5, "Ctrl+Z prende de novo")

	# Excluir o eixo solta; desfazer prende de volta.
	var id_eixo: int = eixo.id
	_principal.excluir_selecionada()
	await _quadros(3)
	_conf(vol.preso_a == 0, "excluir o eixo solta o volante")
	await _ctrl(KEY_Z)
	eixo = lista.por_id(id_eixo) as PecaEixo
	_conf(eixo != null and vol.preso_a == id_eixo, "desfazer a exclusão prende de novo")

	_principal.selecao.selecionar(vol)
	await _quadros(3)
	var inercia: CamposInercia = _principal.campos_inercia
	var esperado: float = Inercia.eixo(eixo.massa(), eixo.raio) + Inercia.disco(vol.massa(), vol.raio)
	_conf(inercia.campo_conjunto().is_visible_in_tree() and absf(inercia.campo_conjunto().valor_si() - esperado) < 1.0e-9, "J do conjunto na tela (%f)" % esperado)
	var rolagem: Node = inercia.get_parent()
	while rolagem != null and not rolagem is ScrollContainer:
		rolagem = rolagem.get_parent()
	if rolagem != null:
		(rolagem as ScrollContainer).ensure_control_visible(inercia.campo_conjunto())
	await _foto("ve_0_conjunto.png")

	# Arrasto do volante para longe solta.
	await _arrastar(0, 0.15)
	_conf(vol.preso_a == 0, "volante arrastado 15 cm solta")
	await _ctrl(KEY_Z)
	_conf(vol.preso_a == eixo.id and vol.position.distance_to(no_eixo) < 1.0e-5, "Ctrl+Z volta o volante ao eixo")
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
		print("ok    integracao_volante_eixo (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		quit(1)
