class_name AreaTransferencia
extends RefCounted
## Copiar e colar peças (parte 1.6-2). Guarda uma cópia dos dados da peça (`Peca.dados()`), não a peça: se a original
## mudar ou for excluída depois, o colar continua valendo. Colar cria uma peça nova (id novo, nome com “(cópia)”),
## 10 cm ao lado (+X) da posição copiada, e a põe na lista. Sem Node: serve para o check sem janela.
## A ligação não vai junto (2.1-3): a cópia nasce solta, sem nada preso nela.

const SUFIXO_COPIA: String = " (cópia)"
## Deslocamento do colar em relação à peça copiada, em m (10 cm).
const DESLOCAMENTO: float = 0.1

var _dados: Dictionary = {}


## Há algo copiado?
func tem() -> bool:
	return not _dados.is_empty()


## Guarda a cópia da peça. Peça nula ou já liberada: não muda nada e devolve false.
func copiar(peca: Peca) -> bool:
	if peca == null or not is_instance_valid(peca):
		return false
	_dados = peca.dados().duplicate(true)
	_dados["preso_a"] = 0
	return true


## Cria a peça colada e a põe na lista (que lhe dá o id). Devolve a peça, ou null (sem mudar a lista) se não há nada
## copiado ou os dados não valem (tipo desconhecido, posição fora do limite).
func colar(lista: ListaPecas) -> Peca:
	if not tem() or lista == null:
		return null
	var d: Dictionary = _dados.duplicate(true)
	var nova: Peca = ListaPecas.criar_por_tipo(String(d.get("tipo", "")))
	if nova == null:
		return null
	var pos: Array = d["posicao"]
	pos[0] = float(pos[0]) + DESLOCAMENTO
	d["nome"] = nome_da_copia(String(d["nome"]))
	d["id"] = 1 # só para o `carregar` aceitar; o id de verdade vem da lista (id 0 = "dar o próximo")
	if nova.carregar(d) != "":
		nova.free()
		return null
	nova.id = 0
	if not lista.adicionar(nova):
		nova.free()
		return null
	return nova


## Nome da cópia: o nome mais “ (cópia)”, cortado para caber em `Peca.TAMANHO_MAX_NOME`. Se já termina em
## “ (cópia)”, fica como está (copiar uma cópia não empilha o sufixo).
static func nome_da_copia(nome: String) -> String:
	if nome.ends_with(SUFIXO_COPIA):
		return nome
	var cabe: int = Peca.TAMANHO_MAX_NOME - SUFIXO_COPIA.length()
	return nome.substr(0, cabe) + SUFIXO_COPIA
