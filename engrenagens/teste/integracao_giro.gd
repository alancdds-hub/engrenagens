extends SceneTree
## Teste de integração da parte 1.4b-4: arrastar o anel do `Manipulador` gira a peça em Z, na cena principal, com
## janela virtual. Fora do `checar.sh` (que só confere a sintaxe). Uso:
##   timeout 120 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 \
##     --resolution 800x600 --script res://teste/integracao_giro.gd
## Tudo entra por `Input.parse_input_event`: E (modo girar), apertar o botão esquerdo no anel, mexer o mouse com o
## botão apertado, soltar. Confere: o clique no anel não desmarca a peça nem gira; arrastar leva a peça ao ângulo do
## mouse em passos de 5° (conta de geometria), só o giro em Z muda; soltar, W, botão solto fora da janela ou sobre um
## botão da tela terminam o giro; no modo mover o anel não existe; vista de frente (anel de frente, volta pelo ±180°)
## e vista de lado (anel de perfil: não pega). Fotos `gir_*.png` em `teste/saida/`. Sai com 0 (tudo ok) ou 1.

const TOL_RAD: float = 0.01 # 0,6°: bem menos que meio passo de 5° (a conta é exata, sobra só o arredondamento do mouse)
const GRAU: float = PI / 180.0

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
	await _girar_em_perspectiva()
	await _soltar_e_mexer()
	await _soltar_sobre_botao()
	await _w_no_meio_do_giro()
	await _modo_mover()
	await _vista_de_frente()
	await _vista_de_lado()
	await _outras_teclas_e_botoes()

	if _falhas.is_empty():
		print("ok    integracao_giro (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		print("TOTAL ", _falhas.size(), " falha(s) em ", _conferidas, " conferencias")
		quit(1)


# ---------------------------------------------------------------- cenários

## Clicar no anel sem mexer o mouse: a peça continua selecionada e não gira.
func _clique_sem_mover() -> void:
	_preparar_perspectiva()
	await _tecla(KEY_E)
	_conf(_man.modo == Manipulador.Modo.GIRAR and _man.anel_visivel(), "(preparo) E liga o modo girar e mostra o anel")
	for g in [20.0, 140.0, -100.0]:
		var p: Vector2 = _ponto_do_anel(g)
		_conf(_dentro_da_tela(p), "(preparo) ponto do anel a %s° está na tela (%s)" % [g, p])
		await _apertar(p)
		_conf(_man.girando, "apertar no anel a %s° começa o giro" % [g])
		await _soltar(p)
		_conf(_principal.selecao.peca() == _cilindro, "clicar no anel a %s° não desmarca a peça" % [g])
		_conf(_cilindro.rotation == Vector3.ZERO, "clicar no anel a %s° sem mexer o mouse não gira a peça" % [g])
		_conf(not _man.girando, "soltar o botão termina o giro")
		_conf(_cilindro.destacada and _contornos() == 1, "contorno continua depois de clicar no anel")


## Arrastar o anel pela tela: a peça acompanha o ângulo do mouse, em passos de 5°; só o Z muda.
func _girar_em_perspectiva() -> void:
	_preparar_perspectiva()
	var pos: Vector3 = _cilindro.position
	await _apertar(_ponto_do_anel(0.0))
	_conf(_man.girando, "(preparo) giro começou em 0°")
	var caminho: Array = [20.0, 45.0, 70.0, 90.0]
	for g in caminho:
		await _mexer_apertado(_ponto_do_anel(g))
		_conf(absf(_cilindro.rotation.z - g * GRAU) < TOL_RAD, "mouse a %s° leva a peça a %s° (foi para %.3f°)" % [g, g, _cilindro.rotation.z / GRAU])
		_conf(_no_passo(_cilindro.rotation.z), "rotação em múltiplo de 5° (%.4f°)" % [_cilindro.rotation.z / GRAU])
	_conf(_cilindro.rotation.x == 0.0 and _cilindro.rotation.y == 0.0, "só o giro em Z muda (X e Y ficam em zero)")
	_conf(_cilindro.position == pos, "girar não move a peça")
	_conf(_principal.selecao.peca() == _cilindro and _cilindro.destacada and _contornos() == 1, "peça continua selecionada, com contorno, durante o giro")
	await _quadros(2)
	_conf(_man.position.distance_to(_cilindro.centro_no_mundo()) < 1.0e-5 and _man.anel_visivel(), "o anel acompanha a peça durante o giro")
	await _foto("gir_0_durante.png")
	# Mouse mais longe do centro (fora do anel) vale o mesmo ângulo.
	await _mexer_apertado(_ponto_do_anel(120.0, 1.7))
	_conf(absf(_cilindro.rotation.z - 120.0 * GRAU) < TOL_RAD, "mouse fora do anel, a 120°, leva a peça a 120° (foi para %.3f°)" % [_cilindro.rotation.z / GRAU])
	# Volta ao ponto de partida do mouse: a peça volta a 0°, sem erro acumulado.
	await _mexer_apertado(_ponto_do_anel(0.0))
	_conf(absf(_cilindro.rotation.z) < TOL_RAD, "voltar o mouse ao ponto de partida volta a peça a 0° (foi para %.3f°)" % [_cilindro.rotation.z / GRAU])
	await _mexer_apertado(_ponto_do_anel(-60.0))
	_conf(absf(_cilindro.rotation.z + 60.0 * GRAU) < TOL_RAD, "mouse a −60° leva a peça a −60°")
	await _soltar(_ponto_do_anel(-60.0))
	_conf(not _man.girando, "soltar o botão termina o giro")
	_conf(absf(_cilindro.rotation.z + 60.0 * GRAU) < TOL_RAD, "soltar deixa a peça onde está")


## Depois de soltar, mexer o mouse (sem botão) não gira; botão solto fora da janela termina o giro sem girar.
func _soltar_e_mexer() -> void:
	var antes: Vector3 = _cilindro.rotation
	await _mexer_livre(_ponto_do_anel(10.0))
	await _mexer_livre(_ponto_do_anel(100.0))
	_conf(_cilindro.rotation == antes, "mexer o mouse sem giro não gira a peça")
	_preparar_perspectiva()
	await _quadros(2)
	var de: Vector2 = _ponto_do_anel(0.0)
	await _apertar(de)
	_conf(_man.girando, "(preparo) giro começou")
	var parada: Vector3 = _cilindro.rotation
	await _mexer_livre(_ponto_do_anel(50.0))
	_conf(not _man.girando and _cilindro.rotation == parada, "movimento sem o botão esquerdo termina o giro sem girar a peça")
	await _soltar(de)


## Soltar o botão sobre um botão da tela (que segura o clique) também termina o giro.
func _soltar_sobre_botao() -> void:
	_preparar_perspectiva()
	await _quadros(2)
	var de: Vector2 = _ponto_do_anel(0.0)
	await _apertar(de)
	_conf(_man.girando, "(preparo) giro começou")
	var botao: Button = _achar_botao("Passo")
	_conf(botao != null, "(preparo) botão Passo existe")
	if botao != null:
		var c: Vector2 = botao.get_global_rect().get_center()
		await _mexer_apertado(c)
		await _soltar(c)
	await _quadros(3)
	_conf(not _man.girando, "soltar sobre um botão da tela termina o giro")
	var antes: Vector3 = _cilindro.rotation
	await _mexer_livre(de)
	_conf(_cilindro.rotation == antes, "depois de soltar sobre o botão, mexer o mouse não gira a peça")
	_conf(_principal.selecao.peca() == _cilindro, "peça continua selecionada")


## W no meio do giro (vira modo mover): o anel some, o giro termina e a peça fica onde está.
func _w_no_meio_do_giro() -> void:
	_preparar_perspectiva()
	await _quadros(2)
	var de: Vector2 = _ponto_do_anel(0.0)
	await _apertar(de)
	_conf(_man.girando, "(preparo) giro começou")
	await _mexer_apertado(_ponto_do_anel(30.0))
	var parada: Vector3 = _cilindro.rotation
	await _tecla(KEY_W)
	_conf(not _man.girando and not _man.anel_visivel() and _man.setas_visiveis(), "W no meio do giro termina o giro, some com o anel e traz as setas")
	await _mexer_apertado(_ponto_do_anel(80.0))
	_conf(_cilindro.rotation == parada, "depois do W, mexer o mouse apertado não gira a peça")
	await _soltar(_ponto_do_anel(80.0))


## No modo mover o anel não existe: o clique no lugar dele é de seleção (vazio desmarca).
func _modo_mover() -> void:
	_preparar_perspectiva()
	await _tecla(KEY_W)
	_conf(_man.modo == Manipulador.Modo.MOVER and not _man.anel_visivel(), "(preparo) modo mover, sem anel")
	var antes: Vector3 = _cilindro.rotation
	var p: Vector2 = _ponto_do_anel(200.0)
	await _apertar(p)
	_conf(not _man.girando, "no modo mover o anel não começa giro")
	await _mexer_apertado(_ponto_do_anel(250.0))
	await _soltar(_ponto_do_anel(250.0))
	_conf(_cilindro.rotation == antes, "no modo mover o mouse não gira a peça")
	_principal.selecao.selecionar(_cilindro) # o clique no vazio pode ter desmarcado a peça


## Vista de frente (tecla 1): o anel aparece de frente. Arrastar vale também pelo ±180° (ângulo que volta).
func _vista_de_frente() -> void:
	_principal.selecao.selecionar(_cilindro)
	_cilindro.rotation = Vector3.ZERO
	await _tecla(KEY_1)
	await _tecla(KEY_F)
	await _tecla(KEY_E)
	await _quadros(2)
	_conf(_camera.vista == CameraOrbital.Vista.FRENTE and _man.anel_visivel(), "(preparo) vista de frente com o anel")
	var de: Vector2 = _ponto_do_anel(170.0)
	_conf(_dentro_da_tela(de), "(preparo) ponto do anel a 170° está na tela (%s)" % [de])
	await _apertar(de)
	_conf(_man.girando, "vista de frente: o anel pega o clique")
	await _mexer_apertado(_ponto_do_anel(-170.0))
	# O mouse girou 20° para o mesmo lado (de 170° a 190°); a peça vai de 0° a +20°.
	_conf(absf(_cilindro.rotation.z - 20.0 * GRAU) < TOL_RAD, "vista de frente: passar do ±180° gira +20° (foi para %.3f°)" % [_cilindro.rotation.z / GRAU])
	await _mexer_apertado(_ponto_do_anel(100.0))
	_conf(absf(_cilindro.rotation.z + 70.0 * GRAU) < TOL_RAD, "vista de frente: mouse de 170° a 100° gira −70° (foi para %.3f°)" % [_cilindro.rotation.z / GRAU])
	await _foto("gir_1_frente.png")
	await _soltar(_ponto_do_anel(100.0))
	_conf(not _man.girando, "vista de frente: soltar termina o giro")


## Vista de lado (tecla 3): o anel está de perfil (um traço). O raio é paralelo ao plano dele: não pega.
func _vista_de_lado() -> void:
	_principal.selecao.selecionar(_cilindro)
	await _tecla(KEY_3)
	await _tecla(KEY_F)
	await _quadros(2)
	_conf(_camera.vista == CameraOrbital.Vista.LADO and _man.anel_visivel(), "(preparo) vista de lado com o anel")
	var antes: Vector3 = _cilindro.rotation
	var p: Vector2 = _ponto_do_anel(90.0)
	await _apertar(p)
	_conf(not _man.girando, "vista de lado: o anel de perfil não pega o clique")
	await _mexer_apertado(p + Vector2(30.0, 0.0))
	await _soltar(p + Vector2(30.0, 0.0))
	_conf(_cilindro.rotation == antes, "vista de lado: nada gira")
	_principal.selecao.selecionar(_cilindro)
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)


## Outros botões durante o giro não quebram nada; clique no vazio depois desmarca e some com o anel.
func _outras_teclas_e_botoes() -> void:
	_preparar_perspectiva()
	await _tecla(KEY_E)
	await _quadros(2)
	var de: Vector2 = _ponto_do_anel(0.0)
	await _apertar(de)
	_conf(_man.girando, "(preparo) giro começou")
	_mouse_botao(de, MOUSE_BUTTON_RIGHT, true)
	await _quadros(2)
	_mouse_botao(de, MOUSE_BUTTON_RIGHT, false)
	await _quadros(2)
	await _soltar(de)
	_conf(not _man.girando, "soltar termina o giro mesmo depois do botão direito no meio")
	await _clicar(Vector2(40.0, 100.0))
	_conf(not _principal.selecao.tem() and not _man.visible and _contornos() == 0, "clique no vazio depois do giro desmarca, some com o anel e o contorno")
	_conf(not _man.girando, "sem peça selecionada não há giro")
	await _clicar(de)
	_conf(not _man.girando, "sem peça selecionada o anel não pega o clique")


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


func _dentro_da_tela(p: Vector2) -> bool:
	return p.x >= 0.0 and p.y >= 0.0 and p.x < root.size.x and p.y < root.size.y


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


## Pixel de um ponto no plano do anel, em torno do centro da peça: ângulo em graus (em torno de Z) e distância em
## comprimentos de seta (1 = em cima do anel).
func _ponto_do_anel(graus: float, dist: float = 1.0) -> Vector2:
	var r: float = dist * _man.scale.x
	return _camera.unproject_position(_man.position + Vector3(cos(graus * GRAU), sin(graus * GRAU), 0.0) * r)


## A rotação é múltiplo de 5° (com folga de arredondamento de 32 bits)?
func _no_passo(rad: float) -> bool:
	var r: float = rad / (5.0 * GRAU)
	return absf(r - roundf(r)) < 1.0e-3
