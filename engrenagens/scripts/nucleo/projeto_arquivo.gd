class_name ProjetoArquivo
extends RefCounted
## Grava e lê o projeto no disco (parte 1.8-2); o texto é o do `FormatoProjeto`. `salvar` e `abrir` devolvem "" ou a
## frase do problema. `salvar` confere o texto, escreve num `.tmp` e só então troca: se algo falhar, o salvo antigo fica.

const CAMINHO: String = "user://projeto.json"


static func salvar(lista: ListaPecas, caminho: String = CAMINHO) -> String:
	var texto: String = FormatoProjeto.para_texto(lista)
	var erro: String = String(FormatoProjeto.ler(texto)["erro"])
	if erro != "":
		return erro # não gravar o que depois não abre
	var temporario: String = caminho + ".tmp"
	var arquivo := FileAccess.open(temporario, FileAccess.WRITE)
	if arquivo == null:
		return "não deu para criar o arquivo (%s)" % error_string(FileAccess.get_open_error())
	var gravou: bool = arquivo.store_string(texto)
	arquivo.flush()
	var falha: Error = arquivo.get_error()
	arquivo.close()
	if not gravou or falha != OK:
		DirAccess.remove_absolute(temporario)
		return "a gravação falhou (%s)" % error_string(falha)
	var troca: Error = DirAccess.rename_absolute(temporario, caminho)
	if troca != OK:
		DirAccess.remove_absolute(temporario)
		return "não deu para trocar o arquivo salvo (%s)" % error_string(troca)
	return ""


## Com erro, a lista fica como estava. Quem usa na tela deve limpar o histórico depois de abrir.
static func abrir(lista: ListaPecas, caminho: String = CAMINHO) -> String:
	if not FileAccess.file_exists(caminho):
		return "ainda não há projeto salvo"
	var arquivo := FileAccess.open(caminho, FileAccess.READ)
	if arquivo == null:
		return "não deu para ler o arquivo (%s)" % error_string(FileAccess.get_open_error())
	var texto: String = arquivo.get_as_text()
	arquivo.close()
	return FormatoProjeto.carregar(texto, lista)
