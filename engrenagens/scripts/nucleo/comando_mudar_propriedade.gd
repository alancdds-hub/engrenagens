class_name ComandoMudarPropriedade
extends Comando
## Passo “mudar propriedade” (parte 1.7-3): posição, giro, nome, material, massa, raio, comprimento...
## Uso: `var antes := peca.dados()`, muda a peça (campo do painel, arrasto...) e executa
## `ComandoMudarPropriedade.new(lista, peca, campo, antes)`. `campo`: "posicao", "rotacao", "nome", "material",
## "massa", "raio", "comprimento". Guarda o id e só as chaves de `dados()` que mudaram (o material leva a cor
## junto; digitar a massa leva o modo manual junto), nunca o nó.
## Comandos seguidos da mesma peça e do mesmo `campo` viram um passo só, até `HistoricoComandos.fechar_passo`.

const VERBOS: Dictionary = {"posicao": "mover", "rotacao": "girar", "nome": "renomear"}

var _lista: ListaPecas
var _id: int = 0
var _campo: String = ""
var _antes: Dictionary = {}
var _depois: Dictionary = {}


func _init(lista: ListaPecas, peca: Peca, campo: String, dados_antes: Dictionary) -> void:
	_lista = lista
	_campo = campo
	nome = "mudar " + campo
	if lista == null or peca == null or not is_instance_valid(peca) or campo == "":
		return
	if peca.get_parent() != lista or lista.por_id(peca.id) != peca:
		return
	var antes: Dictionary = dados_antes.duplicate(true)
	var agora: Dictionary = peca.dados()
	# O “antes” tem que ser desta peça e ter todas as chaves de agora.
	if not antes.has_all(agora.keys()) or antes["id"] != agora["id"] or antes["tipo"] != agora["tipo"]:
		return
	_id = peca.id
	for chave: String in agora:
		if antes[chave] != agora[chave]:
			_antes[chave] = antes[chave]
			_depois[chave] = agora[chave]
	var verbo: String = VERBOS.get(campo, "mudar %s de" % campo)
	nome = "%s %s" % [verbo, String(antes["nome"])] # no renomear vale o nome antigo


func aplicar() -> bool:
	return _por(_depois)


func desfazer() -> bool:
	return _por(_antes)


## Absorve um comando seguinte da mesma peça e campo: fica o antes mais velho e o depois mais novo.
func juntar(outro: Comando) -> bool:
	var novo: ComandoMudarPropriedade = outro as ComandoMudarPropriedade
	if novo == null or novo._lista != _lista or novo._id != _id or novo._campo != _campo:
		return false
	_antes.merge(novo._antes) # sem sobrescrever: só entra chave que ainda não tinha
	_depois.merge(novo._depois, true)
	for chave: String in _depois.keys():
		if _antes[chave] == _depois[chave]:
			_antes.erase(chave)
			_depois.erase(chave)
	return true


func nao_muda_nada() -> bool:
	return _depois.is_empty()


## Põe os valores na peça pelo `carregar`, que confere tudo antes de mudar.
func _por(valores: Dictionary) -> bool:
	if _lista == null or not is_instance_valid(_lista) or valores.is_empty():
		return false
	var peca: Peca = _lista.por_id(_id)
	if peca == null:
		return false
	var d: Dictionary = peca.dados()
	d.merge(valores.duplicate(true), true)
	return peca.carregar(d) == ""
