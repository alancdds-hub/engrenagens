class_name CamposMedicao
extends CheckBox
## Parte 2.7-4: caixa “Fixar medidores”, abaixo do gráfico. Marcada, diz qual peça está sendo medida.
## Aparece em peça que gira; com medidores fixos, em qualquer peça (para dar para soltar).

var _selecao: Selecao
var _medicao: Medicao
var _simulacao: SimRotacao


func _init(selecao: Selecao = null, medicao: Medicao = null, simulacao: SimRotacao = null) -> void:
	_selecao = selecao
	_medicao = medicao
	_simulacao = simulacao
	name = "CamposMedicao"
	text = "Fixar medidores"
	visible = false
	focus_mode = Control.FOCUS_NONE # o teclado continua sendo do jogo
	clip_text = true # nome comprido não alarga o painel
	text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_theme_font_size_override("font_size", CamposMaterial.TAMANHO_FONTE - 2)
	for nome_cor in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		add_theme_color_override(nome_cor, CamposMaterial.COR_ROTULO)
	toggled.connect(_ao_marcar)


func _process(_delta: float) -> void:
	atualizar()


func atualizar() -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	var f: Peca = null if _medicao == null else _medicao.fixa()
	visible = p != null and (f != null or (_simulacao != null and is_finite(_simulacao.omega(p))))
	set_pressed_no_signal(f != null)
	var novo: String = "Fixar medidores"
	if f != null:
		novo = "Medindo: " + (f.nome if f.nome != "" else PainelPropriedades.TEXTO_SEM_NOME)
	if text != novo:
		text = novo


func _ao_marcar(marcado: bool) -> void:
	if _medicao == null or _selecao == null:
		return
	if marcado:
		_medicao.fixar(_selecao.peca())
	else:
		_medicao.soltar()
	atualizar()
