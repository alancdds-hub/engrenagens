extends SceneTree
## Teste de integração da 3.1-5: 3 engrenagens criadas por código na cena principal (janela virtual 800×600),
## selecionadas com o clique. Uso como em `testes.md`, item 6b. Foto `eng_0.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	var principal: Node = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	principal.caminho_autosave = "user://teste_engrenagem_autosave.json"
	DirAccess.remove_absolute(principal.caminho_autosave)
	root.add_child(principal)
	await _quadros(4)
	var camera: CameraOrbital = null
	for f in principal.get_children():
		if f is CameraOrbital:
			camera = f
	var lista: ListaPecas = principal.pecas
	var painel: PainelPropriedades = principal.painel_propriedades
	var engrenagens: Array[PecaEngrenagem] = []
	for par: Array in [[12, -0.906], [20, -0.806], [36, -0.648]]:
		var g := PecaEngrenagem.new()
		g.definir_dentes(par[0])
		g.position = Vector3(par[1], 0.273, 1.0)
		lista.adicionar(g)
		engrenagens.append(g)
	camera.alvo = Vector3(-0.6, 0.3, 1.0)
	camera.distancia = 0.65
	camera.azimute = 0.0
	camera.elevacao = 0.0
	camera.zoom(0.0)
	await _quadros(3)
	var esperado: Dictionary = {12: ["60 mm", "70 mm"], 20: ["100 mm", "110 mm"], 36: ["180 mm", "190 mm"]}
	# Da maior para a menor (e a maior de novo, para a foto): as setas da selecionada apontam para a direita e para
	# cima, então não cobrem o miolo da próxima.
	for i: int in [2, 1, 0, 2]:
		var g: PecaEngrenagem = engrenagens[i]
		# Clique no miolo do disco.
		await _clicar(camera.unproject_position(g.position + Vector3(0.0, 0.0, g.largura * 0.5)))
		var c: CamposEngrenagem = painel.campos_engrenagem()
		_conf(principal.selecao.peca() == g, "o clique seleciona a de %d dentes" % g.dentes)
		_conf(c.is_visible_in_tree() and [c.campo_primitivo().texto(), c.campo_externo().texto()] == esperado[g.dentes],
			"painel com os diâmetros de %d dentes" % g.dentes)
		_conf(not painel.campos_cilindro().visible and not painel.campos_mancal().visible, "blocos das outras peças escondidos")
	var bloco: CamposEngrenagem = painel.campos_engrenagem()
	painel.rolagem().ensure_control_visible(bloco.campo_passo())
	await _quadros(3)
	var visivel: Rect2 = painel.rolagem().get_global_rect()
	_conf(visivel.encloses(bloco.campo_passo().get_global_rect()), "o passo aparece ao rolar o painel")
	await _foto("eng_0.png")
	DirAccess.remove_absolute(principal.caminho_autosave)
	for f in _falhas:
		print("FALHA ", f)
	print("ok    integracao_engrenagem" if _falhas.is_empty() else "FALHA integracao_engrenagem")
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
	await _quadros(3)
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + "/" + nome)


func _conf(ok: bool, o_que: String) -> void:
	if not ok:
		_falhas.append(o_que)
