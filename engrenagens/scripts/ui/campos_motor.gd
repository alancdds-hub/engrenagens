class_name CamposMotor
extends VBoxContainer
## Bloco do motor no painel (parte 2.4-3): caixa “Motor ligado”. Outra peça esconde o bloco.
## Confere a cada quadro (desfazer muda a peça por fora). Sem foco: o teclado continua sendo do jogo.

## Emitido depois de o usuário marcar ou desmarcar; `campo` é o nome do passo no histórico.
signal mudou(campo: String)

var _selecao: Selecao
var _ligado: CheckBox


func _init(selecao: Selecao = null) -> void:
	_selecao = selecao
	name = "CamposMotor"
	visible = false
	_ligado = CheckBox.new()
	_ligado.text = "Motor ligado"
	_ligado.focus_mode = Control.FOCUS_NONE
	_ligado.add_theme_font_size_override("font_size", CamposMaterial.TAMANHO_FONTE - 2)
	for nome_cor in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		_ligado.add_theme_color_override(nome_cor, CamposMaterial.COR_ROTULO) # como a caixa da massa
	_ligado.toggled.connect(_ao_marcar)
	add_child(_ligado)


func _process(_delta: float) -> void:
	atualizar()


func caixa_ligado() -> CheckBox:
	return _ligado


func atualizar() -> void:
	var p: PecaMotor = _peca()
	visible = p != null
	if p != null:
		_ligado.set_pressed_no_signal(p.ligado)


func _peca() -> PecaMotor:
	return null if _selecao == null else _selecao.peca() as PecaMotor


func _ao_marcar(marcado: bool) -> void:
	var p: PecaMotor = _peca()
	if p == null or p.ligado == marcado:
		return
	p.ligado = marcado
	mudou.emit("estado")
