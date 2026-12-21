class_name BotoesEdicao
extends HBoxContainer
## Botões Copiar, Colar e Excluir do painel de propriedades (parte 1.6-3). Só avisam por sinal; quem faz é a cena.
## Sem foco (o Espaço continua sendo simular/pausar). Com um campo em edição, o próprio clique fora dele confirma o
## texto antes (`CampoUnidade._input`), então Copiar já pega o valor novo.

signal copiar
signal colar
signal excluir

const TAMANHO_FONTE: int = 18

var _copiar: Button
var _colar: Button
var _excluir: Button


func _init() -> void:
	name = "BotoesEdicao"
	add_theme_constant_override("separation", 4)
	_copiar = _novo("Copiar", "Copiar a peça (Ctrl+C)")
	_copiar.pressed.connect(func() -> void: copiar.emit())
	_colar = _novo("Colar", "Colar a peça copiada (Ctrl+V)")
	_colar.pressed.connect(func() -> void: colar.emit())
	_colar.disabled = true # nada copiado ainda
	_excluir = _novo("Excluir", "Excluir a peça (Delete)")
	_excluir.pressed.connect(func() -> void: excluir.emit())


## Liga ou desliga o Colar (desligado enquanto não há cópia).
func definir_pode_colar(pode: bool) -> void:
	_colar.disabled = not pode


## Os três botões (para testes).
func botao_copiar() -> Button:
	return _copiar


func botao_colar() -> Button:
	return _colar


func botao_excluir() -> Button:
	return _excluir


func _novo(texto: String, dica: String) -> Button:
	var b := Button.new()
	b.text = texto
	b.tooltip_text = dica
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", TAMANHO_FONTE)
	add_child(b)
	return b
