class_name PainelPropriedades
extends PanelContainer
## Painel de propriedades (parte 1.5-1): caixa à direita da tela que aparece quando há uma peça selecionada e mostra
## o nome dela; some quando nada está selecionado. É só a moldura: os campos de edição entram nas partes 1.5-2 a 1.5-5
## dentro de `corpo()` (abaixo do nome).
## Parte 1.5-3: dentro de `corpo()` ficam o campo de nome (`CampoTexto`) e os campos de posição, giro e passos
## (`CamposPosicao`). Recusas de qualquer campo aparecem em um aviso vermelho no pé do painel (`texto_aviso()`);
## o aviso some ao trocar de peça ou quando algum campo muda. Com um `Manipulador`, os passos do painel valem para
## o arrasto e o giro com o mouse.
## Parte 1.5-4: abaixo da dica ficam o material, o volume e a massa (`CamposMaterial`).
## Parte 1.5-5: entre a dica e o material ficam o raio e o comprimento do cilindro (`CamposCilindro`).
## Parte 2.1-5: depois do cilindro, o atrito do mancal (`CamposMancal`).
## Parte 3.1-5: depois do mancal, os diâmetros e o passo da engrenagem (`CamposEngrenagem`).
## Parte 1.6-3: entre o nome e o corpo ficam os botões Copiar, Colar e Excluir (`BotoesEdicao`), fixos (não rolam).
## Janela baixa: o painel não passa da borda de baixo da tela. O título, o nome, os botões e o aviso ficam fixos; só o corpo (os
## campos) rola (`rolagem()`), com a roda do mouse sobre ele ou pela barra.
## Clicar no painel não pode chegar à seleção (senão desmarcaria a peça): o painel segura o clique (`mouse_filter` =
## STOP), então o evento acaba aqui e nunca chega ao `_unhandled_input` da cena principal. Escondido, não pega clique.
## A seleção avisa quando muda (`Selecao.mudou`); uma peça liberada com `free` não avisa, por isso `_process` também
## confere a cada quadro (só mexe na tela se o texto mudou).

const COR_FUNDO: Color = Color(0.94, 0.95, 0.97, 0.95) # cinza bem claro: o branco puro some contra o piso
const COR_BORDA: Color = Color(0.45, 0.50, 0.60)
const COR_TEXTO: Color = Color(0.10, 0.12, 0.16)
const COR_TITULO: Color = Color(0.40, 0.44, 0.52)
const COR_AVISO: Color = Color(0.70, 0.12, 0.10)
const LARGURA: float = 280.0
const MARGEM: float = 12.0
const TAMANHO_FONTE: int = 20
const TEXTO_SEM_NOME: String = "(sem nome)"
const RESERVA_BAIXO: float = 12.0 # folga entre o painel e a borda de baixo da tela
const ALTURA_MIN_ROLAGEM: float = 120.0

var _selecao: Selecao
var _nome: Label
var _corpo: VBoxContainer
var _coluna: VBoxContainer
var _rolagem: ScrollContainer
var _manipulador: Manipulador
var _campo_nome: CampoTexto
var _posicao: CamposPosicao
var _material: CamposMaterial
var _cilindro: CamposCilindro
var _mancal: CamposMancal
var _engrenagem: CamposEngrenagem
var _aviso: Label
var _botoes: BotoesEdicao
var _area: AreaTransferencia


func _init(selecao: Selecao, manipulador: Manipulador = null, area: AreaTransferencia = null) -> void:
	_selecao = selecao
	_manipulador = manipulador
	_area = area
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
	_coluna = coluna

	var titulo: Label = _novo_texto(16, COR_TITULO)
	titulo.text = "Propriedades"
	coluna.add_child(titulo)

	_nome = _novo_texto(TAMANHO_FONTE, COR_TEXTO)
	_nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_nome.custom_minimum_size.x = LARGURA - 2.0 * MARGEM
	coluna.add_child(_nome)

	_botoes = BotoesEdicao.new()
	coluna.add_child(_botoes)

	_rolagem = ScrollContainer.new()
	_rolagem.name = "Rolagem"
	_rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(_rolagem)
	_corpo = VBoxContainer.new()
	_corpo.add_theme_constant_override("separation", 6)
	_corpo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rolagem.add_child(_corpo)

	_campo_nome = CampoTexto.new("Nome")
	_campo_nome.mudou.connect(_ao_mudar_nome)
	_campo_nome.invalido.connect(_mostrar_aviso)
	_corpo.add_child(_campo_nome)
	_posicao = CamposPosicao.new(selecao)
	_posicao.invalido.connect(_mostrar_aviso)
	_posicao.passo_posicao_mudou.connect(_ao_mudar_passo_posicao)
	_posicao.passo_angulo_mudou.connect(_ao_mudar_passo_angulo)
	_corpo.add_child(_posicao)
	var dica: Label = _novo_texto(13, COR_TITULO)
	dica.text = "Passo 0 = sem encaixe. Vale também para o que você digita."
	dica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dica.custom_minimum_size.x = LARGURA - 2.0 * MARGEM
	_corpo.add_child(dica)
	_cilindro = CamposCilindro.new(selecao)
	_cilindro.invalido.connect(_mostrar_aviso)
	_cilindro.mudou.connect(_mostrar_aviso.bind(""))
	_corpo.add_child(_cilindro)
	_mancal = CamposMancal.new(selecao)
	_mancal.invalido.connect(_mostrar_aviso)
	_mancal.mudou.connect(_mostrar_aviso.bind("").unbind(1))
	_corpo.add_child(_mancal)
	_engrenagem = CamposEngrenagem.new(selecao)
	_corpo.add_child(_engrenagem)
	_material = CamposMaterial.new(selecao)
	_material.invalido.connect(_mostrar_aviso)
	_material.mudou.connect(_mostrar_aviso.bind(""))
	_corpo.add_child(_material)
	_aviso = _novo_texto(14, COR_AVISO)
	_aviso.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_aviso.custom_minimum_size.x = LARGURA - 2.0 * MARGEM
	_aviso.visible = false
	coluna.add_child(_aviso)

	if _selecao != null:
		_selecao.mudou.connect(_ao_mudar_selecao)
	atualizar()


func _process(_delta: float) -> void:
	atualizar()


## A roda do mouse sobre o painel nunca chega à câmera: a rolagem do corpo usa a roda, mas no fim do curso ela deixa o
## evento passar (e o painel, sozinho, não o segura), então o painel o consome aqui.
func _gui_input(evento: InputEvent) -> void:
	var b := evento as InputEventMouseButton
	if b != null and b.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]:
		accept_event()


## Onde as próximas partes (1.5-2 a 1.5-5) põem os campos de edição.
func corpo() -> VBoxContainer:
	return _corpo


## A rolagem que guarda o corpo (para testes).
func rolagem() -> ScrollContainer:
	return _rolagem


## Botões Copiar, Colar e Excluir: a cena liga os sinais deles.
func botoes_edicao() -> BotoesEdicao:
	return _botoes


## Campo de nome, campos de posição e aviso (para testes).
func campo_nome() -> CampoTexto:
	return _campo_nome


func campos_posicao() -> CamposPosicao:
	return _posicao


func campos_material() -> CamposMaterial:
	return _material


func campos_cilindro() -> CamposCilindro:
	return _cilindro


func campos_mancal() -> CamposMancal:
	return _mancal


func campos_engrenagem() -> CamposEngrenagem:
	return _engrenagem


## Texto do aviso de recusa mostrado agora (vazio = sem aviso).
func texto_aviso() -> String:
	return _aviso.text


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
	_botoes.definir_pode_colar(_area != null and _area.tem())
	if p != null:
		if not _campo_nome.caixa().has_focus() and _campo_nome.texto() != p.nome:
			_campo_nome.definir(p.nome)
		_posicao.atualizar()
		_cilindro.atualizar()
		_mancal.atualizar()
		_engrenagem.atualizar()
		_material.atualizar()
		_ajustar_altura()


## Altura da rolagem = a do corpo inteiro, ou só o que cabe entre o topo do painel e a borda de baixo da tela.
func _ajustar_altura() -> void:
	var fixo: float = _coluna.get_combined_minimum_size().y - _rolagem.get_combined_minimum_size().y
	var natural: float = _corpo.get_combined_minimum_size().y
	var livre: float = get_viewport_rect().size.y - global_position.y - RESERVA_BAIXO - fixo - 2.0 * MARGEM
	var alvo: float = maxf(ALTURA_MIN_ROLAGEM, minf(natural, livre))
	if absf(_rolagem.custom_minimum_size.y - alvo) > 0.5:
		_rolagem.custom_minimum_size.y = alvo


func _ao_mudar_selecao() -> void:
	_mostrar_aviso("")
	atualizar()


func _ao_mudar_nome(texto: String) -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	if p != null:
		p.nome = texto
		_mostrar_aviso("")


func _ao_mudar_passo_posicao(metros: float) -> void:
	if _manipulador != null:
		_manipulador.passo_posicao = metros
	_mostrar_aviso("")


func _ao_mudar_passo_angulo(radianos: float) -> void:
	if _manipulador != null:
		_manipulador.passo_angulo = radianos
	_mostrar_aviso("")


func _mostrar_aviso(mensagem: String) -> void:
	_aviso.text = mensagem
	_aviso.visible = mensagem != ""


func _novo_texto(tamanho: int, cor: Color) -> Label:
	var t := Label.new()
	t.add_theme_font_size_override("font_size", tamanho)
	t.add_theme_color_override("font_color", cor)
	return t
