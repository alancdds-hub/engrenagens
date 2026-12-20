extends SceneTree
## Teste de integração da parte 1.4b-2: arrastar uma seta do `Manipulador` move a peça, na cena principal, com
## janela virtual. Fora do `checar.sh` (que só confere a sintaxe). Uso:
##   timeout 120 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 \
##     --resolution 800x600 --script res://teste/integracao_arrasto.gd
## Tudo entra por `Input.parse_input_event`: apertar o botão esquerdo numa seta, mexer o mouse com o botão
## apertado, soltar. Confere: o clique na seta não desmarca a peça; só o eixo da seta muda, em passos de 1 cm; a peça
## vai até onde o mouse aponta (conta de geometria); as setas e o contorno acompanham; soltar e mexer não move; E no
## meio do arrasto solta a peça; no modo girar o clique na seta volta a ser clique de seleção; vista ortográfica.
## Fotos `arr_*.png` em `teste/saida/`. Sai com 0 (tudo ok) ou 1 (alguma falha). Render por software.

const TOL_M: float = 0.0105 # meio passo de 1 cm mais a folga do pixel

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null
var _camera: CameraOrbital = null
var _cilindro: Peca = null
var _man: Manipulador = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	var pacote := load("res://cenas/principal.tscn") as PackedScene
	if pacote == null:
		print("FALHA a cena principal nao carregou")
		quit(1)
		return
	_principal = pacote.instantiate()
	root.add_child(_principal)
	await _quadros(4)
	_camera = _achar_camera(_principal)
	if _camera == null or _principal.pecas == null or _principal.pecas.quantidade() != 1:
		print("FALHA cena inesperada (camera ou lista de pecas)")
		quit(1)
		return
	_cilindro = _principal.pecas.todas()[0]
	_man = _principal.manipulador

	await _clique_sem_mover()
	await _arrastar_x_y()
	await _soltar_e_mexer()
	await _soltar_sobre_botao()
	await _e_no_meio_do_arrasto()
	await _modo_girar()
	await _vista_lado_z()
	await _outras_teclas_e_botoes()

	if _falhas.is_empty():
		print("ok    integracao_arrasto (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		print("TOTAL ", _falhas.size(), " falha(s) em ", _conferidas, " conferencias")
		quit(1)


# ---------------------------------------------------------------- cenários

## Clicar numa seta sem mexer o mouse: a peça continua selecionada e não sai do lugar.
func _clique_sem_mover() -> void:
	_preparar_perspectiva()
	await _clicar(_tela_do_cilindro())
	_conf(_principal.selecao.peca() == _cilindro and _man.visible, "(preparo) clique no cilindro seleciona e mostra as setas")
	var antes: Vector3 = _cilindro.position
	for eixo in [0, 1]:
		var p: Vector2 = _ponto_da_seta(eixo, 0.7)
		_conf(_dentro_da_tela(p), "(preparo) ponto da seta %d está na tela (%s)" % [eixo, p])
		await _clicar(p)
		_conf(_principal.selecao.peca() == _cilindro, "clicar na seta %d não desmarca a peça" % [eixo])
		_conf(_cilindro.position == antes, "clicar na seta %d sem mexer o mouse não move a peça" % [eixo])
		_conf(not _man.arrastando, "soltar o botão termina o arrasto (seta %d)" % [eixo])
		_conf(_cilindro.destacada and _contornos() == 1, "contorno continua depois de clicar na seta %d" % [eixo])
	await _foto("arr_0_setas.png")


## Arrastar a seta vermelha (X) e a verde (Y): a peça vai até onde o mouse aponta, só naquele eixo, em passos de 1 cm.
func _arrastar_x_y() -> void:
	_preparar_perspectiva()
	_cilindro.position = Vector3(1.8, 0.15, 0.5)
	await _quadros(2)
	var ini: Vector3 = _cilindro.position
	for caso in [[0, 0.5], [0, -0.3], [1, 0.4]]:
		var eixo: int = caso[0]
		var quanto: float = caso[1]
		var antes: Vector3 = _cilindro.position
		var de: Vector2 = _ponto_da_seta(eixo, 0.7)
		var para: Vector2 = _camera.unproject_position(_man.position + Manipulador.direcao_do_eixo(eixo) * (0.7 * _man.scale.x + quanto))
		await _apertar(de)
		_conf(_man.arrastando and _man.eixo_do_arrasto() == eixo, "apertar na seta %d começa o arrasto nesse eixo" % [eixo])
		await _mexer_apertado(de.lerp(para, 0.5))
		await _mexer_apertado(para)
		var depois: Vector3 = _cilindro.position
		var esperado: Vector3 = antes + Manipulador.direcao_do_eixo(eixo) * quanto
		_conf(depois.distance_to(esperado) < TOL_M, "arrastar a seta %d por %.2f m leva a peça a %s (foi para %s)" % [eixo, quanto, esperado, depois])
		for outro in 3:
			if outro != eixo:
				_conf(absf(depois[outro] - antes[outro]) < 1.0e-6, "arrastar a seta %d não muda o eixo %d" % [eixo, outro])
		_conf(_no_passo(depois[eixo]), "posição no eixo %d em múltiplo de 1 cm (%.9f)" % [eixo, depois[eixo]])
		_conf(_principal.selecao.peca() == _cilindro and _cilindro.destacada and _contornos() == 1, "peça continua selecionada, com contorno, durante o arrasto")
		await _quadros(2)
		_conf(_man.position.distance_to(_cilindro.centro_no_mundo()) < 1.0e-5, "as setas acompanham a peça durante o arrasto")
		if eixo == 0 and quanto > 0.0:
			await _foto("arr_1_durante.png")
		await _soltar(para)
		_conf(not _man.arrastando, "soltar o botão termina o arrasto")
	_conf(absf(_cilindro.position.x - (ini.x + 0.2)) < 2.0 * TOL_M, "X: +0,5 e depois -0,3 = +0,2 m")
	_conf(absf(_cilindro.position.y - (ini.y + 0.4)) < TOL_M and absf(_cilindro.position.z - ini.z) < 1.0e-6, "Y subiu 0,4 m e Z não mudou")
	await _foto("arr_2_depois.png")


## Depois de soltar, mexer o mouse (sem botão, ou com o botão de novo apertado em lugar vazio) não move a peça.
func _soltar_e_mexer() -> void:
	var antes: Vector3 = _cilindro.position
	await _mexer_livre(Vector2(300.0, 200.0))
	await _mexer_livre(Vector2(500.0, 380.0))
	_conf(_cilindro.position == antes, "mexer o mouse sem arrasto não move a peça")
	# Movimento com o botão esquerdo apertado sem ter pego uma seta não move nada.
	await _mexer_apertado(Vector2(520.0, 400.0))
	await _mexer_apertado(Vector2(560.0, 420.0))
	_conf(_cilindro.position == antes, "movimento com botão apertado fora de seta não move a peça")
	await _soltar(Vector2(560.0, 420.0))
	# Botão solto onde a cena não vê (fora da janela): chega só um movimento sem o botão. O arrasto termina e não move.
	_preparar_perspectiva()
	await _quadros(2)
	var de: Vector2 = _ponto_da_seta(0, 0.7)
	await _apertar(de)
	_conf(_man.arrastando, "(preparo) arrasto começou")
	var parada: Vector3 = _cilindro.position
	await _mexer_livre(de + Vector2(80.0, 0.0))
	_conf(not _man.arrastando and _cilindro.position == parada, "movimento sem o botão esquerdo termina o arrasto sem mover a peça")
	await _soltar(de)


## Soltar o botão sobre um botão da tela (que segura o clique) também termina o arrasto.
func _soltar_sobre_botao() -> void:
	_preparar_perspectiva()
	await _quadros(2)
	var de: Vector2 = _ponto_da_seta(0, 0.7)
	await _apertar(de)
	_conf(_man.arrastando, "(preparo) arrasto começou")
	var botao: Button = _achar_botao("Passo")
	_conf(botao != null, "(preparo) botão Passo existe")
	if botao != null:
		var c: Vector2 = botao.get_global_rect().get_center()
		await _mexer_apertado(c)
		await _soltar(c)
	await _quadros(3)
	_conf(not _man.arrastando, "soltar sobre um botão da tela termina o arrasto")
	var antes: Vector3 = _cilindro.position
	await _mexer_livre(de)
	_conf(_cilindro.position == antes, "depois de soltar sobre o botão, mexer o mouse não move a peça")
	_conf(_principal.selecao.peca() == _cilindro, "peça continua selecionada")


## E no meio do arrasto (vira modo girar): as setas somem, o arrasto termina e a peça fica onde está.
func _e_no_meio_do_arrasto() -> void:
	_preparar_perspectiva()
	await _quadros(2)
	var de: Vector2 = _ponto_da_seta(0, 0.7)
	await _apertar(de)
	_conf(_man.arrastando, "(preparo) arrasto começou")
	await _tecla(KEY_E)
	_conf(not _man.arrastando and not _man.setas_visiveis(), "E no meio do arrasto termina o arrasto e some com as setas")
	var parada: Vector3 = _cilindro.position
	await _mexer_apertado(de + Vector2(60.0, 0.0))
	_conf(_cilindro.position == parada, "depois do E, mexer o mouse apertado não move a peça")
	await _soltar(de + Vector2(60.0, 0.0))
	await _tecla(KEY_W)
	_conf(_man.visible and not _man.arrastando, "W traz as setas de volta, sem arrasto")


## No modo girar a seta não pega o clique: o clique é de seleção (peça no raio seleciona, vazio desmarca).
func _modo_girar() -> void:
	_preparar_perspectiva()
	await _tecla(KEY_E)
	_conf(_principal.manipulador.modo == Manipulador.Modo.GIRAR, "(preparo) modo girar")
	var p: Vector2 = _ponto_da_seta(0, 0.7)
	var antes: Vector3 = _cilindro.position
	await _apertar(p)
	_conf(not _man.arrastando, "no modo girar a seta não começa arrasto")
	await _mexer_apertado(p + Vector2(50.0, 0.0))
	await _soltar(p + Vector2(50.0, 0.0))
	_conf(_cilindro.position == antes, "no modo girar o mouse não move a peça")
	_principal.selecao.selecionar(_cilindro) # o clique no modo girar é de seleção e pode ter desmarcado a peça
	await _tecla(KEY_W)
	_conf(_man.visible, "(preparo) W volta ao modo mover")


## Vista ortográfica de lado (tecla 3): o eixo Z fica na horizontal e o arrasto também funciona (raio paralelo por pixel).
func _vista_lado_z() -> void:
	_principal.selecao.selecionar(_cilindro)
	_cilindro.position = Vector3(1.8, 0.15, 0.5)
	await _tecla(KEY_3)
	await _tecla(KEY_F)
	await _quadros(2)
	_conf(_camera.vista == CameraOrbital.Vista.LADO, "(preparo) vista de lado")
	var antes: Vector3 = _cilindro.position
	var de: Vector2 = _ponto_da_seta(2, 0.7)
	_conf(_dentro_da_tela(de), "(preparo) ponto da seta Z está na tela (%s)" % [de])
	var para: Vector2 = _camera.unproject_position(_man.position + Vector3.BACK * (0.7 * _man.scale.x + 0.2))
	await _apertar(de)
	_conf(_man.arrastando and _man.eixo_do_arrasto() == 2, "vista de lado: a seta Z pega o clique")
	await _mexer_apertado(de.lerp(para, 0.5))
	await _mexer_apertado(para)
	await _soltar(para)
	var esperado: Vector3 = antes + Vector3(0.0, 0.0, 0.2)
	_conf(_cilindro.position.distance_to(esperado) < TOL_M, "vista de lado: arrastar Z por 0,2 m leva a peça a %s (foi para %s)" % [esperado, _cilindro.position])
	_conf(absf(_cilindro.position.x - antes.x) < 1.0e-6 and absf(_cilindro.position.y - antes.y) < 1.0e-6, "vista de lado: só o Z mudou")
	# A seta X aponta para a câmera nessa vista: não pega o clique (o clique no centro continua sendo da seleção).
	_conf(_man.eixo_no_raio(_camera.project_ray_origin(_tela_do_cilindro()), _camera.project_ray_normal(_tela_do_cilindro())) == -1, "vista de lado: a seta X (para a câmera) não pega o clique")
	await _foto("arr_3_lado.png")
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)


## Outras teclas e botões durante o arrasto não quebram nada; clique no vazio depois desmarca e some com as setas.
func _outras_teclas_e_botoes() -> void:
	_preparar_perspectiva()
	await _quadros(2)
	var de: Vector2 = _ponto_da_seta(1, 0.7)
	await _apertar(de)
	_conf(_man.arrastando, "(preparo) arrasto começou")
	_mouse_botao(de, MOUSE_BUTTON_RIGHT, true)
	await _quadros(2)
	_mouse_botao(de, MOUSE_BUTTON_RIGHT, false)
	await _quadros(2)
	await _soltar(de)
	_conf(not _man.arrastando, "soltar termina o arrasto mesmo depois do botão direito no meio")
	await _clicar(Vector2(40.0, 100.0))
	_conf(not _principal.selecao.tem() and not _man.visible and _contornos() == 0, "clique no vazio depois do arrasto desmarca, some com as setas e o contorno")
	_conf(not _man.arrastando, "sem peça selecionada não há arrasto")
	# Sem seleção, apertar no lugar onde estava uma seta não faz nada de especial.
	await _clicar(de)
	_conf(not _man.arrastando, "sem peça selecionada a seta não pega o clique")


# ---------------------------------------------------------------- ajudantes

func _conf(condicao: bool, mensagem: String) -> void:
	_conferidas += 1
	if not condicao:
		_falhas.append(mensagem)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _achar_camera(no: Node) -> CameraOrbital:
	for f in no.get_children():
		if f is CameraOrbital:
			return f as CameraOrbital
	return null


func _achar_botao(texto: String) -> Button:
	var fila: Array[Node] = [_principal]
	while not fila.is_empty():
		var no: Node = fila.pop_back()
		if no is Button and (no as Button).text.contains(texto):
			return no as Button
		fila.append_array(no.get_children())
	return null


## Quantos contornos amarelos existem na cena inteira (malhas com a cor de destaque).
func _contornos() -> int:
	var n: int = 0
	var fila: Array[Node] = [_principal]
	while not fila.is_empty():
		var no: Node = fila.pop_back()
		if no is MeshInstance3D:
			var mat := (no as MeshInstance3D).material_override as StandardMaterial3D
			if mat != null and mat.albedo_color == PecaCilindro.COR_DESTAQUE:
				n += 1
		fila.append_array(no.get_children())
	return n


## Câmera de fora, em perspectiva livre, com o cilindro no centro e a peça selecionada.
func _preparar_perspectiva() -> void:
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	_camera.azimute = CameraOrbital.AZIMUTE_INICIAL
	_camera.elevacao = CameraOrbital.ELEVACAO_INICIAL
	_camera.alvo = _cilindro.centro_no_mundo()
	_camera.distancia = 1.5
	_camera.zoom(0.0)
	# Peça à esquerda do centro: o painel de propriedades (à direita, 280 px) não cobre as setas nem o anel.
	_camera.alvo += _camera.global_transform.basis.x * 0.45
	_camera.zoom(0.0)
	_principal.selecao.selecionar(_cilindro)
	_man.atualizar()


func _tela_do_cilindro() -> Vector2:
	return _camera.unproject_position(_cilindro.centro_no_mundo())


## Pixel de um ponto da seta do eixo, a `fracao` do comprimento a partir do centro.
func _ponto_da_seta(eixo: int, fracao: float) -> Vector2:
	return _camera.unproject_position(_man.position + Manipulador.direcao_do_eixo(eixo) * fracao * _man.scale.x)


func _dentro_da_tela(p: Vector2) -> bool:
	return p.x >= 0.0 and p.y >= 0.0 and p.x < root.size.x and p.y < root.size.y


func _no_passo(v: float) -> bool:
	var r: float = v / 0.01
	return absf(r - roundf(r)) < 1.0e-3


func _clicar(p: Vector2) -> void:
	await _apertar(p)
	await _soltar(p)


func _apertar(p: Vector2) -> void:
	_mouse_movimento(p, 0)
	await _quadros(1)
	_mouse_botao(p, MOUSE_BUTTON_LEFT, true)
	await _quadros(2)


func _soltar(p: Vector2) -> void:
	_mouse_botao(p, MOUSE_BUTTON_LEFT, false)
	await _quadros(2)


func _mexer_apertado(p: Vector2) -> void:
	_mouse_movimento(p, MOUSE_BUTTON_MASK_LEFT)
	await _quadros(2)


func _mexer_livre(p: Vector2) -> void:
	_mouse_movimento(p, 0)
	await _quadros(2)


func _mouse_movimento(p: Vector2, mascara: int) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	e.button_mask = mascara
	Input.parse_input_event(e)


func _mouse_botao(p: Vector2, indice: MouseButton, apertado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.global_position = p
	e.button_index = indice
	e.pressed = apertado
	e.button_mask = (1 << (indice - 1)) if apertado else 0
	Input.parse_input_event(e)


func _tecla(codigo: Key) -> void:
	for apertado in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertado
		Input.parse_input_event(e)
		await _quadros(2)


func _foto(nome: String) -> void:
	await _quadros(2)
	var img: Image = root.get_texture().get_image()
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	img.save_png(pasta + "/" + nome)
