extends SceneTree
## Teste de integração da 1.6-1: tecla Delete na cena principal (janela virtual 800×600), com clique e teclado de
## verdade. Uso como em `testes.md`, item 6b. Fotos `exc_*.png`. Sai com 0 ou 1.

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
	var man: Manipulador = _principal.manipulador
	var painel: PainelPropriedades = _principal.painel_propriedades
	camera.definir_vista(CameraOrbital.Vista.LIVRE)
	camera.alvo = peca.centro_no_mundo()
	camera.distancia = 2.2
	camera.zoom(0.0)
	camera.alvo += camera.global_transform.basis.x * 0.6
	camera.zoom(0.0)
	await _quadros(4)

	await _tecla(KEY_DELETE)
	_conf(lista.quantidade() == 1, "sem seleção o Delete não faz nada")

	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	_conf(_principal.selecao.peca() == peca and painel.visible, "(preparo) o clique seleciona")

	# Campo do nome com foco: o Delete é do texto.
	var nome: LineEdit = painel.find_children("*", "LineEdit", true, false)[0]
	await _clicar(nome.get_global_rect().get_center())
	_conf(nome.has_focus(), "(preparo) o campo do nome tem foco")
	await _tecla(KEY_DELETE)
	_conf(lista.quantidade() == 1, "Delete no campo do nome não exclui")
	await _tecla(KEY_ESCAPE)

	# Volume (só leitura) com foco: também não exclui.
	var volume: LineEdit = painel.campos_material().campo_volume().caixa()
	painel.rolagem().ensure_control_visible(volume)
	await _quadros(3)
	await _clicar(volume.get_global_rect().get_center())
	_conf(volume.has_focus() and not volume.editable, "(preparo) o volume, só leitura, tem foco")
	await _tecla(KEY_DELETE)
	_conf(lista.quantidade() == 1, "Delete no campo de só leitura não exclui")
	await _foto("exc_0_antes.png")

	# Clicar fora do painel solta o foco; aí o Delete exclui.
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	_conf(_principal.selecao.peca() == peca, "(preparo) continua selecionada")
	await _tecla(KEY_DELETE)
	_conf(lista.quantidade() == 0 and not is_instance_valid(peca), "Delete exclui a selecionada")
	_conf(_principal.selecao.peca() == null and not painel.visible and not man.visible, "painel e setas somem")
	var info: String = ""
	for no in _principal.find_children("*", "Label", true, false):
		if (no as Label).text.contains("Peças:"):
			info = (no as Label).text
	_conf(info.contains("Peças: 0") and info.contains("Selecionada: nenhuma"), "o texto atualiza (%s)" % info)
	await _tecla(KEY_DELETE)
	_conf(lista.quantidade() == 0, "Delete com a lista vazia não faz nada")
	await _foto("exc_1_depois.png")

	if _falhas.is_empty():
		print("ok    integracao_excluir (", _conferidas, " conferencias)")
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
