class_name CampoUnidade
extends HBoxContainer
## Campo de edição com unidade (parte 1.5-2): rótulo + caixa de texto. Mostra o valor em pt-BR na unidade da tela
## ("2,5 kg"), aceita o que a pessoa digita ("2,5", "2500 g", "1.234,5 g") por `Unidades.ler` e guarda o valor em SI.
## - Confirma com Enter ou ao perder o foco; Esc desfaz a digitação. Entrada inválida volta ao último valor bom e
##   avisa pelo sinal `invalido` (o texto do erro também fica em `ultimo_erro()`).
## - `mudou(valor_si)` só sai quando o valor de fato mudou. `definir_si` (a peça mudou por fora) NÃO emite `mudou`.
## - Só confirma se o texto foi editado: entrar no campo e sair sem digitar não troca o valor (o texto mostrado é
##   arredondado em `casas`, e reler esse texto perderia casas do valor verdadeiro).
## - Foco: uma caixa com foco prende o teclado (W, E, F, Espaço). Ela larga com Enter, Esc ou clique fora dela
##   (clicar na cena 3D não tira o foco sozinho, por isso `_input` solta o foco no clique fora).
## - Limites (1.5-3): `definir_limites(min_si, max_si)`; valor fora deles é recusado como entrada inválida.
## - Derivado (1.5-3/1.5-4): `definir_derivado(true)` pinta o texto de cinza (valor calculado, não digitado); com
##   `editavel` falso a caixa não aceita digitação.
## Os campos entram em `PainelPropriedades.corpo()` nas partes 1.5-3 a 1.5-5.

signal mudou(valor_si: float)
signal invalido(mensagem: String)

const COR_ROTULO: Color = Color(0.10, 0.12, 0.16)
const TAMANHO_FONTE: int = 18
const LARGURA_ROTULO: float = 100.0
const LARGURA_CAIXA: float = 140.0
## Texto de valor calculado. A caixa editável do tema padrão é escura sobre o painel claro: texto cinza claro nela;
## a caixa só de leitura é clara: texto cinza escuro nela.
const COR_DERIVADO: Color = Color(0.80, 0.83, 0.90)
const COR_DERIVADO_FIXO: Color = Color(0.22, 0.25, 0.32)

var _unidade: String
var _casas: int
var _valor_si: float = 0.0
var _mostrado: String = ""
var _erro: String = ""
var _minimo: float = -INF
var _maximo: float = INF
var _rotulo: Label
var _caixa: LineEdit


func _init(rotulo: String = "", unidade: String = "", casas: int = 2) -> void:
	_unidade = unidade
	_casas = casas
	name = "CampoUnidade"
	add_theme_constant_override("separation", 4)

	_rotulo = Label.new()
	_rotulo.text = rotulo
	_rotulo.custom_minimum_size.x = LARGURA_ROTULO
	_rotulo.add_theme_font_size_override("font_size", TAMANHO_FONTE - 2)
	_rotulo.add_theme_color_override("font_color", COR_ROTULO)
	add_child(_rotulo)

	_caixa = LineEdit.new()
	_caixa.custom_minimum_size.x = LARGURA_CAIXA
	_caixa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_caixa.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_caixa.select_all_on_focus = true
	_caixa.add_theme_font_size_override("font_size", TAMANHO_FONTE)
	_caixa.text_submitted.connect(_ao_enviar)
	_caixa.focus_exited.connect(_ao_perder_foco)
	_caixa.gui_input.connect(_ao_tecla)
	add_child(_caixa)
	_mostrar()


## Limites aceitos (em SI, inclusive). Vale só para o que a pessoa digita; `definir_si` de fora não confere.
func definir_limites(minimo_si: float, maximo_si: float) -> void:
	_minimo = minimo_si
	_maximo = maximo_si


## Derivado = valor calculado (cinza). `editavel` falso: a caixa não aceita digitação. Derivado e editável: o texto é
## cinza mas digitar vale (ex.: massa automática; digitar passa para a manual).
func definir_derivado(derivado: bool, editavel: bool = false) -> void:
	var cor: Color = COR_DERIVADO if editavel else COR_DERIVADO_FIXO
	for nome_cor in ["font_color", "font_uneditable_color", "font_selected_color"]:
		if derivado:
			_caixa.add_theme_color_override(nome_cor, cor)
		else:
			_caixa.remove_theme_color_override(nome_cor)
	_caixa.editable = editavel or not derivado


## Valor atual em SI (o que a simulação usa).
func valor_si() -> float:
	return _valor_si


## Unidade da tela deste campo (ex.: "kg").
func unidade() -> String:
	return _unidade


## Texto que está na caixa agora (pode ser uma digitação ainda não confirmada).
func texto() -> String:
	return _caixa.text


## Último erro de leitura ("" se a última confirmação deu certo).
func ultimo_erro() -> String:
	return _erro


## A caixa de texto (para foco e testes).
func caixa() -> LineEdit:
	return _caixa


## Põe um valor vindo de fora (peça selecionada, desfazer). Não emite `mudou`. NaN e infinito são ignorados
## (devolve false e nada muda).
func definir_si(valor_si: float) -> bool:
	if not is_finite(valor_si):
		return false
	_valor_si = valor_si
	_erro = ""
	_mostrar()
	return true


## Digita e confirma de uma vez (como Enter). Devolve true se o texto foi aceito, false se foi rejeitado.
func digitar(texto_novo: String) -> bool:
	_caixa.text = texto_novo
	return confirmar()


## Confirma o texto da caixa. Sem edição: não faz nada. Válido: guarda o valor, reformata e emite `mudou` se o
## valor mudou. Inválido: volta ao último valor bom e emite `invalido`. Devolve false só no inválido.
func confirmar() -> bool:
	var t: String = _caixa.text
	if t == _mostrado:
		return true
	var r: Dictionary = Unidades.ler(t, _unidade)
	if not r["ok"]:
		_erro = r["erro"]
		_caixa.text = _mostrado
		invalido.emit(_erro)
		return false
	var novo: float = r["si"]
	if novo < _minimo or novo > _maximo:
		_erro = "fora do limite (de %s a %s)" % [Unidades.formatar(_minimo, _unidade, _casas), Unidades.formatar(_maximo, _unidade, _casas)]
		_caixa.text = _mostrado
		invalido.emit(_erro)
		return false
	_erro = ""
	var mudou_valor: bool = novo != _valor_si
	_valor_si = novo
	_mostrar()
	if mudou_valor:
		mudou.emit(novo)
	return true


## Desfaz a digitação (volta ao texto mostrado) e larga o foco.
func cancelar() -> void:
	_caixa.text = _mostrado
	_soltar_foco()


func _mostrar() -> void:
	_mostrado = Unidades.formatar(_valor_si, _unidade, _casas)
	_caixa.text = _mostrado


func _soltar_foco() -> void:
	if _caixa.has_focus():
		_caixa.release_focus()


func _ao_enviar(_texto: String) -> void:
	confirmar()
	_soltar_foco()


func _ao_perder_foco() -> void:
	confirmar()


func _ao_tecla(evento: InputEvent) -> void:
	var k := evento as InputEventKey
	if k != null and k.pressed and k.keycode == KEY_ESCAPE:
		cancelar()
		_caixa.accept_event()


## Clique fora da caixa enquanto ela tem foco: solta o foco (o que confirma a digitação). O clique segue o caminho
## normal (pode selecionar uma peça); só o foco é solto.
func _input(evento: InputEvent) -> void:
	if not _caixa.has_focus():
		return
	var b := evento as InputEventMouseButton
	if b == null or not b.pressed:
		return
	if not _caixa.get_global_rect().has_point(b.position):
		_caixa.release_focus()
