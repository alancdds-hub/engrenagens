class_name BotoesHistorico
extends HBoxContainer
## Botões Desfazer e Refazer (parte 1.7-5). Ficam abaixo do relógio, fora do painel de propriedades, para
## continuarem na tela sem peça selecionada. Só avisam por sinal; quem faz é a cena.
## Sem foco (o Espaço continua sendo simular/pausar). Botão desligado segura o clique (não desmarca a peça).

signal desfazer
signal refazer

var _desfazer: Button
var _refazer: Button


func _init() -> void:
	name = "BotoesHistorico"
	add_theme_constant_override("separation", 6)
	_desfazer = _novo("Desfazer", "Desfazer (Ctrl+Z)")
	_desfazer.pressed.connect(func() -> void: desfazer.emit())
	_refazer = _novo("Refazer", "Refazer (Ctrl+Y)")
	_refazer.pressed.connect(func() -> void: refazer.emit())


## Liga ou desliga cada botão.
func definir_pode(pode_desfazer: bool, pode_refazer: bool) -> void:
	_desfazer.disabled = not pode_desfazer
	_refazer.disabled = not pode_refazer


## Os botões (para testes).
func botao_desfazer() -> Button:
	return _desfazer


func botao_refazer() -> Button:
	return _refazer


func _novo(rotulo: String, dica: String) -> Button:
	var b := Button.new()
	b.text = rotulo
	b.tooltip_text = dica
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 18)
	add_child(b)
	return b
