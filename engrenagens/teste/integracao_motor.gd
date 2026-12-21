extends SceneTree
## Teste de integração da 2.4-1: botão “Motor”, eixo e volante na saída pelo arrasto das setas (janela virtual 800×600).
## Uso como em `testes.md`, item 6b. Foto `motor_*.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null
var _camera: CameraOrbital = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_motor_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	for f in _principal.get_children():
		if f is CameraOrbital:
			_camera = f
	_camera.alvo = Vector3(2.5, 0.3, 2.0) # longe do cilindro de teste
	_camera.distancia = 1.6
	_camera.zoom(0.0)
	await _quadros(3)

	for tipo: String in ["eixo", "mancal", "volante", "motor"]:
		var b: Button = _principal.botoes_adicionar.botao(tipo)
		_conf(b != null and Rect2(0, 0, 800, 600).encloses(b.get_global_rect()), "botão %s na tela" % tipo)
	await _clicar(_principal.botoes_adicionar.botao("motor").get_global_rect().get_center())
	var motor := _principal.selecao.peca() as PecaMotor
	_conf(motor != null, "o clique cria um motor")
	await _clicar(_principal.botoes_adicionar.botao("eixo").get_global_rect().get_center())
	var eixo := _principal.selecao.peca() as PecaEixo
	if motor == null or eixo == null:
		_conf(false, "sem peças")
		_fim()
		return
	var c: Vector3 = motor.position
	_camera.alvo = c + Vector3(0.35, 0.0, 0.0) # o painel cobre a direita
	_camera.zoom(0.0)

	eixo.position = c + Vector3(0.10, 0.0, 0.34)
	await _quadros(3)
	await _arrastar(0, -0.08)
	var preso: Vector3 = c + Vector3(0.0, 0.0, 0.34)
	_conf(eixo.preso_a == motor.id and eixo.position.distance_to(preso) < 1.0e-5, "eixo encaixa na saída (%s, %d)" % [eixo.position - c, eixo.preso_a])
	_principal.selecao.limpar()
	_camera.alvo = c + Vector3(0.0, 0.0, 0.15)
	_camera.distancia = 0.9
	_camera.zoom(0.0)
	await _foto("motor_0_eixo.png")
	_camera.alvo = c + Vector3(0.35, 0.0, 0.0)
	_camera.distancia = 1.6
	_camera.zoom(0.0)
	_principal.selecao.selecionar(eixo)
	await _quadros(3)
	await _ctrl(KEY_Z)
	_conf(eixo.preso_a == 0 and absf(eixo.position.x - c.x - 0.10) < 1.0e-5, "um Ctrl+Z volta tudo")
	await _ctrl(KEY_Y)
	_conf(eixo.preso_a == motor.id and eixo.position.distance_to(preso) < 1.0e-5, "Ctrl+Y encaixa de novo")

	# Mover o motor solta o eixo, no mesmo passo.
	_principal.selecao.selecionar(motor)
	await _quadros(3)
	await _arrastar(0, -0.08)
	_conf(absf(motor.position.x - c.x + 0.08) < 0.011 and eixo.preso_a == 0, "motor movido solta o eixo")
	await _ctrl(KEY_Z)
	_conf(eixo.preso_a == motor.id and motor.position.distance_to(c) < 1.0e-5, "Ctrl+Z volta motor e ligação")

	_principal.selecao.selecionar(eixo)
	await _quadros(3)
	await _arrastar(0, 0.15)
	_conf(eixo.preso_a == 0, "puxar 15 cm solta")
	eixo.position = c + Vector3(3.0, 0.0, 0.0)

	await _clicar(_principal.botoes_adicionar.botao("volante").get_global_rect().get_center())
	var volante := _principal.selecao.peca() as PecaVolante
	volante.position = c + Vector3(0.10, 0.0, 0.11)
	await _quadros(3)
	await _arrastar(0, -0.08)
	_conf(volante.preso_a == motor.id and volante.position.distance_to(c + Vector3(0, 0, 0.11)) < 1.0e-5, "volante encaixa na ponta (%s, %d)" % [volante.position - c, volante.preso_a])
	_principal.selecao.limpar()
	_camera.alvo = c
	_camera.distancia = 0.9
	_camera.zoom(0.0)
	await _foto("motor_1_volante.png")
	_principal.selecao.selecionar(motor)
	_camera.alvo = c + Vector3(0.35, 0.0, 0.0)
	_camera.distancia = 1.6
	_camera.zoom(0.0)
	await _quadros(3)
	await _arrastar(0, -0.08)
	_conf(volante.preso_a == 0, "motor movido solta o volante")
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
		print("ok    integracao_motor (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		quit(1)
