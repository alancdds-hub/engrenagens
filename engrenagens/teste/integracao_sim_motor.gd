extends SceneTree
## Teste de integração da 2.4-3: caixa “Motor ligado” na cena e o volante acelerando (janela virtual 800×600).
## Uso como em `testes.md`, item 6b. Fotos `sim_motor*.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_sim_motor_autosave.json"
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
	await _quadros(4)
	var caixa: CheckBox = _principal.campos_motor.caixa_ligado()
	_conf(caixa.is_visible_in_tree() and Rect2(0, 0, 800, 600).encloses(caixa.get_global_rect()) and caixa.button_pressed, "caixa na tela e marcada (%s)" % caixa.get_global_rect())
	await _clicar(caixa.get_global_rect().get_center())
	_conf(not motor.ligado and not caixa.button_pressed, "o clique desliga")
	await _ctrl(KEY_Z)
	_conf(motor.ligado and caixa.button_pressed, "Ctrl+Z religa")
	await _ctrl(KEY_Y)
	_conf(not motor.ligado, "Ctrl+Y desliga")
	_principal.relogio.iniciar()
	await _fisica(30)
	_conf(volante.angulo_sim == 0.0, "desligado não gira")
	await _clicar(caixa.get_global_rect().get_center())
	await _fisica(60)
	var c: IntegradorRotacional = _principal.simulacao.integrador(volante)
	_conf(motor.ligado and c.omega > 5.0 and volante.angulo_sim != 0.0, "ligado: o volante acelera (ω = %f)" % c.omega)
	await _foto("sim_motor.png")
	await _clicar(caixa.get_global_rect().get_center())
	var w: float = c.omega
	await _fisica(30)
	_conf(not motor.ligado and absf(c.omega - w) < 1.0e-9 and w > 0.0, "desligado rodando: segue girando")
	await _foto("sim_motor_2.png")
	_conf(_principal.relogio.aviso == "", "sem aviso")
	_principal.selecao.selecionar(volante)
	await _quadros(3)
	_conf(not caixa.is_visible_in_tree(), "outra peça esconde a caixa")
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
		print("ok    integracao_sim_motor (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		quit(1)
