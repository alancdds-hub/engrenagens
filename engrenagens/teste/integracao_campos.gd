extends SceneTree
## Teste de integração das partes 1.5-3 e 1.5-4 (correção): os campos do painel de propriedades na cena principal,
## com janela virtual de 800×600. Fora do `checar.sh`. Uso:
##   timeout 120 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 \
##     --resolution 800x600 --script res://teste/integracao_campos.gd
## Confere: o painel alto não passa da borda de baixo e rola (título, nome e aviso ficam fixos; a roda não dá zoom);
## cores dos campos derivados e da caixa "Massa automática"; os passos digitados no painel chegam ao arrasto das
## setas; o arrasto continua seguindo o mouse sobre o painel e soltar sobre ele termina o gesto; digitar posição,
## nome e massa muda a peça. Fotos `cam_*.png` em `teste/saida/`. Sai com 0 (tudo ok) ou 1.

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
	_principal = pacote.instantiate()
	root.add_child(_principal)
	await _quadros(4)
	_camera = _achar_camera(_principal)
	_cilindro = _principal.pecas.todas()[0]
	_man = _principal.manipulador
	_painel = _principal.painel_propriedades
	_conf(_camera != null and _painel != null and _man != null, "(preparo) cena com câmera, manipulador e painel")
	_preparar_camera()
	_principal.selecao.selecionar(_cilindro)
	await _quadros(4)

	await _rolagem()
	await _cores()
	await _passos_no_arrasto()
	await _arrasto_sobre_o_painel()
	await _campos_mudam_a_peca()

	if _falhas.is_empty():
		print("ok    integracao_campos (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		print("TOTAL ", _falhas.size(), " falha(s) em ", _conferidas, " conferencias")
		quit(1)


# ---------------------------------------------------------------- cenários

## Janela baixa: painel dentro da tela, corpo rola, o que é fixo não anda, a roda não dá zoom.
func _rolagem() -> void:
	var tela := Rect2(Vector2.ZERO, Vector2(root.size))
	var r: Rect2 = _painel.get_global_rect()
	_conf(tela.encloses(r), "o painel inteiro cabe em %s (está em %s)" % [tela, r])
	var rol: ScrollContainer = _painel.rolagem()
	var barra: ScrollBar = rol.get_v_scroll_bar()
	_conf(barra.max_value > barra.page + 1.0, "o corpo é mais alto que a rolagem: dá para rolar (%.0f > %.0f)" % [barra.max_value, barra.page])
	var nome_antes: Vector2 = _painel._nome.global_position
	var distancia: float = _camera.distancia
	await _foto("cam_0_topo.png")
	await _roda(rol.get_global_rect().get_center(), MOUSE_BUTTON_WHEEL_DOWN, 8)
	_conf(rol.scroll_vertical > 0, "a roda sobre o painel rola o corpo (rolou %d)" % rol.scroll_vertical)
	_conf(is_equal_approx(_camera.distancia, distancia), "a roda sobre o painel não dá zoom na câmera (%s -> %s)" % [distancia, _camera.distancia])
	rol.scroll_vertical = int(barra.max_value)
	await _quadros(3)
	_conf(_painel._nome.global_position == nome_antes, "o nome fica parado enquanto o corpo rola")
	_conf(tela.encloses(_painel.get_global_rect()), "o painel continua dentro da tela depois de rolar")
	var massa: Rect2 = _painel.campos_material().campo_massa().get_global_rect()
	_conf(rol.get_global_rect().encloses(massa), "no fim da rolagem o campo de massa aparece inteiro")
	await _foto("cam_1_fim.png")
	rol.scroll_vertical = 0
	await _quadros(2)


## Cores: derivado editável claro, derivado fixo escuro, manual sem cor própria; caixa da massa com texto escuro.
func _cores() -> void:
	var m: CamposMaterial = _painel.campos_material()
	var caixa_massa: LineEdit = m.campo_massa().caixa()
	var caixa_vol: LineEdit = m.campo_volume().caixa()
	_conf(_cilindro.massa_automatica, "(preparo) a massa começa automática")
	_conf(caixa_massa.get_theme_color("font_color") == CampoUnidade.COR_DERIVADO, "massa automática: texto cinza claro")
	_conf(caixa_vol.get_theme_color("font_uneditable_color") == CampoUnidade.COR_DERIVADO_FIXO, "volume (só leitura): texto cinza escuro")
	for nome_cor in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
		_conf(m.caixa_automatica().get_theme_color(nome_cor) == CamposMaterial.COR_ROTULO, "caixa \"Massa automática\": %s escura" % nome_cor)
	m.campo_massa().digitar("2,5 kg")
	await _quadros(2)
	_conf(not _cilindro.massa_automatica and not m.caixa_automatica().button_pressed, "digitar a massa passa para a manual e desmarca a caixa")
	_conf(not caixa_massa.has_theme_color_override("font_color"), "massa manual: texto na cor normal do tema (sem cor própria)")
	m.caixa_automatica().button_pressed = true
	await _quadros(2)
	_conf(_cilindro.massa_automatica, "marcar a caixa volta ao automático")


## Os passos digitados no painel valem para o arrasto da seta X; passo 0 = sem encaixe.
func _passos_no_arrasto() -> void:
	var pos: CamposPosicao = _painel.campos_posicao()
	pos.campo_passo_posicao().digitar("5 cm")
	await _quadros(2)
	_conf(is_equal_approx(_man.passo_posicao, 0.05), "passo de 5 cm no painel chega ao manipulador (%s)" % _man.passo_posicao)
	var x0: float = _cilindro.position.x
	await _arrastar_x(0.23)
	var dx: float = _cilindro.position.x - x0
	var r: float = dx / 0.05
	_conf(absf(dx) > 0.15 and absf(r - roundf(r)) < 1.0e-3, "arrasto em passos de 5 cm (andou %.4f m)" % dx)
	pos.campo_passo_posicao().digitar("0")
	await _quadros(2)
	_conf(_man.passo_posicao == 0.0, "passo 0 no painel = sem encaixe no manipulador")
	pos.campo_passo_posicao().digitar("1 cm")
	await _quadros(2)


## Apertar na seta e levar o mouse até cima do painel: a peça segue; soltar sobre o painel termina o gesto.
func _arrasto_sobre_o_painel() -> void:
	_preparar_camera()
	await _quadros(2)
	var p0: Vector2 = _ponto_da_seta(0, 0.7)
	await _apertar(p0)
	_conf(_man.em_gesto() and _man.arrastando, "(preparo) apertar na seta X começa o arrasto")
	var x_antes: float = _cilindro.position.x
	var alvo_tela: Vector2 = _painel.get_global_rect().get_center()
	await _mexer_apertado(_meio(p0, alvo_tela))
	var x_meio: float = _cilindro.position.x
	await _mexer_apertado(alvo_tela)
	_conf(_painel.get_global_rect().has_point(alvo_tela), "(preparo) o ponto de destino está sobre o painel")
	_conf(_man.em_gesto(), "o gesto continua com o mouse sobre o painel")
	_conf(absf(_cilindro.position.x - x_antes) > 0.01, "a peça segue o mouse até sobre o painel (%.3f m)" % (_cilindro.position.x - x_antes))
	_conf(_cilindro.position.x != x_meio, "e continua andando dentro do painel")
	await _soltar(alvo_tela)
	_conf(not _man.em_gesto(), "soltar o botão sobre o painel termina o gesto")
	var parado: float = _cilindro.position.x
	await _mexer_livre(alvo_tela + Vector2(-10.0, 0.0))
	_conf(_cilindro.position.x == parado, "depois de soltar, mexer o mouse não move a peça")
	_conf(_principal.selecao.peca() == _cilindro, "a peça continua selecionada")


## Digitar nos campos muda a peça: posição X, nome e massa.
func _campos_mudam_a_peca() -> void:
	var pos: CamposPosicao = _painel.campos_posicao()
	pos.campo_eixo(0).digitar("2,5 m")
	await _quadros(2)
	_conf(is_equal_approx(_cilindro.position.x, 2.5), "digitar 2,5 m em X leva a peça a x = 2,5 (%s)" % _cilindro.position.x)
	_painel.campo_nome().digitar("Eixo 1")
	await _quadros(2)
	_conf(_cilindro.nome == "Eixo 1", "digitar o nome muda a peça (\"%s\")" % _cilindro.nome)
	_painel.campos_material().campo_massa().digitar("500 g")
	await _quadros(2)
	_conf(is_equal_approx(_cilindro.massa(), 0.5) and not _cilindro.massa_automatica, "digitar 500 g dá massa manual de 0,5 kg (%s)" % _cilindro.massa())
	_painel.campos_material().campo_massa().digitar("0 g")
	_conf(_painel.texto_aviso() != "" and is_equal_approx(_cilindro.massa(), 0.5), "massa fora do limite: aviso e a massa não muda")


# ---------------------------------------------------------------- apoio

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


## Câmera de fora com a peça à esquerda do centro (o painel fica à direita e não cobre as setas).
func _preparar_camera() -> void:
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	_camera.azimute = CameraOrbital.AZIMUTE_INICIAL
	_camera.elevacao = CameraOrbital.ELEVACAO_INICIAL
	_camera.alvo = _cilindro.centro_no_mundo()
	_camera.distancia = 1.5
	_camera.zoom(0.0)
	_camera.alvo += _camera.global_transform.basis.x * 0.45
	_camera.zoom(0.0)
	_principal.selecao.selecionar(_cilindro)
	_man.atualizar()


func _ponto_da_seta(eixo: int, fracao: float) -> Vector2:
	return _camera.unproject_position(_man.position + Manipulador.direcao_do_eixo(eixo) * fracao * _man.scale.x)


func _meio(a: Vector2, b: Vector2) -> Vector2:
	return (a + b) * 0.5


## Arrasta a seta X até `metros` à frente da posição de agora (ponto da seta na tela) e solta.
func _arrastar_x(metros: float) -> void:
	_preparar_camera()
	await _quadros(2)
	var p0: Vector2 = _ponto_da_seta(0, 0.7)
	var ponto0: Vector3 = _man.position + Manipulador.direcao_do_eixo(0) * 0.7 * _man.scale.x
	var p1: Vector2 = _camera.unproject_position(ponto0 + Vector3(metros, 0.0, 0.0))
	await _apertar(p0)
	await _mexer_apertado(p1)
	await _soltar(p1)


func _roda(p: Vector2, botao: MouseButton, vezes: int) -> void:
	_mouse_movimento(p, 0)
	await _quadros(1)
	for i in vezes:
		for apertado in [true, false]:
			var e := InputEventMouseButton.new()
			e.position = p
			e.global_position = p
			e.button_index = botao
			e.pressed = apertado
			Input.parse_input_event(e)
		await _quadros(1)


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


func _foto(nome: String) -> void:
	await _quadros(2)
	var img: Image = root.get_texture().get_image()
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	img.save_png(pasta + "/" + nome)
