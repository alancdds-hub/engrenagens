extends RefCounted
## Check da 1.7-3, sem janela: `ComandoMudarPropriedade` e a junção de edições no `HistoricoComandos`.
## Confere: cada campo vai e volta (dados idênticos), material leva a cor, massa leva o modo manual, arrasto em vários
## movimentos vira um passo, o que separa passos (fechar_passo, outro campo, outra peça, desfazer, refazer), passo que
## volta ao começo some, recusas, comando depois de excluir e desfazer (nó novo) e o nome para a tela.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_campos()
	_arrasto()
	_separacoes()
	_volta_ao_comeco()
	_recusas()
	_no_novo()
	return _erros


func _confere(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)


func _lista_com(n: int) -> ListaPecas:
	var lista := ListaPecas.new()
	for i in n:
		var c := PecaCilindro.new()
		c.position = Vector3(float(i), 0.15, 0.0)
		lista.adicionar(c)
	return lista


## Muda a peça por `mudanca` (como a tela faz) e executa o comando.
func _editar(h: HistoricoComandos, lista: ListaPecas, p: Peca, campo: String, mudanca: Callable) -> bool:
	var antes: Dictionary = p.dados()
	mudanca.call()
	return h.executar(ComandoMudarPropriedade.new(lista, p, campo, antes))


func _mover(h: HistoricoComandos, lista: ListaPecas, p: Peca, x: float) -> bool:
	return _editar(h, lista, p, "posicao", func() -> void: p.position.x = x)


func _campos() -> void:
	var lista := _lista_com(1)
	var p: PecaCilindro = lista.por_id(1)
	var casos: Array = [
		["posicao", func() -> void: p.position = Vector3(1.0, 2.0, 3.0)],
		["rotacao", func() -> void: p.rotation.z = 0.5],
		["nome", func() -> void: p.nome = "Roda"],
		["material", func() -> void: p.definir_material("madeira pinus")],
		["massa", func() -> void: p.definir_massa_manual(2.5)],
		["raio", func() -> void: p.definir_raio(0.4)],
		["comprimento", func() -> void: p.definir_comprimento(0.7)],
	]
	for caso: Array in casos:
		var campo: String = caso[0]
		var h := HistoricoComandos.new()
		var antes: Dictionary = p.dados()
		_confere(_editar(h, lista, p, campo, caso[1]), campo + ": executa")
		var depois: Dictionary = p.dados()
		_confere(antes != depois, campo + ": mudou")
		_confere(h.desfazer() != null and p.dados() == antes, campo + ": desfazer volta igual")
		_confere(h.refazer() != null and p.dados() == depois, campo + ": refazer igual")
		h.desfazer()
	# Depois de desfazer o material e a massa, o resto da peça acompanha.
	var h2 := HistoricoComandos.new()
	var cor: Color = p.cor
	var massa: float = p.massa()
	_editar(h2, lista, p, "material", casos[3][1])
	h2.fechar_passo()
	_editar(h2, lista, p, "massa", casos[4][1])
	_confere(p.cor == Materiais.cor("madeira pinus") and p.massa() == 2.5, "cor e massa novas")
	h2.desfazer()
	_confere(p.massa_automatica, "desfazer massa volta ao modo automático")
	h2.desfazer()
	_confere(p.cor == cor and is_equal_approx(p.massa(), massa), "desfazer material volta cor e massa")
	# Só as chaves mudadas voltam: o que mudou fora do histórico fica.
	var h3 := HistoricoComandos.new()
	_mover(h3, lista, p, 5.0)
	p.nome = "Outro"
	h3.desfazer()
	_confere(p.position.x == 0.0 and p.nome == "Outro", "desfazer não mexe em outro campo")
	lista.free()


func _arrasto() -> void:
	var lista := _lista_com(1)
	var p: Peca = lista.por_id(1)
	var h := HistoricoComandos.new()
	var antes: Dictionary = p.dados()
	var avisos: Array[int] = [0]
	h.mudou.connect(func() -> void: avisos[0] += 1)
	for x: float in [0.5, 1.0, 1.5]:
		_confere(_mover(h, lista, p, x), "arrasto: executa")
	_confere(h.quantos_para_desfazer() == 1, "arrasto: um passo só (%d)" % h.quantos_para_desfazer())
	_confere(avisos[0] == 3, "arrasto: avisa a cada movimento")
	_confere(not _mover(h, lista, p, 1.5), "movimento sem mudança é recusado")
	var cmd: Comando = h.desfazer()
	_confere(cmd != null and cmd.nome == "mover Cilindro 1", "nome para a tela")
	_confere(p.dados() == antes, "arrasto: desfazer volta ao começo")
	h.refazer()
	_confere(p.position.x == 1.5, "arrasto: refazer vai ao fim")
	# Massa: ligar o manual e depois digitar juntam chaves diferentes no mesmo passo.
	h.limpar()
	var antes_massa: Dictionary = p.dados()
	_editar(h, lista, p, "massa", func() -> void: p.definir_massa_automatica(false))
	_editar(h, lista, p, "massa", func() -> void: p.definir_massa_manual(3.0))
	var depois_massa: Dictionary = p.dados()
	_confere(h.quantos_para_desfazer() == 1, "massa: um passo")
	h.desfazer()
	_confere(p.dados() == antes_massa, "massa: desfazer junto")
	h.refazer()
	_confere(p.dados() == depois_massa, "massa: refazer junto")
	lista.free()


func _separacoes() -> void:
	var lista := _lista_com(2)
	var a: Peca = lista.por_id(1)
	var b: Peca = lista.por_id(2)
	var h := HistoricoComandos.new()
	_mover(h, lista, a, 1.0)
	h.fechar_passo()
	_mover(h, lista, a, 2.0)
	_confere(h.quantos_para_desfazer() == 2, "fechar_passo separa")
	_editar(h, lista, a, "rotacao", func() -> void: a.rotation.z = 1.0)
	_confere(h.quantos_para_desfazer() == 3, "outro campo separa")
	_editar(h, lista, b, "rotacao", func() -> void: b.rotation.z = 1.0)
	_confere(h.quantos_para_desfazer() == 4, "outra peça separa")
	h.desfazer()
	_editar(h, lista, a, "rotacao", func() -> void: a.rotation.z = 2.0)
	_confere(h.quantos_para_desfazer() == 4 and not h.pode_refazer(), "depois de desfazer é passo novo")
	h.desfazer()
	h.refazer()
	_editar(h, lista, a, "rotacao", func() -> void: a.rotation.z = 3.0)
	_confere(h.quantos_para_desfazer() == 5, "depois de refazer é passo novo")
	h.fechar_passo()
	h.executar(ComandoExcluirPeca.new(lista, b))
	_mover(h, lista, a, 7.0)
	_confere(h.quantos_para_desfazer() == 7, "excluir no meio separa")
	lista.free()


func _volta_ao_comeco() -> void:
	var lista := _lista_com(1)
	var p: Peca = lista.por_id(1)
	var h := HistoricoComandos.new()
	_mover(h, lista, p, 1.0)
	h.fechar_passo()
	_mover(h, lista, p, 2.0)
	_mover(h, lista, p, 1.0)
	_confere(h.quantos_para_desfazer() == 1, "ir e voltar: o passo some")
	_mover(h, lista, p, 3.0)
	_confere(h.quantos_para_desfazer() == 2, "depois de sumir não junta no gesto anterior")
	h.desfazer()
	_confere(p.position.x == 1.0, "volta para 1")
	h.desfazer()
	_confere(p.position.x == 0.0, "volta para 0")
	lista.free()


func _recusas() -> void:
	var lista := _lista_com(2)
	var p: Peca = lista.por_id(1)
	var h := HistoricoComandos.new()
	var antes: Dictionary = p.dados()
	_confere(not h.executar(ComandoMudarPropriedade.new(lista, p, "posicao", antes)), "sem mudança")
	p.position.x = 4.0
	_confere(not h.executar(ComandoMudarPropriedade.new(null, p, "posicao", antes)), "lista nula")
	_confere(not h.executar(ComandoMudarPropriedade.new(lista, null, "posicao", antes)), "peça nula")
	_confere(not h.executar(ComandoMudarPropriedade.new(lista, p, "", antes)), "campo vazio")
	_confere(not h.executar(ComandoMudarPropriedade.new(lista, p, "posicao", {})), "antes vazio")
	_confere(not h.executar(ComandoMudarPropriedade.new(lista, p, "posicao", lista.por_id(2).dados())), "antes de outra peça")
	var solta := PecaCilindro.new()
	_confere(not h.executar(ComandoMudarPropriedade.new(lista, solta, "posicao", antes)), "peça solta")
	solta.free()
	_confere(h.quantos_para_desfazer() == 0 and p.position.x == 4.0, "recusas não entram nem mexem")
	# Antes inválido: o desfazer recusa sem mexer na peça.
	var ruim: Dictionary = antes.duplicate(true)
	ruim["material"] = "Queijo"
	_confere(h.executar(ComandoMudarPropriedade.new(lista, p, "posicao", ruim)), "antes ruim executa")
	_confere(h.desfazer() == null and p.position.x == 4.0 and p.material == antes["material"], "desfazer ruim não mexe")
	# Peça excluída fora do histórico.
	_mover(h, lista, p, 9.0)
	lista.remover(1)
	p.free()
	_confere(h.desfazer() == null, "peça que sumiu")
	lista.free()


func _no_novo() -> void:
	var lista := _lista_com(1)
	var h := HistoricoComandos.new()
	var p: Peca = lista.por_id(1)
	_mover(h, lista, p, 2.0)
	h.fechar_passo()
	h.executar(ComandoExcluirPeca.new(lista, p))
	h.desfazer()
	_confere(h.desfazer() != null and lista.por_id(1).position.x == 0.0, "desfaz a mudança no nó novo")
	_confere(h.refazer() != null and lista.por_id(1).position.x == 2.0, "refaz a mudança no nó novo")
	lista.free()
