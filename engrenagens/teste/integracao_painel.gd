extends SceneTree
## Teste de integração da parte 1.5-1: painel de propriedades na cena principal, com janela virtual. Fora do
## `checar.sh` (que só confere a sintaxe). Uso:
##   timeout 120 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 \
##     --resolution 800x600 --script res://teste/integracao_painel.gd
## Tudo entra por `Input.parse_input_event`. Confere: o painel está na cena, escondido sem seleção; clicar na peça
## mostra o painel com o nome, do lado direito, dentro da tela e sem cobrir os botões do relógio; clicar no painel (em
## vários pontos, nos modos mover e girar, com o botão segurado e arrastando) NÃO desmarca a peça, não mexe nela e não
## começa gesto; soltar um giro sobre o painel termina o giro; escondido, o painel não pega clique; clique no vazio, ou
## seleção por código, esconde e mostra o painel; peça liberada esconde o painel sem quebrar. Foto `pai_0_painel.png`
## em `teste/saida/`. Sai com 0 (tudo ok) ou 1.

const GRAU: float = PI / 180.0

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null
var _camera: CameraOrbital = null
var _cilindro: Peca = null
var _man: Manipulador = null
var _painel: PainelPropriedades = null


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
	_painel = _principal.painel_propriedades

	if _painel == null:
		print("FALHA a cena principal nao tem painel_propriedades")
		quit(1)
		return

	await _na_cena_e_escondido()
	await _aparece_com_a_selecao()
	await _clicar_no_painel()
	await _arrastar_no_painel()
	await _soltar_giro_sobre_o_painel()
	await _escondido_nao_pega()
	await _por_codigo()
	await _peca_liberada()

	if _falhas.is_empty():
		print("ok    integracao_painel (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		print("TOTAL ", _falhas.size(), " falha(s) em ", _conferidas, " conferencias")
		quit(1)


# ---------------------------------------------------------------- cenários

func _na_cena_e_escondido() -> void:
	_conf(_painel.is_inside_tree(), "o painel está na árvore da cena principal")
	_conf(_painel.get_parent() is VBoxContainer, "o painel fica na coluna da direita (abaixo do relógio)")
	_conf(not _principal.selecao.tem(), "(preparo) a cena começa sem peça selecionada")
	_conf(not _painel.visible, "sem peça selecionada o painel está escondido")
	_conf(_painel.mouse_filter == Control.MOUSE_FILTER_STOP, "o painel segura o clique do mouse")


## Clicar na peça mostra o painel com o nome, à direita, dentro da tela e sem cobrir os botões do relógio.
func _aparece_com_a_selecao() -> void:
	_preparar_camera()
	await _clicar(_tela_do_cilindro())
	_conf(_principal.selecao.peca() == _cilindro, "(preparo) clicar na peça a seleciona")
	await _quadros(2)
	_conf(_painel.visible, "peça selecionada: o painel aparece")
	_conf(_painel.texto_nome() == _cilindro.nome, "o painel mostra o nome da peça (\"%s\", mostrou \"%s\")" % [_cilindro.nome, _painel.texto_nome()])
	var r: Rect2 = _painel.get_global_rect()
	var tela := Rect2(Vector2.ZERO, Vector2(root.size))
	_conf(tela.encloses(r), "o painel está inteiro dentro da tela (%s em %s)" % [r, tela])
	_conf(r.position.x > tela.size.x * 0.5, "o painel fica na metade direita da tela (x = %.0f)" % r.position.x)
	_conf(r.size.x >= PainelPropriedades.LARGURA - 1.0, "o painel tem a largura de %s px (tem %.0f)" % [PainelPropriedades.LARGURA, r.size.x])
	var cobre: int = 0
	for b in _botoes():
		if not _painel.is_ancestor_of(b) and b.is_visible_in_tree() and r.intersects(b.get_global_rect()):
			cobre += 1
	_conf(cobre == 0, "o painel não cobre nenhum botão do relógio (%d cobertos)" % cobre)
	_conf(not r.intersects(Rect2(_tela_do_cilindro() - Vector2(40.0, 40.0), Vector2(80.0, 80.0))), "o painel não cobre a peça no centro da tela")
	await _foto("pai_0_painel.png")


## Clicar no painel não desmarca a peça (o clique morre no painel), em vários pontos e nos dois modos.
func _clicar_no_painel() -> void:
	for tecla in [KEY_W, KEY_E]:
		await _tecla(tecla)
		_preparar_camera()
		_principal.selecao.selecionar(_cilindro)
		await _quadros(2)
		var rotulo: String = "modo mover" if tecla == KEY_W else "modo girar"
		var r: Rect2 = _painel.get_global_rect()
		var pontos: Array = [r.get_center(), r.position + Vector2(6.0, 6.0), r.end - Vector2(6.0, 6.0), Vector2(r.end.x - 6.0, r.position.y + 6.0)]
		for p in pontos:
			var pos: Vector3 = _cilindro.position
			var rot: Vector3 = _cilindro.rotation
			await _clicar(p)
			_conf(_principal.selecao.peca() == _cilindro, "%s: clicar no painel em %s não desmarca a peça" % [rotulo, p])
			_conf(_painel.visible, "%s: o painel continua aparecendo depois do clique em %s" % [rotulo, p])
			_conf(_cilindro.position == pos and _cilindro.rotation == rot, "%s: clicar no painel não mexe na peça" % rotulo)
			_conf(not _man.em_gesto(), "%s: clicar no painel não começa gesto" % rotulo)
			_conf(_cilindro.destacada and _contornos() == 1, "%s: o contorno continua depois do clique no painel" % rotulo)


## Apertar no painel e arrastar o mouse com o botão segurado também não muda nada.
func _arrastar_no_painel() -> void:
	await _tecla(KEY_E)
	_preparar_camera()
	_principal.selecao.selecionar(_cilindro)
	await _quadros(2)
	var c: Vector2 = _painel.get_global_rect().get_center()
	var pos: Vector3 = _cilindro.position
	var rot: Vector3 = _cilindro.rotation
	await _apertar(c)
	await _mexer_apertado(c + Vector2(-40.0, 10.0))
	await _mexer_apertado(c + Vector2(-120.0, 80.0))
	await _soltar(c + Vector2(-120.0, 80.0))
	_conf(_principal.selecao.peca() == _cilindro or not _principal.selecao.tem(), "(informativo) seleção coerente depois de arrastar do painel para a cena")
	_principal.selecao.selecionar(_cilindro)
	_conf(_cilindro.position == pos and _cilindro.rotation == rot, "apertar no painel e arrastar não move nem gira a peça")
	_conf(not _man.em_gesto(), "apertar no painel e arrastar não começa gesto")


## Giro começado no anel e solto sobre o painel (que segura o clique) termina o giro, sem girar mais.
func _soltar_giro_sobre_o_painel() -> void:
	await _tecla(KEY_E)
	_preparar_camera()
	_principal.selecao.selecionar(_cilindro)
	_man.atualizar()
	await _quadros(2)
	var de: Vector2 = _ponto_do_anel(0.0)
	await _apertar(de)
	_conf(_man.girando, "(preparo) o giro começou no anel")
	var c: Vector2 = _painel.get_global_rect().get_center()
	await _mexer_apertado(c)
	await _soltar(c)
	await _quadros(3)
	_conf(not _man.girando, "soltar o giro sobre o painel termina o giro")
	var antes: Vector3 = _cilindro.rotation
	await _mexer_livre(de)
	await _mexer_livre(_ponto_do_anel(120.0))
	_conf(_cilindro.rotation == antes, "depois de soltar sobre o painel, mexer o mouse não gira a peça")
	_conf(_principal.selecao.peca() == _cilindro, "a peça continua selecionada depois do giro solto sobre o painel")


## Escondido, o painel não pega clique: clicar onde ele estaria é clique na cena (no vazio, nada selecionado).
func _escondido_nao_pega() -> void:
	_preparar_camera()
	_principal.selecao.selecionar(_cilindro)
	await _quadros(2)
	var c: Vector2 = _painel.get_global_rect().get_center()
	await _clicar(Vector2(40.0, 100.0)) # clique no vazio: desmarca
	await _quadros(2)
	_conf(not _principal.selecao.tem(), "clique no vazio desmarca a peça")
	_conf(not _painel.visible and _painel.texto_nome() == "", "clique no vazio esconde o painel")
	_conf(_contornos() == 0, "clique no vazio tira o contorno")
	await _clicar(c)
	_conf(not _principal.selecao.tem() and not _painel.visible, "painel escondido: clicar onde ele estaria não seleciona nada nem o traz de volta")
	await _clicar(_tela_do_cilindro())
	_conf(_principal.selecao.peca() == _cilindro and _painel.visible, "clicar na peça outra vez traz o painel de volta")


## Seleção por código (sem mouse) também mostra e esconde o painel.
func _por_codigo() -> void:
	_principal.selecao.selecionar(null)
	await _quadros(2)
	_conf(not _painel.visible, "selecionar(null) por código esconde o painel")
	_principal.selecao.selecionar(_cilindro)
	await _quadros(2)
	_conf(_painel.visible and _painel.texto_nome() == _cilindro.nome, "selecionar a peça por código mostra o painel com o nome")
	_cilindro.nome = "Roda de teste"
	await _quadros(2)
	_conf(_painel.texto_nome() == "Roda de teste", "renomear a peça selecionada atualiza o painel (mostrou \"%s\")" % _painel.texto_nome())
	_cilindro.nome = "Cilindro 1"
	await _quadros(2)


## Peça liberada com `free` (sem sinal): o painel esconde sozinho no quadro seguinte, sem quebrar nada.
func _peca_liberada() -> void:
	_conf(_painel.visible, "(preparo) painel visível antes de liberar a peça")
	_cilindro.free()
	await _quadros(3)
	_conf(not _painel.visible, "peça liberada: o painel esconde sozinho")
	_conf(_painel.texto_nome() == "", "peça liberada: o texto do nome esvazia")
	_conf(not _principal.selecao.tem(), "peça liberada: a seleção está vazia")
	_cilindro = null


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


## Todos os botões da cena (relógio, velocidades).
func _botoes() -> Array[Button]:
	var achados: Array[Button] = []
	var fila: Array[Node] = [_principal]
	while not fila.is_empty():
		var no: Node = fila.pop_back()
		if no is Button:
			achados.append(no as Button)
		fila.append_array(no.get_children())
	return achados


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


## Câmera de fora, em perspectiva livre, com o cilindro à esquerda do centro da tela (não seleciona nada).
func _preparar_camera() -> void:
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	_camera.azimute = CameraOrbital.AZIMUTE_INICIAL
	_camera.elevacao = CameraOrbital.ELEVACAO_INICIAL
	_camera.alvo = _cilindro.centro_no_mundo()
	_camera.distancia = 1.5
	_camera.zoom(0.0)
	# Peça à esquerda do centro: o painel de propriedades (à direita, 280 px) não cobre as setas nem o anel.
	_camera.alvo += _camera.global_transform.basis.x * 0.45
	_camera.zoom(0.0)
	_man.atualizar()


func _tela_do_cilindro() -> Vector2:
	return _camera.unproject_position(_cilindro.centro_no_mundo())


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


## Pixel de um ponto no plano do anel (giro em Z), em torno do centro da peça: ângulo em graus.
func _ponto_do_anel(graus: float) -> Vector2:
	var r: float = _man.scale.x
	return _camera.unproject_position(_man.position + Vector3(cos(graus * GRAU), sin(graus * GRAU), 0.0) * r)
