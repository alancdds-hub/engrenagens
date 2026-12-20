extends SceneTree
## Teste de integração da parte 1.3a (2/3): seleção na cena principal, com janela virtual.
## Fora do `checar.sh` porque precisa de janela (o `--check-only` do `checar.sh` já confere a sintaxe).
## Uso: timeout 120 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 \
##   --resolution 800x600 --script res://teste/integracao_selecao.gd
## Tudo entra pelo caminho normal (`Input.parse_input_event`): clique esquerdo no cilindro seleciona, clique no
## piso ou no vazio desmarca, botões e textos da tela, F, Espaço, 1, 3 e 7, inclusive nas vistas ortográficas.
## Fotos em `teste/saida/` (ignorada pelo Git). Sai com 0 (tudo ok) ou 1 (alguma falha). Render por software.

const TOLERANCIA_PX: float = 1.5

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null
var _camera: CameraOrbital = null
var _cilindro: Peca = null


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

	await _estado_inicial()
	await _clique_no_cilindro()
	await _outros_botoes_do_mouse()
	await _clique_no_piso()
	await _textos_deixam_passar()
	await _botoes_do_painel()
	await _teclas()
	await _enquadrar()
	await _vistas_ortograficas()

	if _falhas.is_empty():
		print("ok    integracao_selecao (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		print("TOTAL ", _falhas.size(), " falha(s) em ", _conferidas, " conferencias")
		quit(1)


# ---------------------------------------------------------------- cenários

func _estado_inicial() -> void:
	_conf(root.size == Vector2i(800, 600), "janela virtual deveria ter 800x600, tem %s" % [root.size])
	_conf(not _principal.selecao.tem(), "abre sem peça selecionada")
	_conf(_camera.vista == CameraOrbital.Vista.LIVRE, "abre em perspectiva livre")
	_conf(_texto_da_tela().contains("Selecionada: nenhuma"), "texto inicial mostra 'Selecionada: nenhuma'")
	await _foto("sel_0_inicial.png")


## Clique esquerdo no centro do cilindro (perspectiva): seleciona e o texto mostra o nome e o id.
func _clique_no_cilindro() -> void:
	var p: Vector2 = _tela_do_cilindro()
	_conf(_dentro_da_tela(p), "cilindro aparece na tela (%s)" % [p])
	# Só soltar o botão (sem apertar) não seleciona.
	_mouse_botao(p, MOUSE_BUTTON_LEFT, false)
	await _quadros(2)
	_conf(not _principal.selecao.tem(), "soltar o botão sozinho não seleciona")
	await _clicar(p)
	_conf(_principal.selecao.id() == _cilindro.id, "clique esquerdo no cilindro seleciona (id %d)" % [_principal.selecao.id()])
	_conf(_texto_da_tela().contains("Selecionada: Cilindro 1 (id 1)"), "texto mostra 'Selecionada: Cilindro 1 (id 1)'")
	await _foto("sel_1_selecionado.png")
	# Clicar de novo no mesmo lugar mantém a seleção.
	await _clicar(p)
	_conf(_principal.selecao.id() == _cilindro.id, "segundo clique na mesma peça mantém a seleção")


## Botão direito e do meio em cima do cilindro (girar e deslocar) não selecionam.
func _outros_botoes_do_mouse() -> void:
	_principal.selecao.limpar()
	await _quadros(2)
	var p: Vector2 = _tela_do_cilindro()
	for b in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		_mouse_botao(p, b, true)
		await _quadros(2)
		_mouse_botao(p, b, false)
		await _quadros(2)
		_conf(not _principal.selecao.tem(), "botão %d do mouse não seleciona" % [b])


## Clique no piso (longe de tudo) desmarca; no piso com nada selecionado continua sem seleção.
func _clique_no_piso() -> void:
	await _clicar(_tela_do_cilindro())
	_conf(_principal.selecao.tem(), "(preparo) cilindro selecionado")
	var piso := Vector2(60.0, 300.0)
	await _clicar(piso)
	_conf(not _principal.selecao.tem(), "clique no piso desmarca")
	_conf(_texto_da_tela().contains("Selecionada: nenhuma"), "texto volta a 'Selecionada: nenhuma' depois do piso")
	await _clicar(piso)
	_conf(not _principal.selecao.tem(), "clique no piso sem seleção segue sem seleção")
	await _foto("sel_2_desmarcado.png")


## Os textos de informação (canto) e de ajuda (rodapé) deixam o clique passar para a cena.
func _textos_deixam_passar() -> void:
	var info: Control = _principal._info
	var ajuda: Control = _principal._info.get_parent().get_child(1)
	for par in [["texto de informações", info], ["texto de ajuda", ajuda]]:
		var c: Control = par[1]
		var alvo: Vector2 = c.get_global_rect().get_center()
		_principal.selecao.limpar()
		await _levar_cilindro_para(alvo)
		await _clicar(alvo)
		_conf(_principal.selecao.id() == _cilindro.id, "clique em cima do %s seleciona o cilindro que está atrás" % [par[0]])
		_conf(c.mouse_filter == Control.MOUSE_FILTER_IGNORE, "%s ignora o mouse" % [par[0]])


## Clique num botão do painel do relógio faz a ação do botão e NÃO seleciona nem desmarca.
func _botoes_do_painel() -> void:
	var relogio: RelogioSim = _principal.relogio
	var botoes: Array = [
		["Simular", _principal._botao_simular],
		["Passo", _principal._botao_passo],
		["velocidade 2×", _principal._botoes_velocidade[RelogioSim.VELOCIDADES.size() - 1]],
	]
	for item in botoes:
		var b: Button = item[1]
		var alvo: Vector2 = b.get_global_rect().get_center()
		for com_selecao in [false, true]:
			if relogio.rodando:
				relogio.pausar()
			_principal.selecao.limpar()
			await _levar_cilindro_para(alvo)
			if com_selecao:
				_principal.selecao.selecionar(_cilindro)
			var antes_tempo: float = relogio.tempo()
			var antes_rodando: bool = relogio.rodando
			var antes_vel: int = relogio.indice_velocidade
			await _clicar(alvo)
			var nome: String = "botão %s (%s)" % [item[0], "com peça selecionada" if com_selecao else "sem seleção"]
			_conf(_principal.selecao.tem() == com_selecao, "clique no %s não muda a seleção" % [nome])
			match item[0]:
				"Simular":
					_conf(relogio.rodando != antes_rodando, "clique no %s liga ou desliga a simulação" % [nome])
				"Passo":
					_conf(relogio.tempo() >= antes_tempo, "clique no %s não volta o tempo" % [nome])
				_:
					_conf(relogio.indice_velocidade == RelogioSim.VELOCIDADES.size() - 1 and (antes_vel != relogio.indice_velocidade or com_selecao), "clique no %s muda a velocidade" % [nome])
			if relogio.rodando:
				relogio.pausar()
	# Foto do cilindro atrás do botão Simular.
	_principal.selecao.selecionar(_cilindro)
	await _levar_cilindro_para(_principal._botao_simular.get_global_rect().get_center())
	await _foto("sel_3_atras_do_botao.png")
	relogio.definir_velocidade(RelogioSim.INDICE_PADRAO)
	await _quadros(2)


## Espaço e as teclas 1, 3, 7 continuam valendo com seleção.
func _teclas() -> void:
	var relogio: RelogioSim = _principal.relogio
	_principal.selecao.selecionar(_cilindro)
	var antes: bool = relogio.rodando
	await _tecla(KEY_SPACE)
	_conf(relogio.rodando != antes, "Espaço liga ou desliga a simulação com peça selecionada")
	await _tecla(KEY_SPACE)
	_conf(relogio.rodando == antes, "Espaço de novo volta ao estado anterior")
	var vistas: Array = [[KEY_1, CameraOrbital.Vista.FRENTE], [KEY_3, CameraOrbital.Vista.LADO], [KEY_7, CameraOrbital.Vista.TOPO]]
	for par in vistas:
		await _tecla(par[0])
		_conf(_camera.vista == par[1], "tecla muda para a vista %s" % [CameraOrbital.nome_da_vista(par[1])])
		_conf(_principal.selecao.id() == _cilindro.id, "mudar de vista não mexe na seleção")
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	await _quadros(2)


## F com peça selecionada enquadra a peça; sem seleção enquadra o cubo.
func _enquadrar() -> void:
	var aspecto: float = float(root.size.x) / float(root.size.y)
	_principal.selecao.selecionar(_cilindro)
	_camera.azimute = CameraOrbital.AZIMUTE_INICIAL
	_camera.elevacao = CameraOrbital.ELEVACAO_INICIAL
	_camera.alvo = Vector3(9.0, 9.0, 9.0)
	_camera.distancia = 30.0
	_camera.zoom(0.0)
	await _tecla(KEY_F)
	var centro: Vector3 = _cilindro.centro_no_mundo()
	_conf(_camera.alvo.distance_to(centro) < 0.001, "F com seleção: alvo no centro da peça (%s)" % [_camera.alvo])
	var esperada: float = CameraOrbital.distancia_para_enquadrar(_cilindro.raio_de_enquadre(), _camera.fov, aspecto)
	_conf(absf(_camera.distancia - esperada) < 0.001, "F com seleção: distância %.3f m (esperada %.3f m)" % [_camera.distancia, esperada])
	var p: Vector2 = _tela_do_cilindro()
	_conf(p.distance_to(Vector2(root.size) * 0.5) < TOLERANCIA_PX, "F com seleção: peça no centro da tela (%s)" % [p])
	await _foto("sel_4_enquadrada.png")
	# Clicar na peça enquadrada ainda seleciona.
	_principal.selecao.limpar()
	await _clicar(p)
	_conf(_principal.selecao.id() == _cilindro.id, "peça enquadrada se seleciona por clique no centro da tela")
	# Sem seleção: o cubo.
	await _clicar(Vector2(60.0, 300.0))
	_conf(not _principal.selecao.tem(), "(preparo) piso desmarca")
	await _tecla(KEY_F)
	_conf(_camera.alvo.distance_to(_principal.CENTRO_CUBO) < 0.001, "F sem seleção: alvo no centro do cubo (%s)" % [_camera.alvo])
	var esperada_cubo: float = CameraOrbital.distancia_para_enquadrar(_principal.RAIO_CUBO, _camera.fov, aspecto)
	_conf(absf(_camera.distancia - esperada_cubo) < 0.001, "F sem seleção: distância %.3f m (esperada %.3f m)" % [_camera.distancia, esperada_cubo])
	await _foto("sel_5_enquadra_cubo.png")


## Nas vistas ortográficas (1, 3, 7) o raio muda de origem por pixel: centro seleciona, vazio desmarca e a
## borda da silhueta separa dentro (4 px) de fora (4 px).
func _vistas_ortograficas() -> void:
	var casos: Array = [
		# [tecla, vista, ponto da borda no mundo (m)]
		[KEY_1, CameraOrbital.Vista.FRENTE, Vector3(1.95, 0.15, 0.5)],
		[KEY_3, CameraOrbital.Vista.LADO, Vector3(1.8, 0.3, 0.5)],
		[KEY_7, CameraOrbital.Vista.TOPO, Vector3(1.8, 0.15, 0.55)],
	]
	for caso in casos:
		var nome: String = CameraOrbital.nome_da_vista(caso[1])
		_principal.selecao.selecionar(_cilindro)
		await _tecla(caso[0])
		await _tecla(KEY_F) # enquadra o cilindro (peça selecionada), sem sair da vista
		_conf(_camera.vista == caso[1], "%s: F não sai da vista ortográfica" % [nome])
		_principal.selecao.limpar()
		await _quadros(2)
		var centro: Vector2 = _tela_do_cilindro()
		_conf(centro.distance_to(Vector2(root.size) * 0.5) < TOLERANCIA_PX, "%s: peça no centro da tela (%s)" % [nome, centro])
		await _clicar(centro)
		_conf(_principal.selecao.id() == _cilindro.id, "%s: clique no centro seleciona" % [nome])
		await _clicar(Vector2(40.0, 300.0))
		_conf(not _principal.selecao.tem(), "%s: clique no vazio desmarca" % [nome])
		var borda: Vector2 = _camera.unproject_position(caso[2])
		var fora_dir: Vector2 = (borda - centro).normalized()
		await _clicar(borda - fora_dir * 4.0)
		_conf(_principal.selecao.id() == _cilindro.id, "%s: clique 4 px dentro da borda seleciona" % [nome])
		_principal.selecao.limpar()
		await _clicar(borda + fora_dir * 4.0)
		_conf(not _principal.selecao.tem(), "%s: clique 4 px fora da borda não seleciona" % [nome])
		await _foto("sel_6_%s.png" % [str(caso[0])])
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)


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


## Todo o texto dos Labels da tela, junto.
func _texto_da_tela() -> String:
	var partes: PackedStringArray = []
	var fila: Array[Node] = [_principal]
	while not fila.is_empty():
		var no: Node = fila.pop_back()
		if no is Label:
			partes.append((no as Label).text)
		fila.append_array(no.get_children())
	return "\n".join(partes)


func _tela_do_cilindro() -> Vector2:
	return _camera.unproject_position(_cilindro.centro_no_mundo())


func _dentro_da_tela(p: Vector2) -> bool:
	return p.x >= 0.0 and p.y >= 0.0 and p.x < root.size.x and p.y < root.size.y


## Desloca a câmera (como o botão do meio) até o centro do cilindro cair no ponto `p` da tela.
func _levar_cilindro_para(p: Vector2) -> void:
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	_camera.alvo = _cilindro.centro_no_mundo()
	_camera.distancia = 1.0
	_camera.zoom(0.0)
	_camera.deslocar(p - Vector2(root.size) * 0.5, float(root.size.y))
	await _quadros(2)
	var onde: Vector2 = _tela_do_cilindro()
	_conf(onde.distance_to(p) < TOLERANCIA_PX, "(preparo) cilindro levado para %s ficou em %s" % [p, onde])


func _clicar(p: Vector2) -> void:
	_mouse_movimento(p)
	await _quadros(1)
	_mouse_botao(p, MOUSE_BUTTON_LEFT, true)
	await _quadros(2)
	_mouse_botao(p, MOUSE_BUTTON_LEFT, false)
	await _quadros(2)


func _mouse_movimento(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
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
