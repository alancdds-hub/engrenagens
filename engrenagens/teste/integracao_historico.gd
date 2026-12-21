extends SceneTree
## Teste de integração da 1.7-4: na cena principal, arrastar a seta, girar o anel, digitar num campo, colar e excluir
## (tudo por entrada de verdade) entram no histórico; desfazer tudo volta ao começo. Ainda sem Ctrl+Z (1.7-5): o
## desfazer é chamado direto. Foto `his_0.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	root.add_child(_principal)
	await _quadros(4)
	var camera: CameraOrbital = null
	for f in _principal.get_children():
		if f is CameraOrbital:
			camera = f
	var lista: ListaPecas = _principal.pecas
	var peca: Peca = lista.todas()[0]
	var man: Manipulador = _principal.manipulador
	var h: HistoricoComandos = _principal.ligacao.historico
	camera.definir_vista(CameraOrbital.Vista.LIVRE)
	camera.alvo = peca.centro_no_mundo()
	camera.distancia = 2.2
	camera.zoom(0.0)
	camera.alvo += camera.global_transform.basis.x * 0.6
	camera.zoom(0.0)
	await _quadros(4)
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	_conf(_principal.selecao.peca() == peca, "(preparo) o clique seleciona")
	_conf(h.quantos_para_desfazer() == 0, "selecionar não entra no histórico")
	var inicio: Dictionary = peca.dados()

	# Arrasto da seta X em três movimentos: um passo só.
	var de: Vector2 = camera.unproject_position(man.position + Vector3.RIGHT * 0.7 * man.scale.x)
	var para: Vector2 = camera.unproject_position(man.position + Vector3.RIGHT * (0.7 * man.scale.x + 0.3))
	await _botao(de, true)
	_conf(man.arrastando, "(preparo) pegou a seta")
	for t: float in [0.3, 0.6, 1.0]:
		await _mover(de.lerp(para, t), MOUSE_BUTTON_MASK_LEFT)
	await _botao(para, false)
	_conf(absf(peca.position.x - (float(inicio["posicao"][0]) + 0.3)) < 0.011, "(preparo) moveu 30 cm")
	_conf(h.quantos_para_desfazer() == 1, "o arrasto é um passo (%d)" % h.quantos_para_desfazer())
	var primeiro: Dictionary = peca.dados()

	# Segundo arrasto na mesma seta: é outro passo (não se junta ao primeiro).
	var c: Vector2 = camera.unproject_position(man.position + Vector3.RIGHT * 0.7 * man.scale.x)
	var d: Vector2 = camera.unproject_position(man.position + Vector3.RIGHT * (0.7 * man.scale.x - 0.1))
	await _botao(c, true)
	await _mover(d, MOUSE_BUTTON_MASK_LEFT)
	await _botao(d, false)
	_conf(h.quantos_para_desfazer() == 2, "o segundo arrasto é outro passo (%d)" % h.quantos_para_desfazer())
	var movido: Dictionary = peca.dados()

	# Giro no anel.
	await _tecla(KEY_E)
	var a: Vector2 = camera.unproject_position(man.position + Vector3(cos(0.8), sin(0.8), 0.0) * man.scale.x)
	var b: Vector2 = camera.unproject_position(man.position + Vector3(cos(1.6), sin(1.6), 0.0) * man.scale.x)
	await _botao(a, true)
	_conf(man.girando, "(preparo) pegou o anel")
	await _mover(a.lerp(b, 0.5), MOUSE_BUTTON_MASK_LEFT)
	await _mover(b, MOUSE_BUTTON_MASK_LEFT)
	await _botao(b, false)
	_conf(absf(peca.rotation.z) > 0.3, "(preparo) girou")
	_conf(h.quantos_para_desfazer() == 3, "o giro é um passo (%d)" % h.quantos_para_desfazer())

	# Campo Nome com clique e Enter.
	var painel: PainelPropriedades = _principal.painel_propriedades
	var nome: LineEdit = painel.campo_nome().caixa()
	await _clicar(nome.get_global_rect().get_center())
	nome.text = "Rolo"
	await _tecla(KEY_ENTER)
	_conf(peca.nome == "Rolo" and h.quantos_para_desfazer() == 4, "o nome é um passo (%d)" % h.quantos_para_desfazer())
	var editado: Dictionary = peca.dados()

	# Botões Copiar, Colar e Excluir.
	await _apertar(painel.botoes_edicao().botao_copiar())
	await _apertar(painel.botoes_edicao().botao_colar())
	_conf(lista.quantidade() == 2 and h.quantos_para_desfazer() == 5, "colar pelo botão é um passo")
	await _apertar(painel.botoes_edicao().botao_excluir())
	_conf(lista.quantidade() == 1 and h.quantos_para_desfazer() == 6, "excluir pelo botão é um passo")
	# Delete na original.
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.0, 0.1)))
	var id: int = peca.id
	await _tecla(KEY_DELETE)
	_conf(lista.quantidade() == 0 and h.quantos_para_desfazer() == 7, "Delete é um passo (%d)" % h.quantos_para_desfazer())
	await _quadros(2)

	h.desfazer()
	_conf(lista.quantidade() == 1 and lista.por_id(id) != null and lista.por_id(id).dados() == editado, "desfaz o Delete")
	h.desfazer()
	h.desfazer()
	_conf(lista.quantidade() == 1, "desfaz excluir e colar")
	h.desfazer()
	h.desfazer()
	_conf(lista.por_id(id).dados() == movido, "desfaz nome e giro")
	h.desfazer()
	_conf(lista.por_id(id).dados() == primeiro, "desfaz o segundo arrasto")
	h.desfazer()
	_conf(lista.por_id(id).dados() == inicio and not h.pode_desfazer(), "desfaz o primeiro arrasto: volta ao começo")

	# O painel e as setas releem a peça depois de desfazer e refazer.
	await _clicar(camera.unproject_position(lista.por_id(id).centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	h.refazer()
	await _quadros(3)
	var refeita: Peca = lista.por_id(id)
	_conf(absf(painel.campos_posicao().campo_eixo(0).valor_si() - refeita.position.x) < 1.0e-6, "o painel mostra o X refeito")
	_conf(man.position.distance_to(refeita.centro_no_mundo()) < 1.0e-5, "as setas acompanham")
	await _foto("his_0.png")
	_fim()


func _conf(condicao: bool, mensagem: String) -> void:
	_conferidas += 1
	if not condicao:
		_falhas.append(mensagem)


func _fim() -> void:
	for f in _falhas:
		print("FALHA ", f)
	print("%d conferidas, %d falhas" % [_conferidas, _falhas.size()])
	quit(0 if _falhas.is_empty() else 1)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _mover(p: Vector2, mascara: int) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	e.button_mask = mascara
	Input.parse_input_event(e)
	await _quadros(2)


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
	await _mover(p, 0)
	await _botao(p, true)
	await _botao(p, false)


func _apertar(b: Button) -> void:
	await _clicar(b.get_global_rect().get_center())


func _tecla(codigo: Key) -> void:
	for apertada: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertada
		Input.parse_input_event(e)
		await _quadros(2)


func _foto(nome: String) -> void:
	await _quadros(3)
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + "/" + nome)
