extends SceneTree
## Integração da 2.3-3: o giro da simulação na cena principal (janela virtual 800×600). Um eixo com volante preso,
## ω = π/2 rad/s, 240 sub-passos (1 s) pelo passo a passo: o desenho gira 90° e nada do giro vai para os dados.
## Uso como em `testes.md`, item 6b. Fotos `sim_0_parado.png` e `sim_1_giro.png`. Sai com 0 ou 1.

var _falhas: Array[String] = []
var _principal: Node = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = "user://teste_sim_rotacao_autosave.json"
	DirAccess.remove_absolute(_principal.caminho_autosave)
	root.add_child(_principal)
	await _quadros(4)
	if not "simulacao" in _principal or not _principal.simulacao is SimRotacao:
		print("FALHA integracao_sim_rotacao: a cena não tem a simulação de giro")
		quit(1)
		return
	var camera: CameraOrbital = null
	for f in _principal.get_children():
		if f is CameraOrbital:
			camera = f
	camera.alvo = Vector3(-0.8, 0.5, 0.8)
	camera.distancia = 1.8
	camera.azimute = 0.0
	camera.elevacao = 0.25
	camera.zoom(0.0)
	var lista: ListaPecas = _principal.pecas
	var eixo := PecaEixo.new()
	eixo.position = Vector3(-0.8, 0.5, 0.8)
	lista.adicionar(eixo)
	var volante := PecaVolante.new()
	volante.position = eixo.position
	lista.adicionar(volante)
	EncaixeVolante.encaixar(lista, volante)
	await _quadros(3)
	_conf(volante.preso_a == eixo.id, "o volante encaixa no eixo")
	var antes: String = JSON.stringify(lista.dados())
	await _foto("sim_0_parado.png")
	var c: IntegradorRotacional = _principal.simulacao.integrador(eixo)
	c.omega = PI / 2.0
	for i in 60:
		_principal.relogio.passo_a_passo()
		await physics_frame
	await _quadros(3)
	_conf(_principal.relogio.subpassos == 240, "240 sub-passos feitos: %d" % _principal.relogio.subpassos)
	_conf(absf(eixo.angulo_sim - PI / 2.0) < 1.0e-6, "eixo girou 90°: %f" % eixo.angulo_sim)
	_conf(absf(volante.angulo_sim - PI / 2.0) < 1.0e-6, "volante girou 90°: %f" % volante.angulo_sim)
	_conf(JSON.stringify(lista.dados()) == antes, "os dados das peças não mudaram com o giro")
	_conf(_principal.relogio.aviso == "", "sem aviso na tela")
	_principal.selecao.selecionar(volante)
	await _quadros(3)
	_conf(volante.contorno != null, "o contorno de destaque aparece no volante girado")
	await _foto("sim_1_giro.png")
	_principal.selecao.selecionar(null)
	DirAccess.remove_absolute(_principal.caminho_autosave)
	for f in _falhas:
		print("FALHA ", f)
	print("ok    integracao_sim_rotacao" if _falhas.is_empty() else "FALHA integracao_sim_rotacao")
	quit(0 if _falhas.is_empty() else 1)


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
