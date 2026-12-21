class_name CamposMancal
extends VBoxContainer
## Atrito do mancal selecionado (parte 2.1-5): viscoso (N·m·s/rad) e seco (N·m), de 0 a 1.000. Ainda sem efeito.
## Valor recusado volta ao anterior, com aviso em `invalido`. Outra peça que não seja mancal esconde o bloco.

## Emitido depois de um valor aceito; `campo` é o nome do passo no histórico.
signal mudou(campo: String)
signal invalido(mensagem: String)

const CASAS: int = 6
const LARGURA_ROTULO: float = 70.0 # menor que o padrão: "N·m·s/rad" precisa de caixa larga
const TEXTO_VISCOSO_FORA: String = "atrito viscoso fora de 0 a 1.000 N·m·s/rad"
const TEXTO_SECO_FORA: String = "atrito seco fora de 0 a 1.000 N·m"

var _selecao: Selecao
var _viscoso: CampoUnidade
var _seco: CampoUnidade


func _init(selecao: Selecao = null) -> void:
	_selecao = selecao
	name = "CamposMancal"
	add_theme_constant_override("separation", 4)
	_texto("Atrito do mancal (sem efeito ainda)", 14)
	_viscoso = _campo("Viscoso", "N·m·s/rad", TEXTO_VISCOSO_FORA)
	_viscoso.mudou.connect(_ao_mudar.bind(true))
	_seco = _campo("Seco", "N·m", TEXTO_SECO_FORA)
	_seco.mudou.connect(_ao_mudar.bind(false))


func campo_viscoso() -> CampoUnidade:
	return _viscoso


func campo_seco() -> CampoUnidade:
	return _seco


## Copia o mancal selecionado para os campos (campo com foco não é tocado).
func atualizar() -> void:
	var p: PecaMancal = _peca()
	visible = p != null
	if p == null:
		return
	_copiar(_viscoso, p.atrito_viscoso)
	_copiar(_seco, p.atrito_seco)


func _peca() -> PecaMancal:
	return null if _selecao == null else _selecao.peca() as PecaMancal


func _texto(texto: String, tamanho: int) -> void:
	var t := Label.new()
	t.text = texto
	t.add_theme_font_size_override("font_size", tamanho)
	t.add_theme_color_override("font_color", CampoUnidade.COR_ROTULO)
	add_child(t)


func _campo(rotulo: String, unidade: String, fora: String) -> CampoUnidade:
	var c := CampoUnidade.new(rotulo, unidade, CASAS)
	(c.get_child(0) as Label).custom_minimum_size.x = LARGURA_ROTULO
	c.definir_limites(0.0, PecaMancal.ATRITO_MAX)
	c.invalido.connect(_ao_invalido.bind(fora))
	add_child(c)
	return c


func _copiar(campo: CampoUnidade, valor: float) -> void:
	if campo.caixa().has_focus() or campo.valor_si() == valor:
		return
	campo.definir_si(valor)


func _ao_mudar(valor: float, viscoso: bool) -> void:
	var p: PecaMancal = _peca()
	if p == null:
		return
	# Os limites do campo já são os da peça.
	if viscoso:
		p.definir_atrito_viscoso(valor)
		mudou.emit("atrito viscoso")
	else:
		p.definir_atrito_seco(valor)
		mudou.emit("atrito seco")


func _ao_invalido(mensagem: String, fora: String) -> void:
	invalido.emit(fora if mensagem.begins_with("fora do limite") else mensagem)
