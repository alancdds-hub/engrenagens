class_name Peca
extends Node3D
## Peça base (parte 1.1): tudo o que toda peça tem em comum.
## id (inteiro único na lista, dado por `ListaPecas`), tipo (nome em texto, nunca índice), nome,
## transformação (posição em m e rotação em rad, SI) e dados salváveis (`dados`, `validar`, `carregar`).
## Peça nova (cilindro, engrenagem...) herda desta, define `tipo` no `_init` e sobrescreve
## `dados`, `validar` e `_aplicar` chamando `super` primeiro. Unidades da tela ficam fora daqui.

const LIMITE_POSICAO: float = 10000.0 # m (só para recusar lixo, como 1e30)
const LIMITE_ROTACAO: float = 1000.0 # rad
const TAMANHO_MAX_NOME: int = 80

## Número único na lista (0 = ainda não está numa `ListaPecas`).
var id: int = 0
## Nome do tipo, igual ao que vai no arquivo salvo (ex.: "cilindro"). Definido pela classe filha.
var tipo: String = ""
## Nome que o usuário vê e edita. Vazio = a lista põe um padrão ao receber a peça.
var nome: String = ""


func nome_padrao() -> String:
	return tipo.capitalize()


## Dados salváveis (só texto, números e listas: servem direto para JSON). Posição em m, rotação em rad.
func dados() -> Dictionary:
	return {
		"tipo": tipo,
		"id": id,
		"nome": nome,
		"posicao": [position.x, position.y, position.z],
		"rotacao": [rotation.x, rotation.y, rotation.z],
	}


## Confere os dados sem mudar nada. Devolve "" se estão certos, ou a frase do problema.
func validar(d: Dictionary) -> String:
	for chave in ["tipo", "id", "nome", "posicao", "rotacao"]:
		if not d.has(chave):
			return "falta o campo \"%s\"" % chave
	if typeof(d["tipo"]) != TYPE_STRING or String(d["tipo"]) != tipo:
		return "tipo diferente do esperado (\"%s\")" % tipo
	if not e_inteiro(d["id"]) or int(d["id"]) < 1:
		return "id inválido"
	if get_parent() != null and int(d["id"]) != id:
		return "não dá para trocar o id de uma peça que já está na lista"
	if typeof(d["nome"]) != TYPE_STRING or String(d["nome"]).length() > TAMANHO_MAX_NOME:
		return "nome inválido"
	if not e_vetor3(d["posicao"], LIMITE_POSICAO):
		return "posição inválida"
	if not e_vetor3(d["rotacao"], LIMITE_ROTACAO):
		return "rotação inválida"
	return ""


## Valida e só então aplica: com dados ruins a peça fica exatamente como estava.
## Devolve "" se deu certo, ou a frase do problema.
func carregar(d: Dictionary) -> String:
	var erro: String = validar(d)
	if erro != "":
		return erro
	_aplicar(d)
	return ""


## Aplica dados já validados (a classe filha sobrescreve, chamando `super` primeiro).
func _aplicar(d: Dictionary) -> void:
	id = int(d["id"])
	nome = String(d["nome"])
	position = vetor3(d["posicao"])
	rotation = vetor3(d["rotacao"])
	if get_parent() == null:
		name = "peca_%d" % id


## Número comum (inteiro ou decimal) e finito. Texto, booleano, NaN e infinito não valem.
static func e_numero(v: Variant) -> bool:
	var t: int = typeof(v)
	return (t == TYPE_INT or t == TYPE_FLOAT) and is_finite(float(v))


## Número sem parte decimal (o JSON devolve inteiros como decimais: 3 volta como 3.0).
static func e_inteiro(v: Variant) -> bool:
	return e_numero(v) and float(v) == floorf(float(v)) and absf(float(v)) < 9.0e15


## Lista com 3 números finitos, cada um com módulo até `limite`.
static func e_vetor3(v: Variant, limite: float) -> bool:
	if typeof(v) != TYPE_ARRAY or (v as Array).size() != 3:
		return false
	for item in (v as Array):
		if not e_numero(item) or absf(float(item)) > limite:
			return false
	return true


## Converte uma lista de 3 números (já validada) em Vector3.
static func vetor3(v: Array) -> Vector3:
	return Vector3(float(v[0]), float(v[1]), float(v[2]))
