extends SceneTree
## Integração da 2.6-2: na cena principal, motor + eixo + volante com carga e freio mostram as setas e a foto.
## Uso como em `testes.md`, item 6b.

var _falhas: Array[String] = []


func _initialize() -> void:
	_rodar()


func _rodar() -> void:
	var principal: Node = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	principal.caminho_autosave = "user://teste_setas_autosave.json"
	DirAccess.remove_absolute(principal.caminho_autosave)
	root.add_child(principal)
	for i in 4:
		await process_frame
	var lista: ListaPecas = principal.pecas
	for p in lista.todas():
		lista.remover(p.id)
		p.free()
	var eixo := PecaEixo.new()
	eixo.position = Vector3(0.0, 0.4, 0.0)
	lista.adicionar(eixo)
	var volante := PecaVolante.new()
	volante.position = eixo.position
	lista.adicionar(volante)
	EncaixeVolante.encaixar(lista, volante)
	var motor := PecaMotor.new()
	motor.position = eixo.position - Vector3(0.0, 0.0, 0.35)
	lista.adicionar(motor)
	LigacaoPecas.ligar(lista, eixo.id, motor.id)
	eixo.carga = 1.5
	eixo.freio = 0.1
	_conf(principal.setas.quantidade() == 0, "pausado no começo: sem setas")
	principal.relogio.iniciar()
	for i in 30:
		await physics_frame
	_conf(principal.setas.quantidade() == 3, "motor, carga e freio: veio %d" % principal.setas.quantidade())
	_conf(principal.relogio.aviso == "", "sem aviso na tela")
	await _foto("setas_canto.png", principal, eixo, Vector3(0.7, 0.45, 0.75))
	DirAccess.remove_absolute(principal.caminho_autosave)
	for f in _falhas:
		print("FALHA ", f)
	print("ok    integracao_setas" if _falhas.is_empty() else "FALHA integracao_setas")
	quit(0 if _falhas.is_empty() else 1)


func _foto(nome: String, principal: Node, alvo: Node3D, direcao: Vector3) -> void:
	var camera := Camera3D.new()
	principal.add_child(camera)
	camera.fov = 40.0
	camera.look_at_from_position(alvo.position + direcao.normalized() * 1.3, alvo.position)
	camera.make_current()
	for i in 3:
		await process_frame
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	root.get_texture().get_image().save_png(pasta + "/" + nome)
	camera.free()


func _conf(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append(mensagem)
