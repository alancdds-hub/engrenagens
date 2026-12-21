extends SceneTree
## Teste de integração da 1.6-2: Ctrl+C e Ctrl+V na cena principal (janela virtual 800×600), com clique e teclado de
## verdade. Uso como em `testes.md`, item 6b. Fotos `cop_*.png`. Sai com 0 ou 1.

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
	camera.definir_vista(CameraOrbital.Vista.LIVRE)
	camera.alvo = peca.centro_no_mundo()
	camera.distancia = 2.2
	camera.zoom(0.0)
	camera.alvo += camera.global_transform.basis.x * 0.6
	camera.zoom(0.0)
	await _quadros(4)
	var clique: Vector2 = camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05))

	# Sem seleção e sem nada copiado: nada acontece.
	await _tecla(KEY_C, true)
	await _tecla(KEY_V, true)
	_conf(lista.quantidade() == 1, "sem seleção, Ctrl+C e Ctrl+V não criam nada")

	await _clicar(clique)
	_conf(_principal.selecao.peca() == peca and painel.visible, "(preparo) o clique seleciona")

	# Ctrl+C e Ctrl+V.
	await _tecla(KEY_C, true)
	_conf(lista.quantidade() == 1 and _principal.area_transferencia.tem(), "Ctrl+C guarda sem criar peça")
	await _tecla(KEY_V, true)
	_conf(lista.quantidade() == 2, "Ctrl+V cria uma peça (%d)" % lista.quantidade())
	var nova: Peca = _principal.selecao.peca()
	_conf(nova != null and nova != peca and nova.id == 2, "a colada fica selecionada")
	if nova != null:
		_conf(absf(nova.position.x - (original_x + 0.1)) < 1e-6, "10 cm ao lado (%s)" % nova.position)
		_conf(nova.nome.ends_with("(cópia)"), "nome com cópia (%s)" % nova.nome)
	_conf(painel.visible, "o painel mostra a colada")
	await _foto("cop_0_colada.png")

	# V sem Ctrl (com algo copiado) não cola.
	await _tecla(KEY_V)
	_conf(lista.quantidade() == 2, "V sem Ctrl não cola")

	# Ctrl+V de novo: outra peça.
	await _tecla(KEY_V, true)
	_conf(lista.quantidade() == 3 and _principal.selecao.id() == 3, "segundo Ctrl+V: terceira peça, selecionada")

	# Campo do nome com foco: Ctrl+C e Ctrl+V são do texto.
	var nome: LineEdit = painel.find_children("*", "LineEdit", true, false)[0]
	await _clicar(nome.get_global_rect().get_center())
	_conf(nome.has_focus(), "(preparo) o campo do nome tem foco")
	await _tecla(KEY_V, true)
	_conf(lista.quantidade() == 3, "Ctrl+V no campo do nome não cola peça")
	await _tecla(KEY_ESCAPE)

	# Volume (só leitura) com foco: também não.
	var volume: LineEdit = painel.campos_material().campo_volume().caixa()
	painel.rolagem().ensure_control_visible(volume)
	await _quadros(3)
	await _clicar(volume.get_global_rect().get_center())
	_conf(volume.has_focus() and not volume.editable, "(preparo) o volume, só leitura, tem foco")
	await _tecla(KEY_V, true)
	_conf(lista.quantidade() == 3, "Ctrl+V no campo de só leitura não cola peça")
	await _foto("cop_1_foco.png")

	if _falhas.is_empty():
		print("ok    integracao_copiar (", _conferidas, " conferencias)")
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


func _tecla(codigo: Key, ctrl: bool = false) -> void:
	for apertado: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertado
		e.ctrl_pressed = ctrl
		Input.parse_input_event(e)
	await _quadros(2)


func _foto(nome: String) -> void:
	await _quadros(3)
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + "/" + nome)
