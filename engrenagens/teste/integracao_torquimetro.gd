extends SceneTree
## Teste de integração da 2.7-2: torquímetro e potência no painel (janela virtual 800×600). Foto `torquimetro.png`.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_torquimetro_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	var medidor: Torquimetro = _principal.torquimetro
	await _clicar(_principal.botoes_adicionar.botao("volante").get_global_rect().get_center())
	var volante := _principal.selecao.peca() as PecaVolante
	_conf(not medidor.is_visible_in_tree(), "volante solto: sem torquimetro")
	await _clicar(_principal.botoes_adicionar.botao("motor").get_global_rect().get_center())
	var motor := _principal.selecao.peca() as PecaMotor
	volante.position = EncaixeMotor.saida(motor)
	_conf(EncaixeMotor.encaixar(_principal.pecas, volante), "volante na saida")
	volante.carga = 1.0
	_principal.selecao.selecionar(volante)
	await _quadros(4)
	var rolagem: ScrollContainer = _principal.painel_propriedades.rolagem()
	rolagem.ensure_control_visible(medidor) # em 800x600 o corpo do painel tem 180 px: precisa rolar
	await _quadros(3)
	var area: Rect2 = rolagem.get_global_rect()
	_conf(medidor.is_visible_in_tree() and area.encloses(medidor.get_global_rect()), "rolando aparece inteiro (%s em %s)" % [medidor.get_global_rect(), area])
	_conf(medidor.get_index() == _principal.tacometro.get_index() + 1, "logo abaixo do tacometro")
	_principal.relogio.iniciar()
	for i in 60:
		await physics_frame
	_principal.relogio.pausar()
	await _quadros(2)
	var t: Dictionary = _principal.simulacao.torques(volante)
	var omega: float = _principal.simulacao.omega(volante)
	var watts: float = float(t.get("motor", 0.0)) * omega
	_conf(watts > 10.0 and medidor.texto("Motor", "W") == Unidades.formatar_numero(watts, 1), "W do motor: %s, esperado %f" % [medidor.texto("Motor", "W"), watts])
	_conf(medidor.texto("Cargas", "N·m") == "1", "carga: %s" % medidor.texto("Cargas", "N·m"))
	await _foto("torquimetro.png")
	_principal.selecao.selecionar(motor)
	await _quadros(3)
	_conf(not medidor.is_visible_in_tree(), "motor esconde")
	_fim()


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
		print("ok    integracao_torquimetro (", _conferidas, " conferencias)")
		quit(0)
	else:
		quit(1)
