class_name CamposMaterial
extends VBoxContainer
## Campos de material e de massa da peça selecionada (parte 1.5-4).
## - Material: lista com os nomes de `Materiais`; escolher chama `Peca.definir_material` (a cor da peça acompanha).
## - Volume (L): derivado, cinza, sem digitação (vem da forma da peça; a base sem forma mostra 0).
## - Massa (kg): automática = densidade × volume, em cinza; digitar um valor ("2,5 kg", "500 g") passa para a manual
##   (cor normal), por `Peca.definir_massa_manual` (0,1 g a 1.000 t). A caixa "Massa automática" volta ao automático;
##   ao desligar, a manual começa igual à massa de agora (sem salto). Trocar o material com a massa manual não mexe nela.
## - `atualizar()` copia a peça para os campos (a peça pode ter mudado por fora); campo com foco ou lista aberta não é tocado.
## Só mexe na peça que está selecionada no momento da ação. Recusas saem pelo sinal `invalido`.

## Emitido depois de uma mudança aceita (material, massa ou modo da massa), não pelo `atualizar`.
signal mudou()
signal invalido(mensagem: String)

const COR_ROTULO: Color = Color(0.10, 0.12, 0.16)
const TAMANHO_FONTE: int = 18
const LARGURA_ROTULO: float = 100.0
const TEXTO_MASSA_FORA: String = "massa fora de 0,1 g a 1.000 t"

var _selecao: Selecao
var _nomes: Array[String] = []
var _lista: OptionButton
var _volume: CampoUnidade
var _massa: CampoUnidade
var _automatica: CheckBox
var _massa_derivada: int = -1 # -1 ainda não definido, 0 normal, 1 derivado (evita mexer no tema a cada quadro)


func _init(selecao: Selecao = null) -> void:
	_selecao = selecao
	name = "CamposMaterial"
	add_theme_constant_override("separation", 4)
	_nomes = Materiais.nomes()

	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 4)
	var rotulo := Label.new()
	rotulo.text = "Material"
	rotulo.custom_minimum_size.x = LARGURA_ROTULO
	rotulo.add_theme_font_size_override("font_size", TAMANHO_FONTE - 2)
	rotulo.add_theme_color_override("font_color", COR_ROTULO)
	linha.add_child(rotulo)
	_lista = OptionButton.new()
	_lista.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lista.focus_mode = Control.FOCUS_NONE # o teclado (W, E, Delete...) continua com a cena
	_lista.add_theme_font_size_override("font_size", TAMANHO_FONTE)
	for n in _nomes:
		_lista.add_item(n)
	_lista.item_selected.connect(_ao_escolher_material)
	linha.add_child(_lista)
	add_child(linha)

	_volume = CampoUnidade.new("Volume", "L", 3)
	_volume.definir_derivado(true, false)
	add_child(_volume)

	_massa = CampoUnidade.new("Massa", "kg", 3)
	_massa.definir_limites(Peca.MASSA_MIN, Peca.MASSA_MAX)
	_massa.mudou.connect(_ao_mudar_massa)
	_massa.invalido.connect(_ao_massa_invalida)
	add_child(_massa)

	_automatica = CheckBox.new()
	_automatica.text = "Massa automática"
	_automatica.button_pressed = true
	_automatica.focus_mode = Control.FOCUS_NONE
	_automatica.add_theme_font_size_override("font_size", TAMANHO_FONTE - 2)
	for nome_cor in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color", "font_disabled_color"]:
		_automatica.add_theme_color_override(nome_cor, COR_ROTULO) # legível em todos os estados (o tema padrão é claro)
	_automatica.toggled.connect(_ao_alternar_automatica)
	add_child(_automatica)


## Lista de materiais (para foco e testes).
func lista_material() -> OptionButton:
	return _lista


func campo_volume() -> CampoUnidade:
	return _volume


func campo_massa() -> CampoUnidade:
	return _massa


func caixa_automatica() -> CheckBox:
	return _automatica


## Escolhe o material pelo nome, como se a pessoa clicasse na lista. Devolve false (nada muda, com aviso) se o nome
## não está no catálogo ou se não há peça selecionada.
func escolher(nome_do_material: String) -> bool:
	var i: int = _nomes.find(nome_do_material)
	if i < 0:
		invalido.emit("material desconhecido")
		return false
	if _peca() == null:
		return false
	_lista.select(i)
	return _ao_escolher_material(i)


## Copia a peça selecionada para os campos.
func atualizar() -> void:
	var p: Peca = _peca()
	if p == null:
		return
	var i: int = _nomes.find(p.material)
	if i >= 0 and _lista.selected != i and not _lista.get_popup().visible:
		_lista.select(i)
	_copiar(_volume, p.volume())
	_mostrar_massa(p)


func _peca() -> Peca:
	return null if _selecao == null else _selecao.peca()


func _copiar(campo: CampoUnidade, valor: float) -> void:
	if campo.caixa().has_focus() or campo.valor_si() == valor:
		return
	campo.definir_si(valor)


## Massa: cor e caixa conforme o modo, e o número (automático acompanha material e forma).
func _mostrar_massa(p: Peca) -> void:
	var auto: bool = p.massa_automatica
	_automatica.set_pressed_no_signal(auto)
	var estado: int = 1 if auto else 0
	if _massa_derivada != estado:
		_massa_derivada = estado
		_massa.definir_derivado(auto, auto) # automática: cinza, mas digitar vale (passa para a manual)
	_copiar(_massa, p.massa())


func _ao_escolher_material(indice: int) -> bool:
	var p: Peca = _peca()
	if p == null:
		return false
	if indice < 0 or indice >= _nomes.size() or not p.definir_material(_nomes[indice]):
		var i: int = _nomes.find(p.material)
		if i >= 0:
			_lista.select(i)
		invalido.emit("material desconhecido")
		return false
	_mostrar_massa(p)
	mudou.emit()
	return true


func _ao_mudar_massa(kg: float) -> void:
	var p: Peca = _peca()
	if p == null:
		return
	if not p.definir_massa_manual(kg):
		_massa.definir_si(p.massa())
		invalido.emit(TEXTO_MASSA_FORA)
		return
	_mostrar_massa(p)
	mudou.emit()


## O campo fala dos limites com 3 casas ("de 0 kg a ..."); aqui a frase diz o intervalo certo.
func _ao_massa_invalida(mensagem: String) -> void:
	invalido.emit(TEXTO_MASSA_FORA if mensagem.begins_with("fora do limite") else mensagem)


func _ao_alternar_automatica(ligada: bool) -> void:
	var p: Peca = _peca()
	if p == null:
		return
	p.definir_massa_automatica(ligada)
	_mostrar_massa(p)
	mudou.emit()
