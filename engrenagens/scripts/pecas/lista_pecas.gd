class_name ListaPecas
extends Node3D
## Lista das peças na cena (parte 1.1). As peças são filhas deste nó.
## Dá o id de cada peça (1, 2, 3...; um id nunca é reaproveitado), acha peça por id e cria peça
## pelo nome do tipo (`criar_por_tipo`, nunca por índice). `dados`/`carregar` salvam e leem a lista inteira:
## `carregar` confere tudo antes de trocar e, se algo estiver errado, deixa a lista como estava.
## Ligações (2.1-3): `Peca.preso_a` de toda peça da lista é 0 ou o id de outra peça dela, sem ciclo.

## Emitido quando entra ou sai peça, ou a lista é trocada por `carregar`.
signal mudou

var _proximo_id: int = 1
var _por_id: Dictionary = {} # int -> Peca


## Cria uma peça nova (sem id, fora da cena) pelo nome do tipo; null se o tipo não existe.
## Tipo novo = uma linha a mais aqui.
static func criar_por_tipo(nome_do_tipo: String) -> Peca:
	match nome_do_tipo:
		PecaCilindro.TIPO:
			return PecaCilindro.new()
		PecaEixo.TIPO_EIXO:
			return PecaEixo.new()
		PecaMancal.TIPO:
			return PecaMancal.new()
		PecaVolante.TIPO_VOLANTE:
			return PecaVolante.new()
		PecaMotor.TIPO:
			return PecaMotor.new()
		PecaEngrenagem.TIPO:
			return PecaEngrenagem.new()
	return null


static func tipos() -> PackedStringArray:
	return PackedStringArray([PecaCilindro.TIPO, PecaEixo.TIPO_EIXO, PecaMancal.TIPO, PecaVolante.TIPO_VOLANTE, PecaMotor.TIPO, PecaEngrenagem.TIPO])


## Põe a peça na lista e na cena. Peça com id 0 recebe o próximo id; peça com id (vinda de arquivo)
## mantém o dela. Devolve false (sem mudar nada) se a peça for nula, já estiver em outro nó ou o id já existir.
## Peça que chega presa a um id que não está na lista entra solta.
func adicionar(peca: Peca) -> bool:
	if not _inserir(peca):
		return false
	if LigacaoPecas.problema(self, peca.id, peca.preso_a) != "":
		peca.preso_a = 0
	mudou.emit()
	return true


## Tira a peça da lista e da cena e a devolve (quem chamou decide se libera com `free`); null se não existe.
## As peças presas nela ficam soltas.
func remover(id: int) -> Peca:
	if not _por_id.has(id):
		return null
	var peca: Peca = _por_id[id]
	for presa in LigacaoPecas.presas_em(self, id):
		por_id(presa).preso_a = 0
	_por_id.erase(id)
	remove_child(peca)
	mudou.emit()
	return peca


func por_id(id: int) -> Peca:
	return _por_id.get(id, null)


func quantidade() -> int:
	return _por_id.size()


## Todas as peças, na ordem em que entraram.
func todas() -> Array[Peca]:
	var lista: Array[Peca] = []
	for filho in get_children():
		if filho is Peca:
			lista.append(filho as Peca)
	return lista


## Próximo id que será dado (sobe sempre; não volta quando uma peça é removida).
func proximo_id() -> int:
	return _proximo_id


func dados() -> Dictionary:
	var itens: Array = []
	for peca in todas():
		itens.append(peca.dados())
	return {"proximo_id": _proximo_id, "pecas": itens}


## Confere TUDO antes de trocar. Com qualquer erro (tipo desconhecido, dado inválido, id repetido, ligação a id que
## não existe ou em ciclo) devolve a frase do problema e a lista fica como estava. Devolve "" se deu certo.
func carregar(d: Dictionary) -> String:
	if not d.has("proximo_id") or not Peca.e_inteiro(d["proximo_id"]) or int(d["proximo_id"]) < 1:
		return "proximo_id inválido"
	if not d.has("pecas") or typeof(d["pecas"]) != TYPE_ARRAY:
		return "falta a lista de peças"
	var novas: Array[Peca] = []
	var ids: Dictionary = {}
	var maior_id: int = 0
	var itens: Array = d["pecas"]
	for i in itens.size():
		var erro: String = ""
		var peca: Peca = null
		if typeof(itens[i]) != TYPE_DICTIONARY:
			erro = "não é um dicionário"
		else:
			var item: Dictionary = itens[i]
			peca = criar_por_tipo(String(item.get("tipo", ""))) if typeof(item.get("tipo", null)) == TYPE_STRING else null
			if peca == null:
				erro = "tipo desconhecido"
			else:
				erro = peca.carregar(item)
				if erro == "" and ids.has(peca.id):
					erro = "id %d repetido" % peca.id
		if erro != "":
			if peca != null:
				peca.free()
			for p in novas:
				p.free()
			return "peça %d: %s" % [i + 1, erro]
		ids[peca.id] = true
		maior_id = maxi(maior_id, peca.id)
		novas.append(peca)

	# As ligações só dá para conferir com todas as peças lidas (a presa pode vir antes do destino).
	var presos: Dictionary = {}
	for p in novas:
		presos[p.id] = p.preso_a
	var erro_ligacao: String = LigacaoPecas.conferir(presos)
	if erro_ligacao != "":
		for p in novas:
			p.free()
		return erro_ligacao

	# Tudo certo: troca.
	for velha in todas():
		remove_child(velha)
		velha.free()
	_por_id.clear()
	for peca in novas:
		_inserir(peca)
	_proximo_id = maxi(int(d["proximo_id"]), maior_id + 1)
	mudou.emit()
	return ""


func _inserir(peca: Peca) -> bool:
	if peca == null or peca.get_parent() != null:
		return false
	if peca.id < 0:
		return false
	if peca.id == 0:
		peca.id = _proximo_id
	elif _por_id.has(peca.id):
		return false
	_proximo_id = maxi(_proximo_id, peca.id + 1)
	if peca.nome == "":
		peca.nome = "%s %d" % [peca.nome_padrao(), peca.id]
	peca.name = "peca_%d" % peca.id
	_por_id[peca.id] = peca
	add_child(peca)
	return true
