class_name Medicao
extends Selecao
## Parte 2.7-4: a peça que os medidores leem = a fixada, se houver; senão a selecionada. Só `peca()` vale aqui.
## A fixa é uma `Selecao` à parte: peça excluída ou projeto aberto soltam sozinhos. Não grava nem entra no desfazer.

var _atual: Selecao
var _fixa: Selecao


func _init(lista: ListaPecas = null, atual: Selecao = null) -> void:
	super(null)
	_atual = atual
	_fixa = Selecao.new(lista)


func peca() -> Peca:
	var p: Peca = _fixa.peca()
	if p != null:
		return p
	return null if _atual == null else _atual.peca()


## A peça fixada, ou null.
func fixa() -> Peca:
	return _fixa.peca()


## Devolve false, sem mudar nada, se a peça não está na lista.
func fixar(p: Peca) -> bool:
	return _fixa.selecionar(p)


func soltar() -> void:
	_fixa.limpar()
