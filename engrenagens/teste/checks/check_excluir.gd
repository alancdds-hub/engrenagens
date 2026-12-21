extends RefCounted
## Check da 1.6-1, sem janela: `excluir_selecionada` de `principal.gd` (chamada no script solto, sem montar a cena).
## A tecla Delete e o foco nos campos são conferidos com janela virtual (`integracao_excluir.gd`).

const PRINCIPAL: GDScript = preload("res://scripts/principal.gd")

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var man := Manipulador.new(sel)
	var painel := PainelPropriedades.new(sel, man)
	var cena: Node3D = PRINCIPAL.new()
	cena.pecas = lista
	cena.selecao = sel
	cena.manipulador = man
	var avisos: Array[int] = [0]
	lista.mudou.connect(func() -> void: avisos[0] += 1)

	cena.excluir_selecionada()
	_confere(avisos[0] == 0, "lista vazia: excluir não faz nada")

	var p: Array[PecaCilindro] = []
	for i in 3:
		var nova := PecaCilindro.new()
		nova.position = Vector3(0.0, 0.15, float(i))
		lista.adicionar(nova)
		p.append(nova)
	avisos[0] = 0
	cena.excluir_selecionada()
	_confere(lista.quantidade() == 3 and avisos[0] == 0, "sem seleção: nada sai")

	# Excluir a do meio, no meio de um arrasto da seta X.
	sel.selecionar(p[1])
	var alvo := Vector3(0.2, 5.0, 1.0) # 20 cm do centro, sobre a seta X
	_confere(man.iniciar_arrasto(alvo, Vector3.DOWN), "(preparo) o arrasto começa")
	cena.excluir_selecionada()
	_confere(not man.em_gesto(), "o arrasto termina")
	_confere(lista.quantidade() == 2 and lista.por_id(2) == null, "saiu a peça 2")
	_confere(lista.todas().size() == 2 and lista.todas()[0] == p[0] and lista.todas()[1] == p[2], "ficaram a 1 e a 3, na ordem")
	_confere(not is_instance_valid(p[1]), "a peça foi liberada")
	_confere(sel.peca() == null and sel.id() == 0, "a seleção se limpa")
	_confere(not man.visible and not painel.visible, "setas e painel somem")
	_confere(avisos[0] == 1, "a lista avisa uma vez (%d)" % avisos[0])
	cena.excluir_selecionada()
	_confere(lista.quantidade() == 2 and avisos[0] == 1, "excluir de novo, já sem seleção, não faz nada")

	# Excluir no meio de um giro.
	sel.selecionar(p[0])
	man.definir_modo(Manipulador.Modo.GIRAR)
	var no_anel := Vector3(Manipulador.comprimento_para(p[0].raio_de_enquadre()), 0.15, 5.0)
	_confere(man.iniciar_giro(no_anel, Vector3.FORWARD), "(preparo) o giro começa")
	cena.excluir_selecionada()
	_confere(not man.em_gesto() and lista.quantidade() == 1, "o giro termina e a peça sai")

	# O id não volta; a última peça também sai.
	var outra := PecaCilindro.new()
	lista.adicionar(outra)
	_confere(outra.id == 4, "id novo é 4 (veio %d)" % outra.id)
	for alvo_final: Peca in lista.todas():
		sel.selecionar(alvo_final)
		cena.excluir_selecionada()
	_confere(lista.quantidade() == 0 and lista.proximo_id() == 5, "lista vazia e próximo id 5")
	_confere((lista.dados()["pecas"] as Array).is_empty(), "os dados não guardam peça excluída")

	cena.free()
	painel.free()
	man.free()
	lista.free()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)
