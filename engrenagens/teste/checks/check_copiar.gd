extends RefCounted
## Check da 1.6-2, sem janela: `AreaTransferencia` (copiar e colar) e `_copiar_ou_colar` de `principal.gd`.
## As teclas Ctrl+C e Ctrl+V e o foco nos campos são conferidos com janela virtual (`integracao_copiar.gd`).

const PRINCIPAL: GDScript = preload("res://scripts/principal.gd")

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	var lista := ListaPecas.new()
	var area := AreaTransferencia.new()
	var avisos: Array[int] = [0]
	lista.mudou.connect(func() -> void: avisos[0] += 1)

	# Nada copiado.
	_confere(not area.tem(), "começa vazia")
	_confere(area.colar(lista) == null and lista.quantidade() == 0 and avisos[0] == 0, "colar sem copiar não faz nada")
	_confere(not area.copiar(null), "copiar null devolve false")
	_confere(not area.tem(), "copiar null não guarda nada")

	# Copiar e colar um cilindro com tudo diferente do padrão.
	var a := PecaCilindro.new()
	a.position = Vector3(1.0, 0.5, -2.0)
	a.rotation = Vector3(0.0, 0.0, 0.7)
	a.definir_raio(0.3)
	a.definir_comprimento(0.8)
	a.definir_material("alumínio")
	a.definir_massa_manual(7.5)
	a.definir_massa_automatica(false)
	a.nome = "Roda"
	lista.adicionar(a)
	avisos[0] = 0
	_confere(area.copiar(a) and area.tem(), "copiar guarda")
	_confere(lista.quantidade() == 1 and avisos[0] == 0, "copiar não mexe na lista")

	var b: Peca = area.colar(lista)
	_confere(b != null and b != a, "colar devolve peça nova")
	if b == null:
		lista.free()
		return _erros
	_confere(b.id == 2 and lista.por_id(2) == b and lista.quantidade() == 2, "id novo 2 na lista (veio %d)" % b.id)
	_confere(avisos[0] == 1, "a lista avisa uma vez (%d)" % avisos[0])
	_confere(b.nome == "Roda (cópia)", "nome com cópia (%s)" % b.nome)
	_confere(b.name == "peca_2", "nó chamado peca_2 (%s)" % b.name)
	_confere(is_equal_approx(b.position.x, 1.1) and is_equal_approx(b.position.y, 0.5) and is_equal_approx(b.position.z, -2.0), "10 cm em +X (%s)" % b.position)
	_confere(absf(b.rotation.z - 0.7) < 1e-6, "mesmo giro")
	var cb: PecaCilindro = b as PecaCilindro
	_confere(cb != null and is_equal_approx(cb.raio, 0.3) and is_equal_approx(cb.comprimento, 0.8), "mesmo raio e comprimento")
	_confere(b.material == a.material and not b.massa_automatica and is_equal_approx(b.massa_manual, 7.5), "mesmo material e massa")
	_confere(is_equal_approx(a.position.x, 1.0) and a.nome == "Roda" and a.id == 1, "a original não mudou")

	# A cópia é independente: mudar a colada não mexe na original nem no que está guardado.
	b.nome = "Outra"
	b.position.x = 50.0
	var c: Peca = area.colar(lista)
	_confere(c != null and c.nome == "Roda (cópia)" and is_equal_approx(c.position.x, 1.1), "o guardado não é afetado pela colada")
	_confere(c != null and c.id == 3, "terceira peça, id 3")

	# O guardado é uma cópia: mudar ou excluir a original depois não muda o colar.
	a.position.x = 9.0
	a.nome = "Mudou"
	var d: Peca = area.colar(lista)
	_confere(d != null and d.nome == "Roda (cópia)" and is_equal_approx(d.position.x, 1.1), "mudar a original depois não muda o colar")
	lista.remover(1).free()
	var e: Peca = area.colar(lista)
	_confere(e != null and e.id == 5, "excluir a original: ainda cola, com id novo 5 (veio %d)" % (e.id if e != null else -1))

	# Copiar uma cópia não empilha o sufixo.
	area.copiar(e)
	var f: Peca = area.colar(lista)
	_confere(f != null and f.nome == "Roda (cópia)", "cópia da cópia: um só sufixo (%s)" % (f.nome if f != null else "null"))

	# Nome longo: cabe em TAMANHO_MAX_NOME.
	var longo := PecaCilindro.new()
	longo.nome = "x".repeat(Peca.TAMANHO_MAX_NOME)
	lista.adicionar(longo)
	area.copiar(longo)
	var g: Peca = area.colar(lista)
	_confere(g != null and g.nome.length() == Peca.TAMANHO_MAX_NOME and g.nome.ends_with(" (cópia)"), "nome de 80 letras: corta e cabe")
	_confere(AreaTransferencia.nome_da_copia("") == " (cópia)", "nome vazio vira só o sufixo")
	_confere(AreaTransferencia.nome_da_copia("A") == "A (cópia)", "nome curto")

	# Posição no limite: a peça fora do limite não entra e a lista não muda.
	var borda := PecaCilindro.new()
	borda.position = Vector3(Peca.LIMITE_POSICAO - 0.05, 0.0, 0.0)
	lista.adicionar(borda)
	area.copiar(borda)
	var antes: int = lista.quantidade()
	avisos[0] = 0
	_confere(area.colar(lista) == null and lista.quantidade() == antes and avisos[0] == 0, "fora do limite: não cola e a lista não muda")
	_confere(lista.proximo_id() == borda.id + 1, "e o id não é gasto à toa")

	# Lista nula.
	_confere(area.colar(null) == null, "lista nula: null")

	# Peça liberada depois de copiada: ainda cola.
	var h := PecaCilindro.new()
	lista.adicionar(h)
	area.copiar(h)
	lista.remover(h.id).free()
	_confere(area.colar(lista) != null, "peça copiada já liberada: o colar vale")

	# Pela cena principal (sem janela): `_copiar_ou_colar` seleciona a nova e termina o gesto.
	var lista2 := ListaPecas.new()
	var sel := Selecao.new(lista2)
	var man := Manipulador.new(sel)
	var painel := PainelPropriedades.new(sel, man)
	var cena: Node3D = PRINCIPAL.new()
	cena.pecas = lista2
	cena.selecao = sel
	cena.manipulador = man
	cena._copiar_ou_colar(false)
	_confere(lista2.quantidade() == 0, "cena: colar sem copiar não faz nada")
	cena._copiar_ou_colar(true)
	_confere(not cena.area_transferencia.tem(), "cena: copiar sem seleção não guarda")
	var p := PecaCilindro.new()
	p.position = Vector3(0.0, 0.15, 1.0)
	lista2.adicionar(p)
	sel.selecionar(p)
	cena._copiar_ou_colar(true)
	_confere(lista2.quantidade() == 1 and sel.peca() == p, "cena: copiar não muda lista nem seleção")
	var alvo := Vector3(0.2, 5.0, 1.0) # sobre a seta X
	_confere(man.iniciar_arrasto(alvo, Vector3.DOWN), "(preparo) o arrasto começa")
	cena._copiar_ou_colar(false)
	_confere(lista2.quantidade() == 2 and sel.peca() != null and sel.peca() != p and sel.id() == 2, "cena: a colada fica selecionada")
	_confere(not man.em_gesto(), "cena: o arrasto termina ao colar")

	cena.free()
	painel.free()
	man.free()
	lista2.free()
	lista.free()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)
