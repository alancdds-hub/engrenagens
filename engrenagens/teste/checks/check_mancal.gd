extends RefCounted
## Check da 2.1-4, sem janela: peça mancal, regra do encaixe e o desfazer junto (`HistoricoComandos.anexar`).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_peca()
	_encaixe()
	_dois_mancais()
	_desalinhar()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


## Lista com um mancal (id 1) em (1; 0,5; 0,2) e um eixo (id 2, 50 cm) no lugar pedido, relativo ao mancal.
func _montar(desvio: Vector3) -> ListaPecas:
	var l := ListaPecas.new()
	var m := PecaMancal.new()
	m.position = Vector3(1.0, 0.5, 0.2)
	l.adicionar(m)
	var e := PecaEixo.new()
	e.position = m.position + desvio
	l.adicionar(e)
	return l


func _peca() -> void:
	var l := _montar(Vector3(1.0, 0.0, 0.0))
	var m := l.por_id(1) as PecaMancal
	_confere(m != null and m.nome == "Mancal 1" and "mancal" in ListaPecas.tipos(), "nome e tipo")
	var nova: Peca = ListaPecas.criar_por_tipo("mancal")
	_confere(nova is PecaMancal, "criar por tipo")
	nova.free()
	# (0,08 × 0,08 − π × 0,0125²) × 0,04 = 0,000236365 m³
	_confere(absf(m.volume() - 0.000236365) < 1.0e-8, "volume %.9f" % m.volume())
	m.definir_material("latão")
	m.definir_massa_manual(3.0)
	var copia := ListaPecas.new()
	_confere(copia.carregar(l.dados()) == "" and copia.dados() == l.dados(), "salvar e abrir")
	_confere(copia.por_id(1).massa() == 3.0 and copia.por_id(1).material == "latão", "material e massa voltam")
	var frente := Vector3(1.03, 0.5, 2.0)
	_confere(absf(m.distancia_do_raio(frente, Vector3.FORWARD) - 1.78) < 1.0e-5, "clique na face da frente")
	_confere(m.distancia_do_raio(frente + Vector3(0.02, 0.0, 0.0), Vector3.FORWARD) < 0.0, "raio ao lado não toca")
	_confere(m.distancia_do_raio(frente, Vector3.BACK) < 0.0, "peça atrás do raio não toca")
	m.definir_destacada(true)
	_confere(m.contorno != null, "contorno ligado")
	m.definir_destacada(false)
	_confere(m.contorno == null and m.get_child_count() == 1, "contorno desligado")
	copia.free()
	l.free()


func _encaixe() -> void:
	# [desvio do eixo, prende?, texto]
	var casos: Array = [
		[Vector3(0.02, 0.0, 0.1), true, "2 cm de lado"],
		[Vector3(0.0, -0.03, 0.0), true, "no limite de 3 cm"],
		[Vector3(0.0, 0.031, 0.0), false, "3,1 cm"],
		[Vector3(0.022, 0.022, 0.0), false, "3,1 cm na diagonal"],
		[Vector3(0.01, 0.0, -0.25), true, "mancal na ponta do eixo"],
		[Vector3(0.01, 0.0, 0.26), false, "mancal além da ponta"],
	]
	for c: Array in casos:
		var l := _montar(c[0])
		var e := l.por_id(2) as PecaEixo
		var z: float = e.position.z
		var antes: Vector3 = e.position
		EncaixeMancal.encaixar(l, e)
		if c[1]:
			_confere(e.preso_a == 1 and e.position.distance_to(Vector3(1.0, 0.5, z)) < 1.0e-5 and e.position.z == z, "%s: alinha, prende e não anda em Z" % c[2])
		else:
			_confere(e.preso_a == 0 and e.position == antes, "%s: fica solto e parado" % c[2])
		l.free()
	var l := _montar(Vector3(0.01, 0.0, 0.0))
	var e := l.por_id(2) as PecaEixo
	e.rotation.z = 1.2
	EncaixeMancal.encaixar(l, e)
	_confere(e.preso_a == 1, "giro em Z não atrapalha")
	e.position.x += 0.2
	EncaixeMancal.encaixar(l, e)
	_confere(e.preso_a == 0, "arrastar para longe solta")
	e.position.x -= 0.2
	e.rotation = Vector3(0.0, 0.5, 0.0)
	EncaixeMancal.encaixar(l, e)
	_confere(e.preso_a == 0, "eixo torto não encaixa")
	l.free()


func _dois_mancais() -> void:
	var l := _montar(Vector3(0.02, 0.0, 0.0))
	var perto := PecaMancal.new()
	perto.position = l.por_id(2).position + Vector3(0.005, 0.0, 0.1)
	l.adicionar(perto)
	var e := l.por_id(2) as PecaEixo
	_confere(EncaixeMancal.mancal_para(l, e) == perto.id, "o mais perto ganha")
	var outro := PecaEixo.new()
	outro.position = perto.position
	l.adicionar(outro)
	EncaixeMancal.encaixar(l, outro)
	_confere(outro.preso_a == perto.id and EncaixeMancal.mancal_para(l, e) == 1, "furo ocupado não recebe outro")
	l.remover(outro.id).free()
	# Dois mancais no mesmo alinhamento: fica no que já está.
	perto.position = l.por_id(1).position + Vector3(0.0, 0.0, 0.1)
	for atual: int in [1, perto.id]:
		e.preso_a = atual
		_confere(EncaixeMancal.mancal_para(l, e) == atual, "empate fica no mancal %d" % atual)
	l.free()


func _desalinhar() -> void:
	var l := _montar(Vector3(0.0, 0.0, 0.1))
	var e := l.por_id(2) as PecaEixo
	var m: Peca = l.por_id(1)
	LigacaoPecas.ligar(l, 2, 1)
	var h := HistoricoComandos.new()
	_confere(not h.anexar(ComandoLigarPeca.new(l, e, 0)) and e.preso_a == 1, "sem passo anterior não anexa")
	_confere(EncaixeMancal.desalinhados(l).is_empty(), "alinhado continua preso")
	e.definir_comprimento(0.1)
	_confere(EncaixeMancal.desalinhados(l).size() == 1, "eixo encurtado sai do mancal")
	e.definir_comprimento(0.5)
	var antes: Dictionary = m.dados()
	m.position.x += 0.01
	h.executar(ComandoMudarPropriedade.new(l, m, "posicao", antes))
	var soltos := EncaixeMancal.desalinhados(l)
	_confere(soltos.size() == 1, "mancal movido 1 cm solta o eixo")
	_confere(h.anexar(ComandoLigarPeca.new(l, e, 0)) and e.preso_a == 0 and h.quantos_para_desfazer() == 1, "um passo só")
	_confere(h.desfazer() != null and e.preso_a == 1 and m.position.x == 1.0, "desfazer volta o mancal e a ligação")
	var c: Comando = h.refazer()
	_confere(c != null and c.nome.begins_with("mover") and e.preso_a == 0 and m.position.x > 1.0, "refazer faz os dois")
	l.free()
