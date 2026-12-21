class_name ComandoExcluirPeca
extends Comando
## Passo “excluir peça” (parte 1.7-2). O `aplicar` tira a peça da lista e a libera (`free`); o `desfazer` cria um nó
## novo com os mesmos dados, o mesmo id e o mesmo lugar na ordem da lista.
## As peças presas na excluída ficam soltas (2.1-3); o `desfazer` as prende de volta.
## Guarda `Peca.dados()` e a posição na ordem, nunca o nó. Os dados valem os da hora do `aplicar` (uma edição feita
## entre criar o comando e executá-lo entra). Peça nula, solta ou de outra lista: `aplicar` recusa.
## Quem executa deve soltar a seleção antes: o nó some e o `desfazer` cria outro (a seleção é com a 1.7-4).

var _lista: ListaPecas
var _id: int = 0
var _dados: Dictionary = {}
var _posicao: int = 0 # lugar na ordem de `ListaPecas.todas()`
var _presas: Array[int] = [] # ids das peças presas nesta na hora de sair


func _init(lista: ListaPecas, peca: Peca) -> void:
	_lista = lista
	nome = "excluir peça"
	if lista == null or peca == null or not is_instance_valid(peca):
		return
	if peca.get_parent() == lista and lista.por_id(peca.id) == peca:
		_id = peca.id
		nome = "excluir " + peca.nome


func aplicar() -> bool:
	if _lista == null or not is_instance_valid(_lista) or _id == 0:
		return false
	var peca: Peca = _lista.por_id(_id)
	if peca == null:
		return false
	_dados = peca.dados().duplicate(true)
	_posicao = _lista.todas().find(peca)
	_presas = LigacaoPecas.presas_em(_lista, _id)
	_lista.remover(_id) # solta as presas
	peca.free()
	return true


func desfazer() -> bool:
	if _lista == null or not is_instance_valid(_lista) or _dados.is_empty():
		return false
	if _lista.por_id(_id) != null:
		return false
	var peca: Peca = ListaPecas.criar_por_tipo(String(_dados["tipo"]))
	if peca == null:
		return false
	if peca.carregar(_dados.duplicate(true)) != "" or not _lista.adicionar(peca):
		peca.free()
		return false
	# `adicionar` põe no fim: leva a peça de volta ao lugar de antes.
	var todas: Array[Peca] = _lista.todas()
	_lista.move_child(peca, todas[mini(_posicao, todas.size() - 1)].get_index())
	for presa in _presas:
		LigacaoPecas.ligar(_lista, presa, _id)
	return true
