extends SceneTree
## Teste de integração da 3.2-4: par de engrenagens na cena principal (janela virtual 800×600), selecionado com o
## clique. Uso como em `testes.md`, item 6b. Fotos `aviso_eng_0.png` e `aviso_eng_1.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	var principal: Node = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	principal.caminho_autosave = "user://teste_aviso_engrenamento_autosave.json"
	DirAccess.remove_absolute(principal.caminho_autosave)
	root.add_child(principal)
	await _quadros(4)
	var camera: CameraOrbital = null
	for f in principal.get_children():
		if f is CameraOrbital:
			camera = f
	var lista: ListaPecas = principal.pecas
	var aviso: AvisoEngrenamento = principal.aviso_engrenamento
	var painel: PainelPropriedades = principal.painel_propriedades
	var pequena := PecaEngrenagem.new()
	pequena.definir_dentes(12)
	pequena.position = Vector3(-0.75, 0.273, 1.0)
	lista.adicionar(pequena)
	var grande := PecaEngrenagem.new()
	grande.position = pequena.position + Vector3(0.08, 0.0, 0.0)
	lista.adicionar(grande)
	camera.alvo = Vector3(-0.6, 0.3, 1.0)
	camera.distancia = 0.65
	camera.azimute = 0.0
	camera.elevacao = 0.0
	camera.zoom(0.0)
	await _quadros(3)

	await _clicar_em(camera, grande)
	_conf(principal.selecao.peca() == grande, "o clique seleciona a de 20 dentes")
	_conf(aviso.is_visible_in_tree() and aviso.text == "Engrenada com %s" % pequena.nome, "engrenada: " + aviso.text)
	var tela: Rect2 = Rect2(Vector2.ZERO, Vector2(800, 600))
	_conf(tela.encloses(aviso.get_global_rect()), "o aviso cabe na tela")
	_conf(aviso.get_global_rect().end.y <= painel.rolagem().get_global_rect().position.y + 0.5, "fica acima da rolagem")
	painel.rolagem().scroll_vertical = 10000
	await _quadros(3)
	_conf(painel.rolagem().scroll_vertical > 0 and tela.encloses(aviso.get_global_rect()), "não some ao rolar")
	_conf(tela.encloses(painel.get_global_rect()), "o painel continua dentro da tela")
	await _foto("aviso_eng_0.png")

	await _clicar_em(camera, pequena)
	_conf(aviso.text == "Engrenada com %s" % grande.nome, "a outra do par: " + aviso.text)
	# Movida por código (60 mm entre centros): o aviso acompanha sem novo clique.
	painel.rolagem().scroll_vertical = 0
	pequena.position.x = grande.position.x - 0.06
	await _quadros(3)
	_conf(aviso.text == "Sobreposta com %s" % grande.nome, "muda ao mover: " + aviso.text)
	await _foto("aviso_eng_1.png")

	await _clicar(Vector2(60, 450))
	_conf(principal.selecao.peca() == null and not aviso.is_visible_in_tree(), "clique no vazio esconde")
	DirAccess.remove_absolute(principal.caminho_autosave)
	for f in _falhas:
		print("FALHA ", f)
	print("ok    integracao_aviso_engrenamento" if _falhas.is_empty() else "FALHA integracao_aviso_engrenamento")
	quit(0 if _falhas.is_empty() else 1)


func _clicar_em(camera: CameraOrbital, g: PecaEngrenagem) -> void:
	await _clicar(camera.unproject_position(g.position + Vector3(0.0, 0.0, g.largura * 0.5)))


func _clicar(onde: Vector2) -> void:
	for apertado in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = apertado
		e.position = onde
		e.global_position = onde
		Input.parse_input_event(e)
		await _quadros(2)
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
