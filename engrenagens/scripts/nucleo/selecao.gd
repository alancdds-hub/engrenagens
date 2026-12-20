class_name Selecao
extends RefCounted
## Seleção de peça (parte 1.3a): guarda qual peça da `ListaPecas` está selecionada e acha a peça sob um raio
## (o raio da câmera sai do clique do mouse; `principal.gd` faz essa ligação).
## A seleção é uma referência à peça, conferida a cada uso: se a peça sai da lista (remover, carregar) ou é
## liberada (`free`), a seleção volta sozinha a "nada selecionado" e `mudou` é emitido.
## Origem e direção do raio em coordenadas do mundo, em m. Sem física de motor: a conta é de `Peca.distancia_do_raio`.

## Emitido quando a peça selecionada muda (inclusive ao limpar).
signal mudou

var _lista: ListaPecas
var _peca: Peca = null
var _tem: bool = false


func _init(lista: ListaPecas) -> void:
	_lista = lista
	if lista != null:
		lista.mudou.connect(_lista_mudou)


## Peça selecionada, ou null (nada selecionado, ou a peça já saiu da lista ou foi liberada).
func peca() -> Peca:
	if not _tem or not is_instance_valid(_peca) or not is_instance_valid(_lista):
		return null
	if _lista.por_id(_peca.id) != _peca:
		return null
	return _peca


func tem() -> bool:
	return peca() != null


## id da peça selecionada, ou 0.
func id() -> int:
	var p: Peca = peca()
	return 0 if p == null else p.id


## Seleciona a peça (null = limpar). Devolve false, sem mudar nada, se a peça não está na lista (ou foi liberada).
func selecionar(alvo: Peca) -> bool:
	if alvo == null:
		limpar()
		return true
	if not is_instance_valid(alvo) or not is_instance_valid(_lista) or _lista.por_id(alvo.id) != alvo:
		return false
	if peca() == alvo:
		return true
	_peca = alvo
	_tem = true
	mudou.emit()
	return true


func limpar() -> void:
	if not _tem:
		return
	_peca = null
	_tem = false
	mudou.emit()


## Peça mais perto ao longo do raio (a primeira da lista em caso de empate exato), ou null se o raio não toca nenhuma.
static func peca_no_raio(lista: ListaPecas, origem: Vector3, direcao: Vector3) -> Peca:
	var melhor: Peca = null
	var melhor_d: float = INF
	for p in lista.todas():
		var d: float = p.distancia_do_raio(origem, direcao)
		if d >= 0.0 and d < melhor_d:
			melhor_d = d
			melhor = p
	return melhor


## Seleciona a peça sob o raio; se o raio não toca nenhuma (clique no vazio), limpa a seleção. Devolve a peça ou null.
func escolher_no_raio(origem: Vector3, direcao: Vector3) -> Peca:
	var p: Peca = peca_no_raio(_lista, origem, direcao)
	selecionar(p)
	return p


func _lista_mudou() -> void:
	if _tem and peca() == null:
		limpar()
