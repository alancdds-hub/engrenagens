extends RefCounted
## Check da 2.1-1: a peça eixo (`PecaEixo`). Contas de caderno: aço (7850 kg/m³), raio 12,5 mm, 50 cm:
## volume = π × 0,0125² × 0,5 = 2,45437e-4 m³; massa = 1,92668 kg.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_nova_e_massa()
	_medidas_e_selecao()
	_salvar_e_abrir()
	_copiar_e_desfazer()
	return _erros


func _nova_e_massa() -> void:
	var p: Peca = ListaPecas.criar_por_tipo("eixo")
	_confere(p is PecaEixo and p is PecaCilindro, "criar_por_tipo(\"eixo\") dá um eixo")
	if p == null:
		return
	var e: PecaCilindro = p as PecaCilindro
	_confere(e.tipo == "eixo" and e.id == 0, "tipo e id de eixo novo")
	_confere(ListaPecas.tipos().has("eixo") and ListaPecas.tipos().has("cilindro"), "tipos() com eixo e cilindro")
	_confere(e.raio == 0.0125 and e.comprimento == 0.50 and e.material == "aço", "medidas e material iniciais")
	_perto(e.volume(), 2.45437e-4, "volume")
	_perto(e.massa(), 1.92668, "massa de aço")
	var malha: CylinderMesh = e.malha.mesh as CylinderMesh
	_confere(absf(malha.top_radius - 0.0125) < 1e-6 and absf(malha.bottom_radius - 0.0125) < 1e-6 and absf(malha.height - 0.50) < 1e-6, "desenho com as medidas do eixo")
	_confere(e.get_child_count() == 1, "uma malha só")
	_confere(e.definir_material("alumínio"), "troca material")
	_perto(e.massa(), 0.662680, "massa de alumínio")
	var lista := ListaPecas.new()
	lista.adicionar(e)
	_confere(e.nome == "Eixo 1", "nome padrão: %s" % e.nome)
	lista.free()


func _medidas_e_selecao() -> void:
	var e := PecaEixo.new()
	_perto(e.distancia_do_raio(Vector3(0, 0, 5), Vector3(0, 0, -1)), 4.75, "raio pela ponta")
	_perto(e.distancia_do_raio(Vector3(0.5, 0, 0.2), Vector3(-1, 0, 0)), 0.4875, "raio pelo lado")
	_confere(e.distancia_do_raio(Vector3(0.5, 0.02, 0), Vector3(-1, 0, 0)) < 0.0, "raio que passa a 2 cm não toca")
	_confere(e.definir_comprimento(2.0) and e.definir_raio(0.02), "aceita medidas novas")
	_perto(e.massa(), 7850.0 * PI * 0.02 * 0.02 * 2.0, "massa segue as medidas")
	_confere(not e.definir_raio(0.0009) and not e.definir_comprimento(10.001) and not e.definir_raio(NAN), "recusa medidas fora dos limites")
	_confere(e.raio == 0.02 and e.comprimento == 2.0, "recusa não muda nada")
	_confere(Manipulacao.pode_girar("eixo", Manipulacao.EIXO_Z) and not Manipulacao.pode_girar("eixo", Manipulacao.EIXO_X), "gira só em Z")
	e.free()


func _salvar_e_abrir() -> void:
	var lista := ListaPecas.new()
	var e := PecaEixo.new()
	e.position = Vector3(1.0, 0.5, -2.0)
	e.rotation.z = 0.7
	e.definir_raio(0.02)
	e.definir_comprimento(1.2)
	e.definir_material("latão")
	e.definir_massa_manual(3.5)
	lista.adicionar(e)
	lista.adicionar(PecaCilindro.new())
	var texto: String = FormatoProjeto.para_texto(lista)
	var outra := ListaPecas.new()
	var erro: String = FormatoProjeto.carregar(texto, outra)
	_confere(erro == "", "abre o que salvou: %s" % erro)
	var lido: PecaEixo = outra.por_id(1) as PecaEixo
	_confere(lido != null, "volta como eixo")
	if lido != null:
		_confere(lido.dados() == e.dados(), "dados iguais depois de abrir")
		_confere(lido.raio == 0.02 and lido.comprimento == 1.2 and lido.massa() == 3.5, "medidas e massa voltam")
	_confere(not (outra.por_id(2) is PecaEixo), "o cilindro continua cilindro")
	_confere(FormatoProjeto.para_texto(outra) == texto, "salvar de novo dá o mesmo texto")
	var errado: PecaCilindro = PecaCilindro.new()
	_confere(e.validar(errado.dados()) != "", "eixo recusa dados de cilindro")
	errado.free()
	lista.free()
	outra.free()


func _copiar_e_desfazer() -> void:
	var lista := ListaPecas.new()
	var hist := HistoricoComandos.new()
	var e := PecaEixo.new()
	_confere(hist.executar(ComandoCriarPeca.new(lista, e)), "criar pelo histórico")
	var area := AreaTransferencia.new()
	_confere(area.copiar(lista.por_id(1)), "copia")
	var c: PecaEixo = area.colar(lista) as PecaEixo
	_confere(c != null and c.raio == 0.0125 and c.comprimento == 0.50 and c.id == 2, "colar dá outro eixo igual")

	var antes: Dictionary = lista.por_id(1).dados()
	(lista.por_id(1) as PecaEixo).definir_comprimento(0.8)
	hist.executar(ComandoMudarPropriedade.new(lista, lista.por_id(1), "comprimento", antes))
	hist.fechar_passo()
	hist.desfazer()
	_confere((lista.por_id(1) as PecaEixo).comprimento == 0.50, "desfaz o comprimento")
	hist.refazer()
	_confere((lista.por_id(1) as PecaEixo).comprimento == 0.8, "refaz o comprimento")

	var foto: Dictionary = lista.por_id(1).dados()
	hist.executar(ComandoExcluirPeca.new(lista, lista.por_id(1)))
	_confere(lista.por_id(1) == null, "exclui")
	hist.desfazer()
	var volta: PecaEixo = lista.por_id(1) as PecaEixo
	_confere(volta != null and volta.dados() == foto, "desfazer a exclusão devolve o eixo")
	lista.free()


func _perto(v: float, esperado: float, o_que: String) -> void:
	_confere(absf(v - esperado) <= absf(esperado) * 0.001, "%s: %f (esperado %f)" % [o_que, v, esperado])


func _confere(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)
