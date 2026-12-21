extends "res://scripts/principal_historico.gd"
## Parte 1.8-2: é o script da cena principal. Põe os botões Salvar e Abrir (`BotoesProjeto`) e grava o projeto em
## `user://` (`ProjetoArquivo`). O resultado aparece no texto abaixo do canto (em vermelho se falhou).
## Abrir troca todas as peças: a seleção cai sozinha (as velhas são liberadas) e o histórico é esvaziado.
## Parte 1.8-3: botões Exportar e Importar (`BotoesArquivo`), que levam o projeto a um arquivo (`TrocaArquivo`).

## Onde salvar (os testes trocam, para não mexer no projeto do usuário).
var caminho_projeto: String = ProjetoArquivo.CAMINHO
## Público para os testes de integração.
var botoes_projeto: BotoesProjeto
## Públicos para os testes de integração.
var botoes_arquivo: BotoesArquivo
var troca_arquivo: TrocaArquivo


func _montar_pecas() -> void:
	super()
	botoes_projeto = BotoesProjeto.new()
	botoes_projeto.salvar.connect(salvar_projeto)
	botoes_projeto.abrir.connect(abrir_projeto)
	botoes_historico.add_child(botoes_projeto)
	botoes_arquivo = BotoesArquivo.new()
	botoes_arquivo.alignment = BoxContainer.ALIGNMENT_END
	botoes_arquivo.exportar.connect(exportar_projeto)
	botoes_arquivo.importar.connect(importar_projeto)
	_coluna_direita.add_child(botoes_arquivo)
	_coluna_direita.move_child(botoes_arquivo, botoes_historico.get_index() + 1) # entre o Desfazer e o painel
	troca_arquivo = TrocaArquivo.new()
	troca_arquivo.destino_escolhido.connect(exportar_para)
	troca_arquivo.origem_escolhida.connect(importar_de)
	troca_arquivo.texto_recebido.connect(importar_texto)
	troca_arquivo.falhou.connect(func(frase: String) -> void: _avisar("Não importou: " + frase, true))
	add_child(troca_arquivo)
	texto_historico.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_historico.custom_minimum_size.x = 360.0 # a frase de erro quebra em linhas, sem ir para baixo do painel


func salvar_projeto() -> void:
	var erro: String = ProjetoArquivo.salvar(pecas, caminho_projeto)
	_avisar("Projeto salvo." if erro == "" else "Não salvou: " + erro, erro != "")


func abrir_projeto() -> void:
	_depois_de_abrir(ProjetoArquivo.abrir(pecas, caminho_projeto), "Não abriu: ", "Projeto aberto.")


func exportar_projeto() -> void:
	manipulador.terminar_gesto()
	if not troca_arquivo.na_web:
		troca_arquivo.pedir_destino()
		return
	var erro: String = troca_arquivo.baixar(pecas)
	_avisar("Projeto baixado: " + TrocaArquivo.NOME if erro == "" else "Não exportou: " + erro, erro != "")


func exportar_para(caminho: String) -> void:
	var erro: String = ProjetoArquivo.salvar(pecas, caminho)
	_avisar("Projeto exportado: " + caminho.get_file() if erro == "" else "Não exportou: " + erro, erro != "")


func importar_projeto() -> void:
	manipulador.terminar_gesto()
	troca_arquivo.pedir_origem()


func importar_de(caminho: String) -> void:
	var erro: String = "o arquivo não foi encontrado"
	if FileAccess.file_exists(caminho):
		erro = ProjetoArquivo.abrir(pecas, caminho)
	_depois_de_abrir(erro, "Não importou: ", "Projeto importado: " + caminho.get_file())


## Navegador: o arquivo enviado chega como texto, sem caminho.
func importar_texto(nome: String, texto: String) -> void:
	manipulador.terminar_gesto()
	_depois_de_abrir(FormatoProjeto.carregar(texto, pecas), "Não importou: ", "Projeto importado: " + nome)


## Comum a Abrir e Importar. Com erro, as peças e o histórico ficam como estavam.
func _depois_de_abrir(erro: String, falha: String, sucesso: String) -> void:
	if erro != "":
		_avisar(falha + erro, true)
		return
	ligacao.historico.limpar()
	_avisar(sucesso, false)


func _avisar(frase: String, falhou: bool) -> void:
	texto_historico.add_theme_color_override("font_color", COR_AVISO if falhou else COR_TEXTO)
	texto_historico.text = frase


## Mudou o histórico: o texto é apagado e volta à cor normal.
func _ao_mudar_historico() -> void:
	super()
	texto_historico.add_theme_color_override("font_color", COR_TEXTO)
