extends SceneTree
## Teste de integração da 2.7-1: o tacômetro no painel (janela virtual 800×600). Fotos `tacometro*.png`.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_tacometro_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	var medidor: Tacometro = _principal.tacometro
	await _clicar(_principal.botoes_adicionar.botao("volante").get_global_rect().get_center())
	var volante := _principal.selecao.peca() as PecaVolante
	_conf(not medidor.is_visible_in_tree(), "volante solto: sem tacômetro")
	await _clicar(_principal.botoes_adicionar.botao("motor").get_global_rect().get_center())
	var motor := _principal.selecao.peca() as PecaMotor
	_conf(not medidor.is_visible_in_tree(), "motor: sem tacômetro")
	volante.position = EncaixeMotor.saida(motor)
	_conf(EncaixeMotor.encaixar(_principal.pecas, volante), "volante na saída")
	_principal.selecao.selecionar(volante)
	await _quadros(4)
	var tela := Rect2(0, 0, 800, 600)
	_conf(medidor.is_visible_in_tree() and tela.encloses(medidor.get_global_rect()), "na tela (%s)" % medidor.get_global_rect())
	_conf(_principal.painel_propriedades.rolagem().get_global_rect().encloses(medidor.get_global_rect()), "inteiro sem rolar (%s em %s)" % [medidor.get_global_rect(), _principal.painel_propriedades.rolagem().get_global_rect()])
	_conf(medidor.texto() == "0 rpm", "parado: %s" % medidor.texto())
	_principal.relogio.iniciar()
	for i in 60:
		await physics_frame
	_principal.relogio.pausar()
	await _quadros(2)
	var rpm: float = absf(_principal.simulacao.omega(volante)) / Unidades.RPM
	_conf(rpm > 50.0 and medidor.texto() == Tacometro.formatar_rpm(rpm), "acelerando: %s, esperado %f" % [medidor.texto(), rpm])
	await _foto("tacometro.png")
	_principal.selecao.selecionar(motor)
	await _quadros(3)
	_conf(not medidor.is_visible_in_tree(), "outra peça esconde")
	await _clicar(_principal.botoes_adicionar.botao("eixo").get_global_rect().get_center())
	_conf(medidor.is_visible_in_tree() and medidor.texto() == "0 rpm", "eixo novo: 0 (%s)" % medidor.texto())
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
		print("ok    integracao_tacometro (", _conferidas, " conferencias)")
		quit(0)
	else:
		quit(1)
