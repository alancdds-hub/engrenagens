extends Node3D
## Cena base (partes 0.4 e 0.5): câmera orbital, piso com grade de 1 m, luz com sombras leves e um cubo de 1 m
## como escala, tudo montado por código. A simulação roda no relógio `RelogioSim` (passo fixo de 1/240 s),
## chamado em `_physics_process`; o desenho e os textos se atualizam em `_process`, separados da simulação.
## Espaço = simular/pausar (a CameraOrbital só usa 1, 3, 7 e F, então não há conflito).
## Parte 1.3a: clique esquerdo seleciona a peça sob o mouse (raio da câmera); clicar no vazio desmarca; F enquadra
## a peça selecionada (ou o cubo, sem seleção). Botões da interface ficam com o clique deles (não chega aqui).
## Parte 1.3b-2: a peça selecionada mostra o contorno amarelo de destaque (`Peca.definir_destacada`); ele some ao
## desmarcar, ao trocar de peça e quando a peça sai da lista ou é liberada.
## Parte 1.4b-1: as setas dos eixos X, Y e Z (`Manipulador`) aparecem na peça selecionada, só visual; W liga o modo
## mover (setas) e E o modo girar (setas somem; o anel vem na 1.4b-3). Elas não são peças: não entram em “Peças: N”.
## Parte 1.4b-2: apertar o botão esquerdo numa seta começa o arrasto (a seta pega o clique ANTES da seleção, então a
## peça não é desmarcada); mexer o mouse move a peça por aquele eixo; soltar o botão termina. Ver `Manipulador`.
## Parte 1.4b-4: no modo girar, apertar no anel e mexer o mouse gira a peça em Z (passos de 5°); mesma regra de clique e de soltar.
## Parte 1.5-3/1.5-4: os passos do painel valem para o arrasto e o giro; movimento e soltar do mouse durante o gesto
## são tratados em `_input` (continuam valendo sobre o painel).
## Parte 1.5-1: o painel de propriedades (`PainelPropriedades`) fica na coluna da direita, abaixo do relógio; aparece com
## a peça selecionada e segura o clique do mouse (clicar nele não desmarca a peça).
## Parte 1.6-1: Delete exclui a peça selecionada (`excluir_selecionada`); com o foco num campo de texto, não.
## Parte 1.6-2: Ctrl+C copia a selecionada e Ctrl+V cola uma nova ao lado (`AreaTransferencia`); idem: não no campo de texto.
## Parte 1.6-3: os botões Copiar, Colar e Excluir do painel chamam as mesmas funções.

const COR_FUNDO: Color = Color(0.82, 0.85, 0.89)
const COR_TEXTO: Color = Color(0.10, 0.12, 0.16)
const COR_AVISO: Color = Color(0.75, 0.08, 0.08)
const TAMANHO_FONTE: int = 20
## O que o F enquadra quando não há peça selecionada: o cubo de 1 m (esfera de raio metade da diagonal).
const CENTRO_CUBO: Vector3 = Vector3(0.5, 0.5, 0.5)
const RAIO_CUBO: float = 0.87
## Folga no clique nas setas (parte 1.4b-2): fração da distância da câmera (uns 6 pixels com a janela de 600 px).
const FOLGA_SETA: float = 0.008

## Relógio da simulação (público para os testes de integração).
var relogio: RelogioSim
## Peças na cena (parte 1.1; público para os testes de integração).
var pecas: ListaPecas
## Peça selecionada (parte 1.3a; público para os testes de integração).
var selecao: Selecao
## Setas dos eixos na peça selecionada e modo mover ou girar (parte 1.4b-1; público para os testes de integração).
var manipulador: Manipulador
## Painel de propriedades da peça selecionada (parte 1.5-1; público para os testes de integração).
var painel_propriedades: PainelPropriedades
## Cópia guardada pelo Ctrl+C (parte 1.6-2; público para os testes de integração).
var area_transferencia: AreaTransferencia = AreaTransferencia.new()

## Peça que está com o contorno ligado agora (pode já ter sido liberada: conferir com `is_instance_valid`).
var _destacada: Peca = null
var _camera: CameraOrbital
var _coluna_direita: VBoxContainer
var _info: Label
var _texto_relogio: Label
var _texto_aviso: Label
var _botao_simular: Button
var _botao_passo: Button
var _botoes_velocidade: Array[Button] = []
var _ultimo_texto_relogio: String = ""
var _ultimo_aviso: String = "-"


func _ready() -> void:
	relogio = RelogioSim.new()
	_montar_ambiente()
	_montar_luz()
	add_child(PisoGrade.new())
	_montar_cubo_de_escala()
	_montar_camera()
	_montar_interface()
	_montar_pecas()
	_atualizar_info()
	_atualizar_relogio()


## Simulação: só o relógio de passo fixo, uma vez por quadro de física (60 Hz: 4 sub-passos de 1/240 s).
func _physics_process(delta: float) -> void:
	relogio.avancar(delta)


## Desenho: só atualiza textos e botões (nada de simulação aqui).
func _process(_delta: float) -> void:
	_atualizar_relogio()
	if manipulador.em_gesto() and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		manipulador.terminar_gesto() # o botão foi solto onde este nó não vê (sobre um botão da tela, fora da janela)
	manipulador.atualizar() # a peça pode ter se mexido: as setas acompanham


## Durante um arrasto ou giro o mouse continua valendo mesmo sobre o painel de propriedades (que segura o clique e
## não deixaria o movimento chegar ao `_unhandled_input`): movimento e soltar do botão esquerdo são tratados aqui.
func _input(evento: InputEvent) -> void:
	if not manipulador.em_gesto():
		return
	if evento is InputEventMouseMotion:
		var mov := evento as InputEventMouseMotion
		if mov.button_mask & MOUSE_BUTTON_MASK_LEFT:
			var origem: Vector3 = _camera.project_ray_origin(mov.position)
			var direcao: Vector3 = _camera.project_ray_normal(mov.position)
			if manipulador.arrastando:
				manipulador.arrastar(origem, direcao)
			else:
				manipulador.girar(origem, direcao)
		else:
			manipulador.terminar_gesto()
		get_viewport().set_input_as_handled()
	elif evento is InputEventMouseButton:
		var botao := evento as InputEventMouseButton
		if botao.button_index == MOUSE_BUTTON_LEFT and not botao.pressed:
			manipulador.terminar_gesto()
			get_viewport().set_input_as_handled()


func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton:
		var botao := evento as InputEventMouseButton
		if botao.button_index == MOUSE_BUTTON_LEFT:
			if botao.pressed:
				if not _pegar_seta(botao.position): # a seta pega o clique antes da seleção
					_clicar(botao.position)
				get_viewport().set_input_as_handled()
	elif evento is InputEventKey:
		var tecla := evento as InputEventKey
		if tecla.pressed and not tecla.echo and tecla.is_command_or_control_pressed() and not (tecla.alt_pressed or tecla.shift_pressed):
			if (tecla.keycode == KEY_C or tecla.keycode == KEY_V) and not get_viewport().gui_get_focus_owner() is LineEdit:
				_copiar_ou_colar(tecla.keycode == KEY_C) # Ctrl+C e Ctrl+V (1.6-2); no campo de texto, o texto cuida
				get_viewport().set_input_as_handled()
		elif tecla.pressed and not tecla.echo and not (tecla.ctrl_pressed or tecla.alt_pressed or tecla.meta_pressed):
			match tecla.keycode:
				KEY_SPACE:
					relogio.alternar()
					get_viewport().set_input_as_handled()
				KEY_W:
					manipulador.definir_modo(Manipulador.Modo.MOVER)
					get_viewport().set_input_as_handled()
				KEY_E:
					manipulador.definir_modo(Manipulador.Modo.GIRAR)
					get_viewport().set_input_as_handled()
				KEY_DELETE:
					# A caixa de só leitura (volume) com foco pode deixar a tecla passar: conferir o foco aqui.
					if not get_viewport().gui_get_focus_owner() is LineEdit:
						excluir_selecionada()
						get_viewport().set_input_as_handled()


## Tira a peça selecionada da lista e a libera (parte 1.6-1); sem seleção, não faz nada. Um arrasto ou giro em
## andamento termina antes. Seleção, contorno, setas, painel e textos se atualizam pelo `mudou` da lista.
func excluir_selecionada() -> void:
	var p: Peca = selecao.peca()
	if p == null:
		return
	manipulador.terminar_gesto()
	pecas.remover(p.id).free()


## Ctrl+C guarda a selecionada; Ctrl+V cola uma peça nova ao lado e a seleciona (parte 1.6-2). Um arrasto ou giro
## em andamento termina sozinho: o `Manipulador` acompanha a troca de seleção.
func _copiar_ou_colar(copiar: bool) -> void:
	if copiar:
		area_transferencia.copiar(selecao.peca())
		return
	var nova: Peca = area_transferencia.colar(pecas)
	if nova != null:
		selecao.selecionar(nova)


func _montar_ambiente() -> void:
	var amb := Environment.new()
	amb.background_mode = Environment.BG_COLOR
	amb.background_color = COR_FUNDO
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color(0.85, 0.88, 0.95)
	amb.ambient_light_energy = 0.55
	var no := WorldEnvironment.new()
	no.environment = amb
	add_child(no)


func _montar_luz() -> void:
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-55.0, -60.0, 0.0) # a sombra cai para a direita da vista inicial
	luz.light_energy = 0.55
	luz.shadow_enabled = true
	luz.shadow_blur = 1.0
	luz.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	luz.directional_shadow_max_distance = 40.0 # sombra mais nítida perto da câmera
	add_child(luz)


## Cubo de 1 m de lado ocupando uma célula da grade: dá a noção de escala.
func _montar_cubo_de_escala() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.85, 0.6, 0.2)
	material.roughness = 0.7
	var cubo := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(1.0, 1.0, 1.0)
	cubo.mesh = caixa
	cubo.material_override = material
	cubo.position = Vector3(0.5, 0.5, 0.5)
	add_child(cubo)


## Lista de peças com a peça de teste da 1.1: um cilindro de 30 cm de diâmetro, eixo em Z, apoiado no piso.
func _montar_pecas() -> void:
	pecas = ListaPecas.new()
	pecas.name = "Pecas"
	add_child(pecas)
	var cilindro := PecaCilindro.new()
	cilindro.position = Vector3(1.8, cilindro.raio, 0.5)
	pecas.adicionar(cilindro)
	pecas.mudou.connect(_atualizar_info)
	selecao = Selecao.new(pecas)
	selecao.mudou.connect(_atualizar_destaque)
	selecao.mudou.connect(_atualizar_info)
	manipulador = Manipulador.new(selecao)
	manipulador.modo_mudou.connect(_atualizar_info)
	add_child(manipulador)
	painel_propriedades = PainelPropriedades.new(selecao, manipulador, area_transferencia)
	var botoes: BotoesEdicao = painel_propriedades.botoes_edicao()
	botoes.copiar.connect(_copiar_ou_colar.bind(true))
	botoes.colar.connect(_copiar_ou_colar.bind(false))
	botoes.excluir.connect(excluir_selecionada)
	_coluna_direita.add_child(painel_propriedades)


## Liga o contorno só na peça selecionada: desliga o da anterior (se ela ainda existe) e liga o da nova.
## Se a peça anterior foi liberada com `free`, não há o que desligar (o contorno foi junto com ela).
func _atualizar_destaque() -> void:
	var nova: Peca = selecao.peca()
	if is_instance_valid(_destacada) and _destacada != nova:
		_destacada.definir_destacada(false)
	_destacada = nova
	if nova != null:
		nova.definir_destacada(true)


## Clique esquerdo numa seta (modo mover) ou no anel (modo girar) do manipulador: começa o arrasto ou o giro e devolve
## true (o clique não chega à seleção).
func _pegar_seta(posicao: Vector2) -> bool:
	var origem: Vector3 = _camera.project_ray_origin(posicao)
	var direcao: Vector3 = _camera.project_ray_normal(posicao)
	var folga: float = _camera.distancia * FOLGA_SETA
	return manipulador.iniciar_arrasto(origem, direcao, folga) or manipulador.iniciar_giro(origem, direcao, folga)


## Clique esquerdo na cena: o raio da câmera pelo ponto clicado escolhe a peça mais perto; sem peça no caminho, desmarca.
func _clicar(posicao: Vector2) -> void:
	var origem: Vector3 = _camera.project_ray_origin(posicao)
	var direcao: Vector3 = _camera.project_ray_normal(posicao)
	selecao.escolher_no_raio(origem, direcao)


## Chamada pela câmera a cada F: o foco passa a ser a peça selecionada (onde ela está agora) ou o cubo.
func _foco_da_selecao() -> void:
	var p: Peca = selecao.peca()
	if p != null:
		_camera.foco_centro = p.centro_no_mundo()
		_camera.foco_raio = p.raio_de_enquadre()
	else:
		_camera.foco_centro = CENTRO_CUBO
		_camera.foco_raio = RAIO_CUBO


func _montar_camera() -> void:
	_camera = CameraOrbital.new()
	_camera.foco_centro = CENTRO_CUBO
	_camera.foco_raio = RAIO_CUBO
	_camera.antes_de_enquadrar = _foco_da_selecao
	add_child(_camera)
	_camera.mudou.connect(_atualizar_info)


func _montar_interface() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	_info = _novo_texto()
	_info.position = Vector2(16.0, 12.0)
	camada.add_child(_info)

	var ajuda := _novo_texto()
	ajuda.text = "Clique esquerdo: selecionar   |   Botão direito + arrastar: girar   |   Botão do meio + arrastar: deslocar   |   Roda: zoom   |   F: enquadrar   |   1: frente   3: lado   7: topo   |   W: mover (arraste uma seta)   E: girar (arraste o anel)   |   Espaço: simular/pausar"
	ajuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ajuda.anchor_left = 0.0
	ajuda.anchor_right = 1.0
	ajuda.anchor_top = 1.0
	ajuda.anchor_bottom = 1.0
	ajuda.offset_left = 16.0
	ajuda.offset_right = -16.0
	ajuda.offset_top = -12.0
	ajuda.offset_bottom = -12.0
	ajuda.grow_vertical = Control.GROW_DIRECTION_BEGIN
	camada.add_child(ajuda)

	_montar_painel_do_relogio(camada)


## Canto superior direito: relógio, simular/pausar, passo a passo, velocidades e o aviso de valor inválido.
func _montar_painel_do_relogio(camada: CanvasLayer) -> void:
	var painel := VBoxContainer.new()
	painel.add_theme_constant_override("separation", 6)
	painel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 16)
	painel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	camada.add_child(painel)
	_coluna_direita = painel # o painel de propriedades entra aqui embaixo (em `_montar_pecas`)

	_texto_relogio = _novo_texto()
	_texto_relogio.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	painel.add_child(_texto_relogio)

	var linha1 := HBoxContainer.new()
	linha1.alignment = BoxContainer.ALIGNMENT_END
	linha1.add_theme_constant_override("separation", 6)
	painel.add_child(linha1)
	_botao_simular = _novo_botao("Simular (Espaço)", "Simula ou pausa (Espaço)")
	_botao_simular.custom_minimum_size.x = 190.0
	_botao_simular.pressed.connect(func() -> void: relogio.alternar())
	linha1.add_child(_botao_simular)
	_botao_passo = _novo_botao("Passo", "Pausa e avança 1/60 s")
	_botao_passo.pressed.connect(func() -> void: relogio.passo_a_passo())
	linha1.add_child(_botao_passo)

	var linha2 := HBoxContainer.new()
	linha2.alignment = BoxContainer.ALIGNMENT_END
	linha2.add_theme_constant_override("separation", 4)
	painel.add_child(linha2)
	var grupo := ButtonGroup.new()
	for i in RelogioSim.VELOCIDADES.size():
		var b := _novo_botao(_texto_velocidade(RelogioSim.VELOCIDADES[i]), "Velocidade da simulação")
		b.toggle_mode = true
		b.button_group = grupo
		b.custom_minimum_size.x = 64.0
		b.pressed.connect(func() -> void: relogio.definir_velocidade(i))
		linha2.add_child(b)
		_botoes_velocidade.append(b)

	_texto_aviso = _novo_texto()
	_texto_aviso.add_theme_color_override("font_color", COR_AVISO)
	_texto_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto_aviso.custom_minimum_size.x = 380.0
	_texto_aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_texto_aviso.visible = false
	painel.add_child(_texto_aviso)


func _novo_texto() -> Label:
	var t := Label.new()
	t.add_theme_font_size_override("font_size", TAMANHO_FONTE)
	t.add_theme_color_override("font_color", COR_TEXTO)
	t.add_theme_color_override("font_outline_color", Color(1.0, 1.0, 1.0, 0.9))
	t.add_theme_constant_override("outline_size", 4)
	return t


## Botão sem foco: depois de clicar, o Espaço continua sendo o atalho de simular/pausar
## (com foco, o Espaço \"apertaria\" o botão de novo).
func _novo_botao(texto: String, dica: String) -> Button:
	var b := Button.new()
	b.text = texto
	b.tooltip_text = dica
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 18)
	return b


func _texto_velocidade(v: float) -> String:
	return Unidades.formatar_numero(v, 2) + "×"


func _atualizar_info() -> void:
	var d: float = _camera.distancia
	var dist_txt: String = Unidades.formatar(d, "cm", 0) if d < 1.0 else Unidades.formatar(d, "m", 1)
	var escolhida: Peca = selecao.peca()
	var texto_selecao: String = "nenhuma" if escolhida == null else "%s (id %d)" % [escolhida.nome, escolhida.id]
	_info.text = "Engrenagens (parte 1.4b)\nVista: %s\nDistância até o alvo: %s\nGrade: 1 m\nPeças: %d\nSelecionada: %s\nModo: %s" % [CameraOrbital.nome_da_vista(_camera.vista), dist_txt, pecas.quantidade(), texto_selecao, Manipulador.nome_do_modo(manipulador.modo)]


## Relógio, botões e aviso (só mexe na tela quando algo mudou).
func _atualizar_relogio() -> void:
	var estado: String = "Simulando" if relogio.rodando else "Pausada"
	var texto: String = "Tempo simulado: %s\n%s (%s)" % [RelogioSim.texto_tempo(relogio.tempo()), estado, _texto_velocidade(relogio.velocidade())]
	if texto != _ultimo_texto_relogio:
		_ultimo_texto_relogio = texto
		_texto_relogio.text = texto
		_botao_simular.text = "Pausar (Espaço)" if relogio.rodando else "Simular (Espaço)"
		for i in _botoes_velocidade.size():
			_botoes_velocidade[i].set_pressed_no_signal(i == relogio.indice_velocidade)
	if relogio.aviso != _ultimo_aviso:
		_ultimo_aviso = relogio.aviso
		_texto_aviso.text = relogio.aviso
		_texto_aviso.visible = relogio.aviso != ""
