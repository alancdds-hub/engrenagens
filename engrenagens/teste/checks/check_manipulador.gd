extends RefCounted
## Check da 1.4b-1 e 1.4b-3, sem janela: setas dos eixos (modo mover) e anel de giro em Z (modo girar) na peça selecionada (`Manipulador`).
## Confere: tamanho da seta (respostas de caderno), direção e forma de cada seta, cores, sem luz nem sombra nem
## teste de profundidade, aparece só com peça selecionada no modo mover (o anel, no modo girar), segue a peça (posição, tamanho,
## `Manipulacao.mover_por_eixo`), não gira com a peça, modo (sinal só quando muda, valor inválido), e que as setas
## não são peça: não entram na lista nem na contagem, não têm contorno e o raio da seleção passa por elas.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_numeros()
	_forma()
	_anel()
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
	_confere(m.get_child_count() == 4, "tem 3 setas e o anel (%d filhos)" % m.get_child_count())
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


func _anel() -> void:
	var m := Manipulador.new(null)
	var anel: MeshInstance3D = m.get_node_or_null("anel_z") as MeshInstance3D
	_confere(anel != null, "existe anel_z")
	if anel == null:
		m.free()
		return
	var toro := anel.mesh as TorusMesh
	_confere(toro != null, "anel_z é um toro")
	if toro != null:
		_confere(_perto(toro.inner_radius, 0.97) and _perto(toro.outer_radius, 1.03), "toro de raio interno 0,97 e externo 1,03 (%s e %s)" % [str(toro.inner_radius), str(toro.outer_radius)])
	var mat := anel.material_override as StandardMaterial3D
	_confere(mat != null, "anel tem material próprio")
	if mat != null:
		_confere(mat.albedo_color == Manipulador.COR_ANEL, "anel com COR_ANEL")
		_confere(Manipulador.COR_ANEL != Manipulador.COR_Z and Manipulador.COR_ANEL != PecaCilindro.COR_DESTAQUE, "COR_ANEL é diferente do azul de Z e do amarelo do destaque")
		_confere(mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED, "anel sem luz")
		_confere(mat.no_depth_test, "anel sem teste de profundidade")
	_confere(anel.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "anel sem sombra")
	_confere(_perto_v(anel.transform.basis * Vector3.UP, Vector3(0.0, 0.0, 1.0)), "plano do anel com normal +Z (anel no plano XY, gira em Z) (%s)" % [anel.transform.basis * Vector3.UP])
	_confere(_perto_v(anel.position, Vector3.ZERO) and _perto_v(anel.scale, Vector3.ONE), "anel no centro do manipulador e sem escala própria")
	_confere(anel.get_parent() == m and not anel.top_level, "anel é filho do manipulador e não solto dele (por isso acompanha a peça na cena)")
	_confere(not anel.visible and not m.anel_visivel(), "manipulador sem seleção nasce com o anel escondido")
	m.free()

	# Com peça: aparece só no modo girar, no centro da peça, com a mesma escala das setas, e acompanha a peça.
	var d: Dictionary = _montar()
	var p: PecaCilindro = d["peca"]
	var sel: Selecao = d["selecao"]
	var m2: Manipulador = d["manip"]
	var anel2: MeshInstance3D = m2.get_node("anel_z") as MeshInstance3D
	sel.selecionar(p)
	_confere(not anel2.visible and not m2.anel_visivel(), "modo mover: anel escondido")
	m2.definir_modo(Manipulador.Modo.GIRAR)
	_confere(anel2.visible and m2.anel_visivel(), "modo girar com peça: anel visível")
	for nome in ["seta_x", "seta_y", "seta_z"]:
		_confere(not (m2.get_node(nome) as Node3D).visible, "modo girar: %s escondida" % nome)
	var comprimento: float = Manipulador.comprimento_para(p.raio_de_enquadre())
	_confere(_perto(m2.scale.x, comprimento) and _perto(m2.scale.y, comprimento) and _perto(m2.scale.z, comprimento), "anel com a mesma escala das setas (%s)" % [m2.scale])
	var no_mundo: Transform3D = m2.transform * anel2.transform
	_confere(_perto_v(no_mundo.origin, p.centro_no_mundo()), "anel no centro da peça (%s)" % [no_mundo.origin])
	_confere(_perto_v(no_mundo.basis * Vector3.UP, Vector3(0.0, 0.0, comprimento), 1.0e-5), "normal do anel no mundo = +Z com o tamanho da seta")
	_confere(_perto(no_mundo.basis.x.length(), comprimento, 1.0e-5), "raio do anel no mundo = comprimento da seta")
	# Acompanha a peça quando ela anda e cresce.
	p.position = Manipulacao.mover_por_eixo(p.position, Manipulacao.EIXO_X, 0.25, 0.01)
	p.position = Manipulacao.mover_por_eixo(p.position, Manipulacao.EIXO_Z, -0.40, 0.01)
	m2.atualizar()
	no_mundo = m2.transform * anel2.transform
	_confere(_perto_v(no_mundo.origin, p.centro_no_mundo()), "peça andou: o anel acompanha (%s)" % [no_mundo.origin])
	p.definir_raio(0.5)
	m2.atualizar()
	no_mundo = m2.transform * anel2.transform
	_confere(_perto(no_mundo.basis.x.length(), Manipulador.comprimento_para(p.raio_de_enquadre()), 1.0e-5), "peça cresceu: o anel cresce junto")
	# Peça girada não gira o anel: ele fica no plano XY do mundo.
	p.rotation = Vector3(0.3, 0.0, 0.5)
	m2.atualizar()
	_confere(m2.rotation == Vector3.ZERO, "peça girada: o anel não gira com ela")
	# O anel não pega clique (1.4b-4): nenhum raio acha eixo nem começa arrasto no modo girar.
	var c: Vector3 = p.centro_no_mundo()
	var r: float = m2.scale.x
	for ponto in [c + Vector3(r, 0.0, 0.0), c + Vector3(0.0, r, 0.0), c + Vector3(-r, 0.0, 0.0)]:
		_confere(m2.eixo_no_raio(ponto + Vector3(0.0, 0.0, 3.0), Vector3(0.0, 0.0, -1.0)) == -1, "anel não pega clique (eixo_no_raio) em %s" % [ponto])
		_confere(not m2.iniciar_arrasto(ponto + Vector3(0.0, 0.0, 3.0), Vector3(0.0, 0.0, -1.0)) and not m2.arrastando, "anel não começa arrasto em %s" % [ponto])
	# Eixos X e Y não giram (peça de transmissão); só Z.
	_confere(Manipulacao.pode_girar("cilindro", Manipulacao.EIXO_Z), "cilindro pode girar em Z")
	_confere(not Manipulacao.pode_girar("cilindro", Manipulacao.EIXO_X) and not Manipulacao.pode_girar("cilindro", Manipulacao.EIXO_Y), "cilindro não gira em X nem em Y")
	# Voltar ao modo mover esconde o anel.
	m2.definir_modo(Manipulador.Modo.MOVER)
	_confere(not anel2.visible and not m2.anel_visivel(), "voltar ao modo mover esconde o anel")
	_liberar(d)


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
	_confere(m.setas_visiveis() and not m.anel_visivel(), "modo mover: setas sim, anel não")
	m.definir_modo(Manipulador.Modo.GIRAR)
	_confere(m.visible and m.anel_visivel() and not m.setas_visiveis(), "modo girar com peça selecionada: anel sim, setas não")
	sel.limpar()
	_confere(not m.visible and not m.anel_visivel() and not m.setas_visiveis(), "sem seleção e no modo girar: tudo escondido")
	sel.selecionar(p)
	_confere(m.visible and m.anel_visivel() and not m.setas_visiveis(), "peça selecionada no modo girar: anel sim, setas não")
	m.definir_modo(Manipulador.Modo.MOVER)
	_confere(m.visible and m.setas_visiveis() and not m.anel_visivel(), "voltar ao modo mover mostra as setas e esconde o anel")
	sel.limpar()
	_confere(not m.visible and not m.setas_visiveis() and not m.anel_visivel(), "desmarcar esconde tudo")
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
	_confere(nos == 1 + 3 + 6 + 1 and amarelos == 0, "setas e anel sem contorno nem cor de destaque (%d nós, %d amarelos)" % [nos, amarelos])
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
	# Peça sem tipo (base): `pode_girar` recusa, então nem no modo girar o anel aparece.
	m2.definir_modo(Manipulador.Modo.GIRAR)
	_confere(not m2.anel_visivel() and not m2.visible, "peça sem tipo no modo girar: sem anel")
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
