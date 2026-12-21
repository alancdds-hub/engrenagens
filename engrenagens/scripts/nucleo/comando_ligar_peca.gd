class_name ComandoLigarPeca
extends Comando
## Passo “prender peça” ou “soltar peça” (parte 2.1-3): muda `Peca.preso_a` da peça; `alvo` 0 = soltar.
## Guarda só os ids. `aplicar` recusa peça ou destino que não existe, ciclo e a ligação que já é essa.
## Para juntar “mover e prender” num passo só, mudar a peça ao vivo e usar `ComandoMudarPropriedade`.

var _lista: ListaPecas
var _id: int = 0
var _antes: int = -1 # -1 = ainda não foi aplicado
var _depois: int = 0


func _init(lista: ListaPecas, peca: Peca, alvo: int) -> void:
	_lista = lista
	_depois = alvo
	var verbo: String = "soltar " if alvo == 0 else "prender "
	nome = verbo + "peça"
	if lista == null or peca == null or not is_instance_valid(peca):
		return
	if peca.get_parent() == lista and lista.por_id(peca.id) == peca:
		_id = peca.id
		nome = verbo + peca.nome


func aplicar() -> bool:
	if _lista == null or not is_instance_valid(_lista):
		return false
	var peca: Peca = _lista.por_id(_id)
	if peca == null or peca.preso_a == _depois:
		return false
	var antes: int = peca.preso_a
	if not LigacaoPecas.ligar(_lista, _id, _depois):
		return false
	_antes = antes
	return true


func desfazer() -> bool:
	if _lista == null or not is_instance_valid(_lista) or _antes < 0:
		return false
	return LigacaoPecas.ligar(_lista, _id, _antes)
