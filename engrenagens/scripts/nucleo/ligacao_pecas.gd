class_name LigacaoPecas
extends RefCounted
## Ligação entre peças (parte 2.1-3). Cada peça pode estar presa a UMA outra (`Peca.preso_a` = id dela; 0 = solta) e
## várias podem estar presas na mesma: o conjunto é uma árvore, sem ciclo. É só o dado: não move nem alinha peças.
## Na `ListaPecas`, `preso_a` é sempre 0 ou o id de uma peça que está lá (quem sai da lista solta as presas nela).
## Para mudar com desfazer, usar `ComandoLigarPeca`. Mudar a ligação não emite `ListaPecas.mudou`. Sem Node.


## Por que a peça `id` não pode ficar presa na peça `alvo`; "" se pode. `alvo` 0 = soltar.
static func problema(lista: ListaPecas, id: int, alvo: int) -> String:
	if lista == null or lista.por_id(id) == null:
		return "a peça não está na lista"
	if alvo == 0:
		return ""
	if alvo == id:
		return "não dá para prender uma peça nela mesma"
	var atual: Peca = lista.por_id(alvo)
	if atual == null:
		return "a peça de destino não existe"
	# Sobe a cadeia a partir do destino: se passar por `id`, a ligação fecharia um ciclo.
	var vistas: Dictionary = {}
	while atual != null and not vistas.has(atual.id):
		if atual.id == id:
			return "a ligação fecharia um ciclo"
		vistas[atual.id] = true
		atual = lista.por_id(atual.preso_a)
	return ""


## Prende a peça `id` na peça `alvo` (0 = solta). Devolve false, sem mudar nada, se `problema` recusar.
static func ligar(lista: ListaPecas, id: int, alvo: int) -> bool:
	if problema(lista, id, alvo) != "":
		return false
	lista.por_id(id).preso_a = alvo
	return true


## Ids das peças presas diretamente na peça `id`, na ordem da lista.
static func presas_em(lista: ListaPecas, id: int) -> Array[int]:
	var ids: Array[int] = []
	if lista == null or id <= 0:
		return ids
	for p in lista.todas():
		if p.preso_a == id:
			ids.append(p.id)
	return ids


## Confere o conjunto inteiro (projeto sendo aberto). `presos`: id de cada peça -> o `preso_a` dela.
## Devolve "" ou o problema: destino que não existe ou ciclo.
static func conferir(presos: Dictionary) -> String:
	var certas: Dictionary = {} # ids cuja cadeia já se sabe que termina numa peça solta
	for id: int in presos:
		var caminho: Dictionary = {}
		var atual: int = id
		while atual != 0 and not certas.has(atual):
			if caminho.has(atual):
				return "as ligações formam um ciclo (passa pela peça de id %d)" % atual
			caminho[atual] = true
			var alvo: int = presos[atual]
			if alvo != 0 and not presos.has(alvo):
				return "a peça de id %d está presa a uma que não existe (id %d)" % [atual, alvo]
			atual = alvo
		certas.merge(caminho)
	return ""
