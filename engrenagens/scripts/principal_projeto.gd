extends "res://scripts/principal_historico.gd"
## Parte 1.8-2: é o script da cena principal. Põe os botões Salvar e Abrir (`BotoesProjeto`) e grava o projeto em
## `user://` (`ProjetoArquivo`). O resultado aparece no texto abaixo do canto (em vermelho se falhou).
## Abrir troca todas as peças: a seleção cai sozinha (as velhas são liberadas) e o histórico é esvaziado.

## Onde salvar (os testes trocam, para não mexer no projeto do usuário).
var caminho_projeto: String = ProjetoArquivo.CAMINHO
## Público para os testes de integração.
var botoes_projeto: BotoesProjeto


func _montar_pecas() -> void:
	super()
	botoes_projeto = BotoesProjeto.new()
	botoes_projeto.salvar.connect(salvar_projeto)
	botoes_projeto.abrir.connect(abrir_projeto)
	botoes_historico.add_child(botoes_projeto)
	texto_historico.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto_historico.custom_minimum_size.x = 360.0 # a frase de erro quebra em linhas, sem ir para baixo do painel


func salvar_projeto() -> void:
	var erro: String = ProjetoArquivo.salvar(pecas, caminho_projeto)
	_avisar("Projeto salvo." if erro == "" else "Não salvou: " + erro, erro != "")


func abrir_projeto() -> void:
	var erro: String = ProjetoArquivo.abrir(pecas, caminho_projeto)
	if erro != "":
		_avisar("Não abriu: " + erro, true)
		return
	ligacao.historico.limpar()
	_avisar("Projeto aberto.", false)


func _avisar(frase: String, falhou: bool) -> void:
	texto_historico.add_theme_color_override("font_color", COR_AVISO if falhou else COR_TEXTO)
	texto_historico.text = frase


## Mudou o histórico: o texto é apagado e volta à cor normal.
func _ao_mudar_historico() -> void:
	super()
	texto_historico.add_theme_color_override("font_color", COR_TEXTO)
