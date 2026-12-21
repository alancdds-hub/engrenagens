class_name BotoesAdicionar
extends HBoxContainer
## Linha “Adicionar:” (parte 2.1-2), na coluna da direita: um botão por tipo de peça, na tela mesmo sem seleção.
## Só avisa por sinal, com o nome do tipo (`ListaPecas.criar_por_tipo`); quem cria é a cena.
## Sem foco (o Espaço continua sendo simular/pausar). Peça nova no menu = uma linha a mais em `OPCOES`.

signal adicionar(tipo: String)

## [tipo, rótulo, dica]
const OPCOES: Array = [
	["eixo", "Eixo", "Criar um eixo no centro da vista"],
	["mancal", "Mancal", "Criar um mancal (suporte de eixo) no centro da vista"],
	["volante", "Volante", "Criar um volante (disco) no centro da vista"],
	["motor", "Motor", "Criar um motor no centro da vista"],
]

var _botoes: Dictionary = {} # tipo -> Button


func _init() -> void:
	name = "BotoesAdicionar"
	add_theme_constant_override("separation", 6)
	var rotulo := Label.new()
	rotulo.text = "Adicionar:"
	rotulo.add_theme_font_size_override("font_size", 18)
	rotulo.add_theme_color_override("font_color", Color(0.10, 0.12, 0.16))
	rotulo.add_theme_color_override("font_outline_color", Color(1.0, 1.0, 1.0, 0.9))
	rotulo.add_theme_constant_override("outline_size", 4)
	add_child(rotulo)
	for opcao: Array in OPCOES:
		var tipo: String = opcao[0]
		var b := Button.new()
		b.text = opcao[1]
		b.tooltip_text = opcao[2]
		b.focus_mode = Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size", 18)
		b.pressed.connect(func() -> void: adicionar.emit(tipo))
		add_child(b)
		_botoes[tipo] = b


## O botão de um tipo (para testes); null se não há.
func botao(tipo: String) -> Button:
	return _botoes.get(tipo, null)
