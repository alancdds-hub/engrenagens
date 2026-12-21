class_name BotoesProjeto
extends HBoxContainer
## Botões Salvar e Abrir (parte 1.8-2), na mesma linha do Desfazer e Refazer. Só avisam por sinal; quem faz é a cena.
## Sem foco (o Espaço continua sendo simular/pausar).

signal salvar
signal abrir

var _salvar: Button
var _abrir: Button


func _init() -> void:
	name = "BotoesProjeto"
	add_theme_constant_override("separation", 6)
	add_child(VSeparator.new())
	_salvar = _novo("Salvar", "Salvar o projeto neste computador (substitui o salvo antes)")
	_salvar.pressed.connect(func() -> void: salvar.emit())
	_abrir = _novo("Abrir", "Abrir o projeto salvo (o que não foi salvo se perde)")
	_abrir.pressed.connect(func() -> void: abrir.emit())


## Os botões (para testes).
func botao_salvar() -> Button:
	return _salvar


func botao_abrir() -> Button:
	return _abrir


func _novo(rotulo: String, dica: String) -> Button:
	var b := Button.new()
	b.text = rotulo
	b.tooltip_text = dica
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 18)
	add_child(b)
	return b
