extends SceneTree
## Teste de integração da 2.7-4: fixar os medidores numa peça (janela virtual 800×600). Fotos `medicao_*.png`.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_medicao_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	var caixa: CamposMedicao = _principal.campos_medicao
	await _clicar(_principal.botoes_adicionar.botao("volante").get_global_rect().get_center())
	var volante := _principal.selecao.peca() as PecaVolante
	await _clicar(_principal.botoes_adicionar.botao("motor").get_global_rect().get_center())
	var motor := _principal.selecao.peca() as PecaMotor
	volante.position = EncaixeMotor.saida(motor)
	_conf(EncaixeMotor.encaixar(_principal.pecas, volante), "volante na saida")
	volante.carga = 1.0
	_principal.selecao.selecionar(volante)
	await _quadros(4)
	_conf(caixa.is_visible_in_tree() and caixa.get_index() == _principal.grafico.get_index() + 1, "caixa abaixo do grafico")
	var rolagem: ScrollContainer = _principal.painel_propriedades.rolagem()
	rolagem.ensure_control_visible(caixa)
	await _quadros(3)
	await _clicar(caixa.get_global_rect().get_center())
	_conf(_principal.medicao.fixa() == volante, "clique fixa o volante")
	_principal.relogio.iniciar()
	for i in 120:
		await physics_frame
	await _clicar(_principal.botoes_adicionar.botao("mancal").get_global_rect().get_center())
	var mancal: Peca = _principal.selecao.peca()
	var antes: int = _principal.grafico.quantidade()
	for i in 60:
		await physics_frame
	_principal.relogio.pausar()
	await _quadros(3)
	_conf(mancal is PecaMancal and _principal.tacometro.is_visible_in_tree() and _principal.torquimetro.is_visible_in_tree() and _principal.grafico.is_visible_in_tree(), "mancal selecionado: os 3 medidores seguem")
	_conf(antes > 40 and _principal.grafico.quantidade() > antes, "serie continua: %d -> %d" % [antes, _principal.grafico.quantidade()])
	_conf(_principal.tacometro.texto() == Tacometro.formatar_rpm(absf(_principal.simulacao.omega(volante)) / Unidades.RPM), "rpm e a do volante")
	rolagem.scroll_vertical = 0
	await _foto("medicao_fixa.png")
	rolagem.ensure_control_visible(caixa)
	await _foto("medicao_caixa.png")
	await _clicar(caixa.get_global_rect().get_center())
	await _quadros(3)
	_conf(_principal.medicao.fixa() == null and not _principal.tacometro.is_visible_in_tree() and not caixa.is_visible_in_tree(), "soltar no mancal: medidores somem")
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
		print("ok    integracao_medicao (", _conferidas, " conferencias)")
		quit(0)
	else:
		quit(1)
