class_name BotoesArquivo
extends HBoxContainer
## Botões Exportar e Importar (parte 1.8-3), numa linha abaixo do Desfazer. Só avisam por sinal; quem faz é a cena.
## Sem foco (o Espaço continua sendo simular/pausar).

signal exportar
signal importar

var _exportar: Button
var _importar: Button


func _init() -> void:
	name = "BotoesArquivo"
	add_theme_constant_override("separation", 6)
	_exportar = _novo("Exportar", "Gravar o projeto num arquivo à sua escolha (para guardar ou mandar a alguém)")
	_exportar.pressed.connect(func() -> void: exportar.emit())
	_importar = _novo("Importar", "Abrir um projeto de um arquivo (o que não foi salvo se perde)")
	_importar.pressed.connect(func() -> void: importar.emit())


## Os botões (para testes).
func botao_exportar() -> Button:
	return _exportar


func botao_importar() -> Button:
	return _importar


func _novo(rotulo: String, dica: String) -> Button:
	var b := Button.new()
	b.text = rotulo
	b.tooltip_text = dica
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 18)
	add_child(b)
	return b
