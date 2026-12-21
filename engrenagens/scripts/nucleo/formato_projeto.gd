class_name FormatoProjeto
extends RefCounted
## Formato do projeto salvo (parte 1.8-1): texto JSON com `formato`, `versao` e `projeto` (o `dados()` da `ListaPecas`).
## Peças vão pelo nome do tipo, nunca por índice; números em SI (m, rad, kg). Só converte texto <-> lista, sem ler nem
## gravar disco (isso é a 1.8-2). `ler` e `carregar` conferem TUDO antes de substituir: com qualquer erro devolvem a
## frase do problema e a lista fica exatamente como estava. Quem carregar na tela deve chamar `historico.limpar()`.
## Versão nova do formato = subir `VERSAO` e acrescentar aqui a conversão da antiga (hoje só existe a 1).

const NOME: String = "engrenagens"
const VERSAO: int = 1


## Dicionário do arquivo: {formato, versao, projeto}.
static func para_dicionario(lista: ListaPecas) -> Dictionary:
	return {"formato": NOME, "versao": VERSAO, "projeto": lista.dados()}


## Texto JSON do projeto (com recuo de tabulação, para o usuário conseguir abrir e ler).
static func para_texto(lista: ListaPecas) -> String:
	return JSON.stringify(para_dicionario(lista), "\t")


## Lê e confere o texto sem mexer em nada. Devolve {"erro": "", "projeto": <dados da lista>, "versao": n} se estiver
## tudo certo, ou {"erro": <frase>, "projeto": {}, "versao": 0}.
static func ler(texto: String) -> Dictionary:
	if texto.strip_edges() == "":
		return _falha("o arquivo está vazio")
	var json := JSON.new()
	if json.parse(texto) != OK:
		return _falha("o arquivo não é um JSON válido (linha %d: %s)" % [json.get_error_line() + 1, json.get_error_message()])
	if typeof(json.data) != TYPE_DICTIONARY:
		return _falha("o arquivo não é um projeto do Engrenagens (deveria começar com um objeto { ... })")
	var raiz: Dictionary = json.data
	if typeof(raiz.get("formato", null)) != TYPE_STRING or String(raiz["formato"]) != NOME:
		return _falha("o arquivo não é um projeto do Engrenagens (falta \"formato\": \"%s\")" % NOME)
	if not raiz.has("versao") or not Peca.e_inteiro(raiz["versao"]) or int(raiz["versao"]) < 1:
		return _falha("a versão do projeto está ausente ou inválida")
	var versao: int = int(raiz["versao"])
	if versao > VERSAO:
		return _falha("o projeto foi salvo por uma versão mais nova do jogo (formato %d; este jogo abre até o %d)" % [versao, VERSAO])
	if typeof(raiz.get("projeto", null)) != TYPE_DICTIONARY:
		return _falha("falta o campo \"projeto\"")
	var projeto: Dictionary = raiz["projeto"]
	# Prova numa lista descartável: o projeto atual não é tocado e todas as peças são conferidas.
	var prova := ListaPecas.new()
	var erro: String = prova.carregar(projeto)
	prova.free()
	if erro != "":
		return _falha(erro)
	return {"erro": "", "projeto": projeto, "versao": versao}


## Lê o texto e, só se estiver tudo certo, troca o conteúdo da lista. Devolve "" se deu certo, ou a frase do problema
## (a lista não muda).
static func carregar(texto: String, lista: ListaPecas) -> String:
	var r: Dictionary = ler(texto)
	if String(r["erro"]) != "":
		return String(r["erro"])
	return lista.carregar(r["projeto"])


static func _falha(frase: String) -> Dictionary:
	return {"erro": frase, "projeto": {}, "versao": 0}
