extends RefCounted
## Check da 1.4b-1, sem janela: setas dos eixos na peça selecionada e modo mover/girar (`Manipulador`).
## Confere: tamanho da seta (respostas de caderno), direção e forma de cada seta, cores, sem luz nem sombra nem
## teste de profundidade, aparece só com peça selecionada no modo mover, segue a peça (posição, tamanho,
## `Manipulacao.mover_por_eixo`), não gira com a peça, modo (sinal só quando muda, valor inválido), e que as setas
## não são peça: não entram na lista nem na contagem, não têm contorno e o raio da seleção passa por elas.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_numeros()
	_forma()
	_aparece_e_some()
	_segue_a_peca()
	_nao_e_peca()
	_modo()
	_entradas_invalidas()
	_nao_vaza()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float, tol: float = 1.0e-6) -> bool:
	return absf(a - b) <= tol


func _perto_v(a: Vector3, b: Vector3, tol: float = 1.0e-6) -> bool:
	return a.distance_to(b) <= tol


## Lista com 1 cilindro (a peça de teste da cena: raio 15 cm, comprimento 10 cm, em (1,8; 0,15; 0,5)), a seleção
## e o manipulador. Quem chama libera `lista` e `manip` com `free`.
func _montar() -> Dictionary:
	var lista := ListaPecas.new()
	var p := PecaCilindro.new()
	p.position = Vector3(1.8, p.raio, 0.5)
	lista.adicionar(p)
	var sel := Selecao.new(lista)
	var manip := Manipulador.new(sel)
	return {"lista": lista, "peca": p, "selecao": sel, "manip": manip}


func _liberar(d: Dictionary) -> void:
	(d["manip"] as Manipulador).free()
	(d["lista"] as ListaPecas).free()


func _numeros() -> void:
	# Caderno: raio de enquadre do cilindro de teste = √(0,15² + 0,05²) = 0,158114; × 1,6 = 0,252982 m.
	_confere(_perto(Manipulador.comprimento_para(sqrt(0.15 * 0.15 + 0.05 * 0.05)), 0.252982, 1.0e-5), "comprimento do cilindro de teste = 25,3 cm")
	_confere(_perto(Manipulador.comprimento_para(1.0), 1.6), "raio 1 m dá seta de 1,6 m")
	_confere(_perto(Manipulador.comprimento_para(0.5), 0.8), "raio 0,5 m dá seta de 0,8 m")
	_confere(_perto(Manipulador.comprimento_para(0.05), 0.10), "peça pequena (raio 5 cm = 8 cm de seta) sobe ao mínimo de 10 cm")
	_confere(_perto(Manipulador.comprimento_para(0.0625), 0.10), "raio de 6,25 cm dá exatamente o mínimo de 10 cm")
	for ruim in [NAN, INF, -INF, 0.0, -1.0]:
		_confere(_perto(Manipulador.comprimento_para(ruim), Manipulador.COMPRIMENTO_MIN), "raio inválido %s dá o mínimo" % [str(ruim)])
	_confere(Manipulador.direcao_do_eixo(Manipulacao.EIXO_X) == Vector3(1.0, 0.0, 0.0), "eixo X aponta para +X")
	_confere(Manipulador.direcao_do_eixo(Manipulacao.EIXO_Y) == Vector3(0.0, 1.0, 0.0), "eixo Y aponta para +Y")
	_confere(Manipulador.direcao_do_eixo(Manipulacao.EIXO_Z) == Vector3(0.0, 0.0, 1.0), "eixo Z aponta para +Z")
	for ruim in [-1, 3, 99]:
		_confere(Manipulador.direcao_do_eixo(ruim) == Vector3.ZERO, "eixo %d inválido dá vetor zero" % [ruim])
	_confere(Manipulador.nome_do_modo(Manipulador.Modo.MOVER) == "mover", "nome do modo mover")
	_confere(Manipulador.nome_do_modo(Manipulador.Modo.GIRAR) == "girar", "nome do modo girar")


func _forma() -> void:
	var m := Manipulador.new(null)
	_confere(m.get_child_count() == 3, "tem 3 setas (%d filhos)" % m.get_child_count())
	var cores: Array[Color] = [Manipulador.COR_X, Manipulador.COR_Y, Manipulador.COR_Z]
	_confere(cores[0] != cores[1] and cores[1] != cores[2] and cores[0] != cores[2], "as 3 cores são diferentes")
	_confere(cores[0].r > 0.8 and cores[0].g < 0.3 and cores[0].b < 0.3, "X é vermelho")
	_confere(cores[1].g > 0.6 and cores[1].r < 0.3 and cores[1].b < 0.3, "Y é verde")
	_confere(cores[2].b > 0.9 and cores[2].r < 0.3 and cores[2].g < 0.4, "Z é azul")
	var nomes: Array[String] = ["seta_x", "seta_y", "seta_z"]
	var meshes: int = 0
	for eixo in 3:
		var seta: Node3D = m.get_node_or_null(nomes[eixo]) as Node3D
		_confere(seta != null, "existe %s" % nomes[eixo])
		if seta == null:
			continue
		# O desenho de cada seta fica ao longo do +Y local; a rotação da seta leva esse +Y para o eixo certo.
		var para_onde: Vector3 = seta.transform.basis * Vector3.UP
		_confere(_perto_v(para_onde, Manipulador.direcao_do_eixo(eixo)), "%s aponta para %s (aponta para %s)" % [nomes[eixo], Manipulador.direcao_do_eixo(eixo), para_onde])
		var haste: MeshInstance3D = seta.get_node_or_null("haste") as MeshInstance3D
		var ponta: MeshInstance3D = seta.get_node_or_null("ponta") as MeshInstance3D
		_confere(haste != null and ponta != null, "%s tem haste e ponta" % nomes[eixo])
		if haste == null or ponta == null:
			continue
		var mh := haste.mesh as CylinderMesh
		var mp := ponta.mesh as CylinderMesh
		_confere(mh != null and mp != null, "%s: haste e ponta são cilindros" % nomes[eixo])
		if mh == null or mp == null:
			continue
		# Comprimento 1: a haste vai de 0 até o começo da ponta e a ponta termina em 1.
		_confere(_perto(haste.position.y - mh.height * 0.5, 0.0), "%s: a haste começa no centro (0)" % nomes[eixo])
		_confere(_perto(haste.position.y + mh.height * 0.5, ponta.position.y - mp.height * 0.5), "%s: a ponta começa onde a haste termina" % nomes[eixo])
		_confere(_perto(ponta.position.y + mp.height * 0.5, 1.0), "%s: a seta termina em 1 (comprimento 1)" % nomes[eixo])
		_confere(mp.top_radius == 0.0 and mp.bottom_radius > mh.bottom_radius, "%s: ponta em cone, mais larga que a haste" % nomes[eixo])
		_confere(mh.top_radius == mh.bottom_radius and mh.bottom_radius > 0.0, "%s: haste cilíndrica" % nomes[eixo])
		for parte in [haste, ponta]:
			meshes += 1
			var mat := (parte as MeshInstance3D).material_override as StandardMaterial3D
			_confere(mat != null, "%s: parte tem material próprio" % nomes[eixo])
			if mat == null:
				continue
			_confere(mat.albedo_color == cores[eixo], "%s: cor do eixo" % nomes[eixo])
			_confere(mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED, "%s: sem luz" % nomes[eixo])
			_confere(mat.no_depth_test, "%s: sem teste de profundidade (aparece por cima da peça)" % nomes[eixo])
			_confere((parte as MeshInstance3D).cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s: sem sombra" % nomes[eixo])
	_confere(meshes == 6, "6 malhas no total (%d)" % meshes)
	_confere(not m.visible, "manipulador sem seleção nasce escondido")
	_confere(m.modo == Manipulador.Modo.MOVER, "nasce no modo mover")
	m.free()


func _aparece_e_some() -> void:
	var d: Dictionary = _montar()
	var p: PecaCilindro = d["peca"]
	var sel: Selecao = d["selecao"]
	var m: Manipulador = d["manip"]
	var comprimento: float = Manipulador.comprimento_para(p.raio_de_enquadre())
	_confere(not m.visible, "sem peça selecionada as setas estão escondidas")
	sel.selecionar(p)
	_confere(m.visible, "selecionar a peça mostra as setas")
	_confere(_perto_v(m.position, Vector3(1.8, 0.15, 0.5)), "setas no centro da peça (%s)" % [m.position])
	_confere(_perto(m.scale.x, comprimento) and _perto(m.scale.y, comprimento) and _perto(m.scale.z, comprimento), "escala uniforme = comprimento da seta (%s)" % [m.scale])
	_confere(_perto(comprimento, 0.252982, 1.0e-5), "seta de 25,3 cm no cilindro de teste")
	m.definir_modo(Manipulador.Modo.GIRAR)
	_confere(not m.visible, "modo girar esconde as setas (o anel vem na 1.4b-3)")
	sel.limpar()
	_confere(not m.visible, "sem seleção e no modo girar: escondidas")
	sel.selecionar(p)
	_confere(not m.visible, "peça selecionada no modo girar: setas escondidas")
	m.definir_modo(Manipulador.Modo.MOVER)
	_confere(m.visible, "voltar ao modo mover mostra as setas da peça selecionada")
	sel.limpar()
	_confere(not m.visible, "desmarcar esconde as setas")
	# Peça selecionada que sai da lista (sem free): a seleção se limpa e as setas somem.
	sel.selecionar(p)
	var tirada: Peca = (d["lista"] as ListaPecas).remover(p.id)
	_confere(tirada == p and not m.visible, "peça removida da lista: setas escondidas")
	(d["lista"] as ListaPecas).adicionar(p)
	sel.selecionar(p)
	_confere(m.visible, "(preparo) peça de volta na lista e selecionada: setas visíveis")
	# Peça liberada com free sem sair da lista: a seleção se limpa sozinha; no jogo o `_process` chama `atualizar`.
	p.free()
	m.atualizar()
	_confere(not m.visible, "peça liberada: setas escondidas depois do próximo `atualizar`")
	_liberar(d)


func _segue_a_peca() -> void:
	var d: Dictionary = _montar()
	var p: PecaCilindro = d["peca"]
	var m: Manipulador = d["manip"]
	(d["selecao"] as Selecao).selecionar(p)
	# Mover a peça pela matemática da 1.4a: as setas vão junto no próximo `atualizar`.
	p.position = Manipulacao.mover_por_eixo(p.position, Manipulacao.EIXO_X, 0.25, 0.01)
	_confere(not _perto(m.position.x, p.position.x, 1.0e-3), "(preparo) antes de `atualizar` as setas ainda estão no lugar antigo")
	m.atualizar()
	_confere(_perto_v(m.position, p.position), "depois de mover a peça 25 cm em X, as setas seguem (%s)" % [m.position])
	p.position = Manipulacao.mover_por_eixo(p.position, Manipulacao.EIXO_Z, -0.40, 0.01)
	m.atualizar()
	_confere(_perto_v(m.position, p.position), "depois de mover em Z, as setas seguem")
	# Raio maior: seta maior.
	p.definir_raio(0.5)
	m.atualizar()
	var esperado: float = Manipulador.comprimento_para(p.raio_de_enquadre())
	_confere(_perto(m.scale.x, esperado) and esperado > 0.8, "cilindro de raio 50 cm: seta de %s m (%s)" % [str(esperado), str(m.scale.x)])
	# Pontas no mundo: centro + direção × comprimento.
	for eixo in 3:
		var ponta: Vector3 = m.ponta_no_mundo(eixo)
		_confere(_perto_v(ponta, p.position + Manipulador.direcao_do_eixo(eixo) * esperado), "ponta do eixo %d no mundo (%s)" % [eixo, ponta])
	# Girar a peça não gira as setas: elas ficam nos eixos do mundo.
	p.rotation = Vector3(0.0, 0.0, 0.5)
	m.atualizar()
	_confere(m.rotation == Vector3.ZERO, "peça girada: o manipulador não gira")
	_confere(_perto_v(m.get_node("seta_x").transform.basis * Vector3.UP, Vector3.RIGHT), "peça girada: a seta X continua apontando para +X")
	_liberar(d)


func _nao_e_peca() -> void:
	var d: Dictionary = _montar()
	var lista: ListaPecas = d["lista"]
	var p: PecaCilindro = d["peca"]
	var sel: Selecao = d["selecao"]
	var m: Manipulador = d["manip"]
	sel.selecionar(p)
	_confere(lista.quantidade() == 1, "as setas não entram na contagem de peças (%d)" % lista.quantidade())
	_confere(m.get_parent() == null and not ((m as Node) is Peca), "o manipulador não é peça nem filho da lista")
	_confere(lista.todas().size() == 1, "a lista continua com 1 peça")
	# Nenhum nó das setas tem contorno nem a cor amarela do destaque, e a peça não fica destacada por causa delas.
	var fila: Array[Node] = [m]
	var amarelos: int = 0
	var nos: int = 0
	while not fila.is_empty():
		var no: Node = fila.pop_back()
		nos += 1
		if no.name == &"contorno":
			amarelos += 1
		if no is MeshInstance3D:
			var mat := (no as MeshInstance3D).material_override as StandardMaterial3D
			if mat != null and mat.albedo_color == PecaCilindro.COR_DESTAQUE:
				amarelos += 1
		fila.append_array(no.get_children())
	_confere(nos == 1 + 3 + 6 and amarelos == 0, "setas sem contorno nem cor de destaque (%d nós, %d amarelos)" % [nos, amarelos])
	_confere(not p.destacada, "mostrar as setas não destaca a peça (quem destaca é `principal.gd`)")
	# O raio da seleção passa pelas setas: um raio que cruza só a seta X (e erra a peça) desmarca em vez de escolher algo.
	# Seta X: de x = 1,8 até 1,8 + 0,253 em y = 0,15, z = 0,5. Raio vertical em x = 2,0 (a peça tem raio 15 cm: termina em 1,95).
	var achada: Peca = sel.escolher_no_raio(Vector3(2.0, 3.0, 0.5), Vector3.DOWN)
	_confere(achada == null and not sel.tem(), "raio que só cruza a seta não escolhe nada (a seta não é clicável ainda)")
	_liberar(d)


func _modo() -> void:
	var m := Manipulador.new(null)
	var avisos: Array[int] = [0]
	m.modo_mudou.connect(func() -> void: avisos[0] += 1)
	m.definir_modo(Manipulador.Modo.MOVER)
	_confere(avisos[0] == 0 and m.modo == Manipulador.Modo.MOVER, "mover no modo mover: nada muda, sem aviso")
	m.definir_modo(Manipulador.Modo.GIRAR)
	_confere(m.modo == Manipulador.Modo.GIRAR and avisos[0] == 1, "girar: modo muda e avisa 1 vez")
	m.definir_modo(Manipulador.Modo.GIRAR)
	_confere(avisos[0] == 1, "girar de novo: sem aviso")
	for ruim in [-1, 2, 7, 100]:
		m.definir_modo(ruim)
	_confere(m.modo == Manipulador.Modo.GIRAR and avisos[0] == 1, "modo inválido é ignorado, sem aviso")
	m.definir_modo(Manipulador.Modo.MOVER)
	_confere(m.modo == Manipulador.Modo.MOVER and avisos[0] == 2, "voltar a mover: muda e avisa")
	m.free()


func _entradas_invalidas() -> void:
	var m := Manipulador.new(null) # sem seleção
	m.atualizar()
	_confere(not m.visible, "sem seleção (null): atualizar não quebra e não mostra")
	_confere(m.ponta_no_mundo(5) == m.position and m.ponta_no_mundo(-1) == m.position, "ponta de eixo inválido = centro")
	m.definir_modo(Manipulador.Modo.GIRAR)
	m.atualizar()
	_confere(not m.visible, "sem seleção no modo girar: escondido")
	m.free()
	# Peça com raio de enquadre inválido não gera seta com tamanho inválido (a base devolve 5 cm: seta mínima).
	var lista := ListaPecas.new()
	var base := Peca.new()
	lista.adicionar(base)
	var sel := Selecao.new(lista)
	var m2 := Manipulador.new(sel)
	sel.selecionar(base)
	_confere(m2.visible and _perto(m2.scale.x, Manipulador.COMPRIMENTO_MIN), "peça base (sem forma): seta do tamanho mínimo (%s)" % [str(m2.scale.x)])
	m2.free()
	lista.free()


func _nao_vaza() -> void:
	# Criar e liberar muitos manipuladores com seleção ligada não deve deixar nó para trás (o Godot avisa vazamento ao sair).
	var lista := ListaPecas.new()
	var p := PecaCilindro.new()
	lista.adicionar(p)
	var sel := Selecao.new(lista)
	for i in 200:
		var m := Manipulador.new(sel)
		sel.selecionar(p)
		m.definir_modo(i % 2)
		sel.limpar()
		m.free()
	_confere(sel.peca() == null, "(preparo) seleção limpa no fim")
	lista.free()
