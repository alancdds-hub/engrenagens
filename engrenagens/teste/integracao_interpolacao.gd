extends SceneTree
## Integração da 2.6-1: na cena principal (janela virtual 800×600), rodando a 0,1× pelos quadros de física de
## verdade, o eixo e o volante andam em todo quadro o mesmo ângulo. Uso como em `testes.md`, item 6b.

var _falhas: Array[String] = []


func _initialize() -> void:
	_rodar()


func _rodar() -> void:
	var principal: Node = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	principal.caminho_autosave = "user://teste_interpolacao_autosave.json"
	DirAccess.remove_absolute(principal.caminho_autosave)
	root.add_child(principal)
	for i in 4:
		await process_frame
	var lista: ListaPecas = principal.pecas
	var eixo := PecaEixo.new()
	eixo.position = Vector3(-0.8, 0.5, 0.8)
	lista.adicionar(eixo)
	var volante := PecaVolante.new()
	volante.position = eixo.position
	lista.adicionar(volante)
	EncaixeVolante.encaixar(lista, volante)
	principal.simulacao.integrador(eixo).omega = 6.0
	principal.relogio.definir_velocidade(0)
	principal.relogio.iniciar()
	for i in 4:
		await physics_frame
	# `physics_frame` vem antes dos `_physics_process`: cada espera vê o desenho deixado pelo quadro anterior.
	var antes: float = eixo.angulo_sim
	var passos: Array[float] = []
	for i in 30:
		await physics_frame
		passos.append(angle_difference(antes, eixo.angulo_sim))
		antes = eixo.angulo_sim
		_conf(volante.angulo_sim == eixo.angulo_sim, "volante junto do eixo no quadro %d" % i)
	var esperado: float = 6.0 * 0.1 / 60.0
	for i in passos.size():
		_conf(absf(passos[i] - esperado) < 1.0e-5, "quadro %d andou %.6f rad, esperado %.6f" % [i, passos[i], esperado])
	_conf(principal.relogio.aviso == "", "sem aviso na tela")
	print("passo por quadro a 0,1×: mín %.6f, máx %.6f rad" % [passos.min(), passos.max()])
	DirAccess.remove_absolute(principal.caminho_autosave)
	for f in _falhas:
		print("FALHA ", f)
	print("ok    integracao_interpolacao" if _falhas.is_empty() else "FALHA integracao_interpolacao")
	quit(0 if _falhas.is_empty() else 1)


func _conf(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append(mensagem)
