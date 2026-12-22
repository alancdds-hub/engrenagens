extends SceneTree
## Teste de integração da 2.5-3: carga e freio no painel da cena (janela virtual 800×600).
## Uso como em `testes.md`, item 6b. Fotos `carga*.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_carga_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	await _clicar(_principal.botoes_adicionar.botao("volante").get_global_rect().get_center())
	var volante := _principal.selecao.peca() as PecaVolante
	await _clicar(_principal.botoes_adicionar.botao("motor").get_global_rect().get_center())
	var motor := _principal.selecao.peca() as PecaMotor
	if motor == null or volante == null:
		_conf(false, "sem peças")
		_fim()
		return
	volante.position = EncaixeMotor.saida(motor)
	_conf(EncaixeMotor.encaixar(_principal.pecas, volante), "volante na saída")
	_principal.selecao.selecionar(volante)
	await _quadros(4)
	var cc: CamposCarga = _principal.campos_carga
	var rolagem: ScrollContainer = _principal.painel_propriedades.rolagem()
	rolagem.ensure_control_visible(cc.controle_freio())
	await _quadros(4)
	var area: Rect2 = rolagem.get_global_rect()
	_conf(cc.is_visible_in_tree() and area.encloses(cc.controle_freio().get_global_rect()), "freio na tela (%s em %s)" % [cc.controle_freio().get_global_rect(), area])

	cc.campo_carga().digitar("1,5")
	cc.campo_por_rpm().digitar("2")
	_conf(volante.carga == 1.5 and absf(volante.carga_k - 2.0 / (1000.0 * Unidades.RPM)) < 1.0e-12, "campos gravam na peça")
	await _ctrl(KEY_Z)
	_conf(volante.carga_k == 0.0 and volante.carga == 1.5, "Ctrl+Z desfaz só a carga por rpm")
	_conf(cc.campo_por_rpm().valor_si() == 0.0, "o campo acompanha o desfazer")
	await _ctrl(KEY_Y)
	_conf(volante.carga_k > 0.0, "Ctrl+Y refaz")
	cc.campo_carga().digitar("-1")
	_conf(volante.carga == 1.5 and _principal.painel_propriedades.texto_aviso() != "", "negativa recusada com aviso")

	# Arrasto do freio com o mouse: do começo até perto do fim, um passo só.
	for i in 2: # o aviso acabou de encolher a rolagem
		rolagem.ensure_control_visible(cc.controle_freio())
		await _quadros(3)
	var r: Rect2 = cc.controle_freio().get_global_rect()
	var y: float = r.get_center().y
	await _botao(Vector2(r.position.x + 10.0, y), true)
	for f: float in [0.3, 0.5, 0.7]:
		var mov := InputEventMouseMotion.new()
		mov.position = Vector2(r.position.x + r.size.x * f, y)
		mov.global_position = mov.position
		mov.button_mask = MOUSE_BUTTON_MASK_LEFT
		Input.parse_input_event(mov)
		await _quadros(2)
	await _botao(Vector2(r.position.x + r.size.x * 0.7, y), false)
	var freio: float = volante.freio
	_conf(freio > 0.55 and freio < 0.85, "arrasto do freio (%f)" % freio)
	_conf(_principal.selecao.peca() == volante, "arrasto não troca a seleção")
	_conf(cc.texto_freio().begins_with("Freio: %d%%" % roundi(freio * 100.0)), "texto do freio (%s)" % cc.texto_freio())
	await _foto("carga.png")
	await _ctrl(KEY_Z)
	_conf(volante.freio == 0.0 and cc.controle_freio().value == 0.0, "um Ctrl+Z solta o freio inteiro (%f)" % volante.freio)
	await _ctrl(KEY_Y)
	_conf(volante.freio == freio, "Ctrl+Y devolve o freio")

	# Simulação: motor de 4 N·m contra mais que isso fica parado; só com a carga por rpm, anda.
	_principal.relogio.iniciar()
	await _fisica(60)
	var c: IntegradorRotacional = _principal.simulacao.integrador(volante)
	_conf(c.omega == 0.0, "freado não sai do lugar (ω = %f)" % c.omega)
	cc.controle_freio().value = 0.0
	await _fisica(60)
	_conf(c.omega > 3.0, "freio solto: anda (ω = %f)" % c.omega)
	_principal.selecao.selecionar(motor)
	await _quadros(3)
	_conf(not cc.is_visible_in_tree(), "motor esconde o bloco")
	_principal.selecao.selecionar(volante)
	await _quadros(3)
	rolagem.ensure_control_visible(cc.controle_freio())
	await _foto("carga_2.png")
	_conf(_principal.relogio.aviso == "", "sem aviso")
	_fim()


func _fisica(n: int) -> void:
	for i in n:
		await physics_frame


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
		print("ok    integracao_carga (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		quit(1)
