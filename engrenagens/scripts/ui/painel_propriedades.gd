class_name PainelPropriedades
extends PanelContainer
## Painel de propriedades (parte 1.5-1): caixa à direita da tela que aparece quando há uma peça selecionada e mostra
## o nome dela; some quando nada está selecionado. É só a moldura: os campos de edição entram nas partes 1.5-2 a 1.5-5
## dentro de `corpo()` (abaixo do nome).
## Clicar no painel não pode chegar à seleção (senão desmarcaria a peça): o painel segura o clique (`mouse_filter` =
## STOP), então o evento acaba aqui e nunca chega ao `_unhandled_input` da cena principal. Escondido, não pega clique.
## A seleção avisa quando muda (`Selecao.mudou`); uma peça liberada com `free` não avisa, por isso `_process` também
## confere a cada quadro (só mexe na tela se o texto mudou).

const COR_FUNDO: Color = Color(0.94, 0.95, 0.97, 0.95) # cinza bem claro: o branco puro some contra o piso
const COR_BORDA: Color = Color(0.45, 0.50, 0.60)
const COR_TEXTO: Color = Color(0.10, 0.12, 0.16)
const COR_TITULO: Color = Color(0.40, 0.44, 0.52)
const LARGURA: float = 280.0
const MARGEM: float = 12.0
const TAMANHO_FONTE: int = 20
const TEXTO_SEM_NOME: String = "(sem nome)"

var _selecao: Selecao
var _nome: Label
var _corpo: VBoxContainer


func _init(selecao: Selecao) -> void:
	_selecao = selecao
	name = "PainelPropriedades"
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_SHRINK_END # fica com a largura própria, encostado à direita da coluna
	custom_minimum_size.x = LARGURA
	visible = false

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = COR_FUNDO
	estilo.border_color = COR_BORDA
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(6)
	estilo.set_content_margin_all(MARGEM)
	add_theme_stylebox_override("panel", estilo)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 6)
	add_child(coluna)

	var titulo: Label = _novo_texto(16, COR_TITULO)
	titulo.text = "Propriedades"
	coluna.add_child(titulo)

	_nome = _novo_texto(TAMANHO_FONTE, COR_TEXTO)
	_nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_nome.custom_minimum_size.x = LARGURA - 2.0 * MARGEM
	coluna.add_child(_nome)

	_corpo = VBoxContainer.new()
	_corpo.add_theme_constant_override("separation", 6)
	coluna.add_child(_corpo)

	if _selecao != null:
		_selecao.mudou.connect(atualizar)
	atualizar()


func _process(_delta: float) -> void:
	atualizar()


## Onde as próximas partes (1.5-2 a 1.5-5) põem os campos de edição.
func corpo() -> VBoxContainer:
	return _corpo


## Texto do nome mostrado agora (vazio quando o painel está escondido).
func texto_nome() -> String:
	return _nome.text


## Mostra ou esconde o painel e põe o nome da peça selecionada. Barato: só mexe no texto quando ele mudou.
func atualizar() -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	var texto: String = ""
	if p != null:
		texto = p.nome if p.nome != "" else TEXTO_SEM_NOME
	if _nome.text != texto:
		_nome.text = texto
	visible = p != null


func _novo_texto(tamanho: int, cor: Color) -> Label:
	var t := Label.new()
	t.add_theme_font_size_override("font_size", tamanho)
	t.add_theme_color_override("font_color", cor)
	return t
