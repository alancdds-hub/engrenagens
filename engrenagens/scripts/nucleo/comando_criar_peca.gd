class_name ComandoCriarPeca
extends Comando
## Passo “criar peça” (parte 1.7-2). Serve para a peça que acabou de entrar na lista (ex.: `AreaTransferencia.colar`,
## que já a põe lá) e para a peça solta, com id 0, que o `aplicar` põe na lista.
## Guarda `Peca.dados()`, nunca o nó: desfazer tira a peça da lista e a libera; refazer cria um nó novo com o mesmo id
## (ids não se reaproveitam: `ListaPecas.proximo_id` não volta).
## Peça nula, de outra lista ou já em outro nó: `aplicar` recusa.

var _lista: ListaPecas
var _id: int = 0
var _dados: Dictionary = {}
var _solta: Peca = null # peça ainda fora da lista, só até o primeiro `aplicar`


func _init(lista: ListaPecas, peca: Peca) -> void:
	_lista = lista
	nome = "criar peça"
	if lista == null or peca == null or not is_instance_valid(peca):
		return
	if peca.get_parent() == lista and lista.por_id(peca.id) == peca:
		_id = peca.id
		_dados = peca.dados().duplicate(true)
		nome = "criar " + peca.nome
	elif peca.get_parent() == null and peca.id == 0:
		_solta = peca


func aplicar() -> bool:
	if _lista == null or not is_instance_valid(_lista):
		return false
	if _solta != null:
		if not is_instance_valid(_solta) or not _lista.adicionar(_solta):
			return false
		_id = _solta.id
		_dados = _solta.dados().duplicate(true)
		nome = "criar " + _solta.nome
		_solta = null
		return true
	if _dados.is_empty():
		return false
	# Já está na lista (colada ao vivo, ou aplicar repetido): é o estado novo, não é falha.
	var existente: Peca = _lista.por_id(_id)
	if existente != null:
		return existente.tipo == String(_dados["tipo"])
	var peca: Peca = ListaPecas.criar_por_tipo(String(_dados["tipo"]))
	if peca == null:
		return false
	if peca.carregar(_dados.duplicate(true)) != "" or not _lista.adicionar(peca):
		peca.free()
		return false
	return true


func desfazer() -> bool:
	if _lista == null or not is_instance_valid(_lista) or _solta != null:
		return false
	var peca: Peca = _lista.por_id(_id)
	if peca == null:
		return false
	_dados = peca.dados().duplicate(true) # o refazer volta como estava na hora de sair
	_lista.remover(_id)
	peca.free()
	return true
