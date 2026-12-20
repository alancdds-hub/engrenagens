class_name CampoTexto
extends HBoxContainer
## Campo de texto com rótulo (parte 1.5-3): serve para o nome da peça. Mesma regra de foco do `CampoUnidade`:
## Enter ou perder o foco confirma, Esc desfaz, clique fora solta o foco. Só confirma texto editado.
## Texto vazio (só espaços) ou maior que `maximo` letras é recusado: volta ao último texto bom e avisa por `invalido`.
## `mudou(texto)` só sai quando o texto de fato mudou. `definir` (a peça mudou por fora) não emite `mudou`.

signal mudou(texto: String)
signal invalido(mensagem: String)

const COR_ROTULO: Color = Color(0.10, 0.12, 0.16)
const TAMANHO_FONTE: int = 18
const LARGURA_ROTULO: float = 100.0
const LARGURA_CAIXA: float = 140.0

var _maximo: int
var _texto: String = ""
var _erro: String = ""
var _rotulo: Label
var _caixa: LineEdit


func _init(rotulo: String = "", maximo: int = Peca.TAMANHO_MAX_NOME) -> void:
	_maximo = maximo
	name = "CampoTexto"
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
	_caixa.select_all_on_focus = true
	_caixa.add_theme_font_size_override("font_size", TAMANHO_FONTE)
	_caixa.text_submitted.connect(_ao_enviar)
	_caixa.focus_exited.connect(_ao_perder_foco)
	_caixa.gui_input.connect(_ao_tecla)
	add_child(_caixa)


## Texto confirmado (o que vale para a peça).
func texto() -> String:
	return _texto


## Último erro (vazio se a última confirmação deu certo).
func ultimo_erro() -> String:
	return _erro


## A caixa de texto (para foco e testes).
func caixa() -> LineEdit:
	return _caixa


## Põe um texto vindo de fora. Não emite `mudou`.
func definir(texto_novo: String) -> void:
	_texto = texto_novo
	_erro = ""
	_caixa.text = _texto


## Digita e confirma de uma vez (como Enter). Devolve false se foi recusado.
func digitar(texto_novo: String) -> bool:
	_caixa.text = texto_novo
	return confirmar()


## Confirma o texto da caixa. Sem edição: nada. Vazio ou longo demais: volta ao último bom e emite `invalido`.
func confirmar() -> bool:
	var t: String = _caixa.text
	if t == _texto:
		return true
	var limpo: String = t.strip_edges()
	if limpo.is_empty():
		return _recusar("o nome não pode ficar vazio")
	if limpo.length() > _maximo:
		return _recusar("nome longo demais (máximo %d letras)" % _maximo)
	_erro = ""
	var mudou_texto: bool = limpo != _texto
	_texto = limpo
	_caixa.text = _texto
	if mudou_texto:
		mudou.emit(_texto)
	return true


## Desfaz a digitação e larga o foco.
func cancelar() -> void:
	_caixa.text = _texto
	_soltar_foco()


func _recusar(mensagem: String) -> bool:
	_erro = mensagem
	_caixa.text = _texto
	invalido.emit(mensagem)
	return false


func _soltar_foco() -> void:
	if _caixa.has_focus():
		_caixa.release_focus()


func _ao_enviar(_texto_enviado: String) -> void:
	confirmar()
	_soltar_foco()


func _ao_perder_foco() -> void:
	confirmar()


func _ao_tecla(evento: InputEvent) -> void:
	var k := evento as InputEventKey
	if k != null and k.pressed and k.keycode == KEY_ESCAPE:
		cancelar()
		_caixa.accept_event()


## Clique fora da caixa com ela em foco: solta o foco (o que confirma). O clique segue o caminho normal.
func _input(evento: InputEvent) -> void:
	if not _caixa.has_focus():
		return
	var b := evento as InputEventMouseButton
	if b == null or not b.pressed:
		return
	if not _caixa.get_global_rect().has_point(b.position):
		_caixa.release_focus()
