extends SceneTree
## Integração da 2.2-3: massa e J do volante no painel da cena principal (janela virtual 800×600).
## Uso como em `testes.md`, item 6b. Fotos `ine_*.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_inercia_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	if not "campos_inercia" in _principal:
		print("FALHA integracao_inercia: a cena não tem o bloco de J")
		quit(1)
		return
	var camera: CameraOrbital = null
	for f in _principal.get_children():
		if f is CameraOrbital:
			camera = f
	camera.alvo = Vector3(-0.8, 0.3, 0.8)
	camera.distancia = 1.6
	camera.zoom(0.0)
	await _quadros(3)
	var painel: PainelPropriedades = _principal.painel_propriedades
	var bloco: CamposInercia = _principal.campos_inercia
	await _clicar(_principal.botoes_adicionar.botao("volante").get_global_rect().get_center())
	var v := _principal.selecao.peca() as PecaVolante
	_conf(v != null, "o clique cria o volante selecionado")
	if v != null:
		await _quadros(3)
		_conf(bloco.is_visible_in_tree() and bloco.campo_j().texto() == "0,18727 kg·m²", "J no painel: " + bloco.campo_j().texto())
		# Em 800×600 o corpo do painel rola: o bloco fica abaixo das medidas e tem que caber inteiro ao rolar.
		painel.rolagem().ensure_control_visible(bloco)
		await _quadros(3)
		var area: Rect2 = painel.rolagem().get_global_rect()
		_conf(area.encloses(bloco.get_global_rect()), "bloco cabe na rolagem %s em %s" % [bloco.get_global_rect(), area])
		await _foto("ine_0_novo.png")
		painel.campos_material().escolher("alumínio")
		await _quadros(3)
		_conf(bloco.campo_massa().texto() == "5,726 kg" and bloco.campo_j().texto() == "0,064412 kg·m²",
			"alumínio: %s, %s" % [bloco.campo_massa().texto(), bloco.campo_j().texto()])
		painel.campos_cilindro().campo_raio().digitar("30 cm")
		await _quadros(3)
		_conf(absf(bloco.campo_j().valor_si() - 1.0306) < 1.0e-3, "raio 30 cm: " + bloco.campo_j().texto())
		var outra: Peca = null
		for p in _principal.pecas.get_children():
			if p is PecaCilindro and not p is PecaVolante:
				outra = p
		_principal.selecao.selecionar(outra)
		await _quadros(3)
		_conf(outra != null and painel.visible and not bloco.visible, "escondido no cilindro")
	DirAccess.remove_absolute(_principal.caminho_autosave)
	for f in _falhas:
		print("FALHA ", f)
	print("ok    integracao_inercia" if _falhas.is_empty() else "FALHA integracao_inercia")
	quit(0 if _falhas.is_empty() else 1)


func _clicar(onde: Vector2) -> void:
	for apertado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = apertado
		e.position = onde
		e.global_position = onde
		Input.parse_input_event(e)
		await _quadros(2)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _foto(nome: String) -> void:
	await RenderingServer.frame_post_draw
	DirAccess.make_dir_recursive_absolute("res://teste/saida")
	root.get_texture().get_image().save_png("res://teste/saida/" + nome)


func _conf(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append(mensagem)
