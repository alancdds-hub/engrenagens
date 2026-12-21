extends RefCounted
## Check da 1.7-4, sem janela: `LigacaoHistorico` com o painel de verdade (fora da árvore). Cada campo confirmado vira
## um passo, um gesto vira um passo, colar e excluir entram, e desfazer tudo volta ao começo.

var _erros: Array = []
var _lista: ListaPecas
var _selecao: Selecao
var _painel: PainelPropriedades
var _lig: LigacaoHistorico
var _h: HistoricoComandos


func rodar() -> Array:
	_erros = []
	_lista = ListaPecas.new()
	var p := PecaCilindro.new()
	p.position = Vector3(1.0, 0.15, 0.5)
	_lista.adicionar(p)
	var outra := PecaCilindro.new()
	_lista.adicionar(outra)
	_selecao = Selecao.new(_lista)
	_lig = LigacaoHistorico.new(_lista, _selecao)
	_painel = PainelPropriedades.new(_selecao)
	_lig.ligar_painel(_painel)
	_h = _lig.historico
	_selecao.selecionar(p)
	_painel.atualizar()
	_campos(p)
	_gestos(p)
	_criar_e_excluir(p, outra)
	_painel.free()
	_lista.free()
	return _erros


func _confere(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)


func _campos(p: Peca) -> void:
	var estados: Array = [p.dados()]
	var pos: CamposPosicao = _painel.campos_posicao()
	var mat: CamposMaterial = _painel.campos_material()
	var edicoes: Array = [
		["nome", func() -> void: _painel.campo_nome().digitar("Rolo")],
		["posição X", func() -> void: pos.campo_eixo(0).digitar("2 m")],
		["posição X de novo", func() -> void: pos.campo_eixo(0).digitar("3 m")],
		["posição Y", func() -> void: pos.campo_eixo(1).digitar("1 m")],
		["posição Z", func() -> void: pos.campo_eixo(2).digitar("-1 m")],
		["giro", func() -> void: pos.campo_giro().digitar("45")],
		["raio", func() -> void: _painel.campos_cilindro().campo_raio().digitar("20 cm")],
		["comprimento", func() -> void: _painel.campos_cilindro().campo_comprimento().digitar("0,5 m")],
		["material", func() -> void: mat.escolher("latão")],
		["massa", func() -> void: mat.campo_massa().digitar("2,5 kg")],
		["massa automática", func() -> void: mat.caixa_automatica().button_pressed = true],
	]
	for e: Array in edicoes:
		(e[1] as Callable).call()
		estados.append(p.dados())
		_confere(_h.quantos_para_desfazer() == estados.size() - 1, "um passo para: " + String(e[0]))
		_confere(estados[-1] != estados[-2], "(preparo) mudou: " + String(e[0]))
	for i in range(estados.size() - 2, -1, -1):
		var c: Comando = _h.desfazer()
		_confere(c != null and p.dados() == estados[i], "desfazer volta ao estado %d" % i)
		if i == 9:
			_confere(c != null and c.nome.contains("massa"), "o último passo se chama massa (%s)" % ("" if c == null else c.nome))
	for i in range(1, estados.size()):
		_h.refazer()
		_confere(p.dados() == estados[i], "refazer chega ao estado %d" % i)
	# Recusa e valor igual não criam passo nem apagam o refazer.
	_h.desfazer()
	var n: int = _h.quantos_para_desfazer()
	pos.campo_eixo(0).digitar("banana")
	_painel.campos_cilindro().campo_raio().digitar("50 m")
	mat.escolher(p.material)
	_confere(_h.quantos_para_desfazer() == n and _h.pode_refazer(), "recusa e igual não entram")
	# Depois de desfazer, a foto é a do estado de agora: o próximo passo volta a ele.
	var antes: Dictionary = p.dados()
	pos.campo_eixo(1).digitar("4 m")
	_h.desfazer()
	_confere(p.dados() == antes, "foto refeita depois de desfazer")
	_h.limpar()


func _mover(p: Peca, x: float) -> void:
	p.position.x = x
	_lig.registrar("posicao")


func _gestos(p: Peca) -> void:
	var x0: float = p.position.x
	_lig.comecar_gesto()
	_mover(p, x0 + 0.1)
	_mover(p, x0 + 0.2)
	_lig.registrar("posicao") # movimento sem mudança
	_lig.comecar_gesto()
	_mover(p, x0 + 0.5)
	_confere(_h.quantos_para_desfazer() == 2, "dois arrastos, dois passos (%d)" % _h.quantos_para_desfazer())
	_painel.campos_posicao().campo_eixo(0).digitar("7 m")
	_confere(_h.quantos_para_desfazer() == 3, "campo depois do arrasto é outro passo")
	_mover(p, 8.0)
	_confere(_h.quantos_para_desfazer() == 4, "arrasto depois do campo não se junta a ele")
	for i in 4:
		_h.desfazer()
	_confere(absf(p.position.x - x0) < 1.0e-6, "desfazer os gestos volta ao começo")
	_h.limpar()


func _criar_e_excluir(p: Peca, outra: Peca) -> void:
	# Trocar a seleção troca a foto e separa os passos.
	_lig.comecar_gesto()
	_mover(p, 2.0)
	_selecao.selecionar(outra)
	_mover(outra, 3.0)
	_selecao.selecionar(p)
	_mover(p, 2.5)
	_confere(_h.quantos_para_desfazer() == 3, "trocar a seleção separa os passos (%d)" % _h.quantos_para_desfazer())
	_h.limpar()
	var area := AreaTransferencia.new()
	area.copiar(p)
	var nova: Peca = area.colar(_lista)
	_confere(_lig.registrar_criada(nova) and _h.quantos_para_desfazer() == 1, "colar entra no histórico")
	var id: int = p.id
	var d: Dictionary = p.dados()
	_confere(_lig.excluir(p), "excluir entra no histórico")
	_confere(_selecao.peca() == null and _lista.quantidade() == 2, "excluída e sem seleção")
	_h.desfazer()
	var voltou: Peca = _lista.por_id(id)
	_confere(voltou != null and voltou.dados() == d and _lista.todas()[0] == voltou, "desfazer a exclusão: mesmos dados e lugar")
	_h.desfazer()
	_confere(_lista.quantidade() == 2, "desfazer o colar tira a cópia")
