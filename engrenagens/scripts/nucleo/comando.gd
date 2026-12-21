class_name Comando
extends RefCounted
## Um passo que dá para desfazer (parte 1.7-1). Cada edição é um comando novo, entregue ao
## `HistoricoComandos.executar`. A classe filha guarda o antes e o depois e sobrescreve `aplicar` e `desfazer`.
##
## Regras da classe filha:
## - `aplicar` vale para a primeira vez e para o refazer. Devolve false, sem mexer em nada, se não der (peça não
##   existe, valor recusado) ou se o comando não muda nada (antes igual a depois). A peça já estar no valor novo
##   (mudada ao vivo por um arrasto) não é falha.
## - `desfazer` volta exatamente ao antes. Devolve false, sem mexer em nada, se não der.
## - Achar a peça pelo id (`ListaPecas.por_id`) e guardar dados (`Peca.dados()`), nunca o nó da peça: desfazer uma
##   exclusão cria um nó novo com o mesmo id.

## Texto curto para o “Desfeito: …” (ex.: “mover Cilindro 1”).
var nome: String = ""


func aplicar() -> bool:
	return false


func desfazer() -> bool:
	return false


## Juntar edições seguidas (1.7-3): absorve `_outro`, que acabou de ser aplicado depois deste. false = passos separados.
func juntar(_outro: Comando) -> bool:
	return false


## true quando, depois de juntar, o passo voltou ao começo e pode sair do histórico.
func nao_muda_nada() -> bool:
	return false
