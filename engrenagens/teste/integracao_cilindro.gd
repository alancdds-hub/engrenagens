extends SceneTree
## Teste de integração da 1.5-5: raio e comprimento digitados no painel, na cena principal (janela virtual 800×600),
## com clique e teclado de verdade. Uso como em `testes.md`, item 6b. Fotos `cil_*.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null
var _camera: CameraOrbital = null
var _peca: PecaCilindro = null
var _man: Manipulador = null
var _painel: PainelPropriedades = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	root.add_child(_principal)
	await _quadros(4)
	for f in _principal.get_children():
		if f is CameraOrbital:
			_camera = f
	_peca = _principal.pecas.todas()[0] as PecaCilindro
	_man = _principal.manipulador
	_painel = _principal.painel_propriedades
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	_camera.alvo = _peca.centro_no_mundo()
	_camera.distancia = 2.2
	_camera.zoom(0.0)
	_camera.alvo += _camera.global_transform.basis.x * 0.6
	_camera.zoom(0.0)
	_principal.selecao.selecionar(_peca)
	await _quadros(4)

	var c: CamposCilindro = _painel.campos_cilindro()
	var m: CamposMaterial = _painel.campos_material()
	var rol: ScrollContainer = _painel.rolagem()
	rol.ensure_control_visible(c.campo_comprimento())
	await _quadros(3)
	for campo: CampoUnidade in [c.campo_raio(), c.campo_comprimento()]:
		_conf(rol.get_global_rect().encloses(campo.get_global_rect()), "campo aparece inteiro depois de rolar")
	await _foto("cil_0_antes.png")
	var volume_antes: String = m.campo_volume().texto()
	var seta_antes: float = _man.scale.x

	await _clicar(c.campo_raio().caixa().get_global_rect().get_center())
	_conf(c.campo_raio().caixa().has_focus(), "clicar no campo dá o foco")
	await _escrever("25 cme")
	_conf(_man.modo == Manipulador.Modo.MOVER, "a letra E no campo não troca o modo")
	await _tecla(KEY_BACKSPACE)
	await _tecla(KEY_ENTER)
	_conf(is_equal_approx(_peca.raio, 0.25), "Enter aplica o raio (%s)" % _peca.raio)
	_conf(m.campo_volume().texto() != volume_antes, "o volume na tela acompanha (%s)" % m.campo_volume().texto())
	_conf(absf(m.campo_massa().valor_si() - _peca.massa()) < 1.0e-6 and _peca.massa() > 100.0, "a massa na tela acompanha")
	_conf(_man.scale.x > seta_antes, "as setas crescem (%s -> %s)" % [seta_antes, _man.scale.x])

	await _clicar(c.campo_comprimento().caixa().get_global_rect().get_center())
	await _escrever("60 cm")
	_conf(is_equal_approx(_peca.comprimento, 0.1), "antes de confirmar nada muda")
	await _clicar(_painel.get_global_rect().position + Vector2(20.0, 12.0))
	_conf(not c.campo_comprimento().caixa().has_focus() and is_equal_approx(_peca.comprimento, 0.6), "clicar fora confirma (%s)" % _peca.comprimento)
	_conf(_principal.selecao.peca() == _peca, "a peça continua selecionada")

	await _clicar(c.campo_raio().caixa().get_global_rect().get_center())
	await _escrever("0")
	await _tecla(KEY_ENTER)
	_conf(is_equal_approx(_peca.raio, 0.25) and c.campo_raio().texto() == "0,25 m", "raio 0: volta ao anterior")
	_conf(_painel.texto_aviso() == CamposCilindro.TEXTO_RAIO_FORA, "aviso na tela (\"%s\")" % _painel.texto_aviso())
	_conf(root.get_visible_rect().encloses(_painel.get_global_rect()), "painel com aviso continua na tela")

	await _tecla(KEY_E)
	_conf(_man.anel_visivel() and is_equal_approx(_man.scale.x, Manipulador.comprimento_para(_peca.raio_de_enquadre())), "o anel usa o tamanho novo")
	await _foto("cil_1_depois.png")

	# um ponto que só existe na peça grande: o clique nele seleciona
	await _tecla(KEY_W)
	_principal.selecao.selecionar(null)
	await _quadros(2)
	var alvo: Vector3 = _peca.centro_no_mundo() + Vector3(0.0, 0.0, 0.29) + Vector3(0.0, 0.22, 0.0)
	var tela: Vector2 = _camera.unproject_position(alvo)
	var origem: Vector3 = _camera.project_ray_origin(tela)
	var direcao: Vector3 = _camera.project_ray_normal(tela)
	var local: Vector3 = origem - _peca.centro_no_mundo()
	_conf(PecaCilindro.distancia_raio_cilindro(local, direcao, 0.15, 0.1) < 0.0, "(preparo) o ponto está fora da peça antiga")
	await _clicar(tela)
	_conf(_principal.selecao.peca() == _peca, "clicar na parte nova seleciona a peça")

	if _falhas.is_empty():
		print("ok    integracao_cilindro (", _conferidas, " conferencias)")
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


func _tecla(codigo: Key, unicode: int = 0) -> void:
	for apertado: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.unicode = unicode if apertado else 0
		e.pressed = apertado
		Input.parse_input_event(e)
	await _quadros(2)


func _escrever(texto: String) -> void:
	for i in texto.length():
		var letra: String = texto[i]
		await _tecla(letra.to_upper().unicode_at(0) as Key, letra.unicode_at(0))


func _foto(nome: String) -> void:
	await _quadros(3)
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + "/" + nome)
