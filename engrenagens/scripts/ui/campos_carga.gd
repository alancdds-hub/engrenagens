class_name CamposCarga
extends VBoxContainer
## Carga e freio da peça que gira (parte 2.5-3). A carga proporcional é digitada como o torque a 1.000 rpm
## (k = torque / ω a 1.000 rpm). Outra peça esconde o bloco. Confere a cada quadro (desfazer muda a peça por fora).

## A peça mudou; `campo` é o nome do passo no histórico.
signal mudou(campo: String)
## Começo ou fim de uma edição: o passo do desfazer fecha aqui.
signal passo_fechado
signal invalido(mensagem: String)

const RPM_REF: float = 1000.0 * Unidades.RPM # rad/s
const CASAS: int = 3

var _selecao: Selecao
var _carga: CampoUnidade
var _por_rpm: CampoUnidade
var _texto_freio: Label
var _freio: HSlider
var _arrastando: bool = false


func _init(selecao: Selecao = null) -> void:
	_selecao = selecao
	name = "CamposCarga"
	visible = false
	add_theme_constant_override("separation", 4)
	_texto("Carga (contra o giro)")
	_carga = _campo("Constante", "carga", 1.0)
	_por_rpm = _campo("A 1.000 rpm", "carga_k", RPM_REF)
	_texto_freio = _texto("")
	_freio = HSlider.new()
	_freio.max_value = 100.0
	_freio.step = 1.0
	_freio.scrollable = false # a roda do mouse rola o painel, não mexe no freio
	_freio.focus_mode = Control.FOCUS_NONE
	_freio.custom_minimum_size.y = 24.0
	var trilho := StyleBoxFlat.new()
	trilho.bg_color = PainelPropriedades.COR_BORDA
	trilho.content_margin_top = 3.0
	trilho.content_margin_bottom = 3.0
	_freio.add_theme_stylebox_override("slider", trilho)
	_freio.drag_started.connect(_ao_comecar)
	_freio.drag_ended.connect(_ao_terminar)
	_freio.value_changed.connect(_ao_frear)
	add_child(_freio)


func _process(_delta: float) -> void:
	atualizar()


func campo_carga() -> CampoUnidade:
	return _carga


func campo_por_rpm() -> CampoUnidade:
	return _por_rpm


func controle_freio() -> HSlider:
	return _freio


func texto_freio() -> String:
	return _texto_freio.text


func atualizar() -> void:
	var p: PecaGiratoria = _peca()
	visible = p != null
	if p == null:
		return
	_copiar(_carga, p.carga)
	_copiar(_por_rpm, p.carga_k * RPM_REF)
	_freio.set_value_no_signal(p.freio * 100.0)
	_texto_freio.text = "Freio: %s%% (%s)" % [Unidades.formatar_numero(p.freio * 100.0, 0),
		Unidades.formatar(p.freio * PecaGiratoria.FREIO_MAX, "N·m", 1)]


func _peca() -> PecaGiratoria:
	return null if _selecao == null else _selecao.peca() as PecaGiratoria


func _texto(texto: String) -> Label:
	var t := Label.new()
	t.text = texto
	t.add_theme_font_size_override("font_size", 14)
	t.add_theme_color_override("font_color", CampoUnidade.COR_ROTULO)
	add_child(t)
	return t


## `por` leva o torque digitado ao valor guardado na peça: guardado = torque / por.
func _campo(rotulo: String, campo: String, por: float) -> CampoUnidade:
	var c := CampoUnidade.new(rotulo, "N·m", CASAS)
	c.definir_limites(0.0, PecaGiratoria.CARGA_MAX)
	c.mudou.connect(_ao_digitar.bind(campo, por))
	c.invalido.connect(_ao_invalido)
	add_child(c)
	return c


func _copiar(campo: CampoUnidade, valor: float) -> void:
	if not campo.caixa().has_focus() and campo.valor_si() != valor:
		campo.definir_si(valor)


func _ao_digitar(torque: float, campo: String, por: float) -> void:
	var p: PecaGiratoria = _peca()
	if p == null:
		return
	passo_fechado.emit()
	if p.definir(campo, torque / por):
		mudou.emit("carga" if campo == "carga" else "carga por rpm")
	passo_fechado.emit()


## O arrasto inteiro do freio é um passo só.
func _ao_comecar() -> void:
	_arrastando = true
	passo_fechado.emit()


func _ao_terminar(_mudou_valor: bool) -> void:
	_arrastando = false
	passo_fechado.emit()


func _ao_frear(porcento: float) -> void:
	var p: PecaGiratoria = _peca()
	if p == null or not p.definir("freio", porcento / 100.0):
		return
	mudou.emit("freio")
	if not _arrastando:
		passo_fechado.emit()


func _ao_invalido(mensagem: String) -> void:
	invalido.emit("carga fora de 0 a 1.000 N·m" if mensagem.begins_with("fora do limite") else mensagem)
