class_name CamposEngrenagem
extends VBoxContainer
## Diâmetros e passo da engrenagem selecionada (parte 3.1-5): primitivo, externo, de base, de raiz e passo, em mm,
## em cinza, só leitura. As contas são de `GeometriaEngrenagem`. Outra peça que não seja engrenagem esconde o bloco.

const CASAS: int = 3

var _selecao: Selecao
var _primitivo: CampoUnidade
var _externo: CampoUnidade
var _base: CampoUnidade
var _raiz: CampoUnidade
var _passo: CampoUnidade


func _init(selecao: Selecao = null) -> void:
	_selecao = selecao
	name = "CamposEngrenagem"
	visible = false
	add_theme_constant_override("separation", 4)
	var titulo := Label.new()
	titulo.text = "Diâmetros e passo"
	titulo.add_theme_font_size_override("font_size", 14)
	titulo.add_theme_color_override("font_color", CampoUnidade.COR_ROTULO)
	add_child(titulo)
	_primitivo = _campo("Primitivo")
	_externo = _campo("Externo")
	_base = _campo("Base")
	_raiz = _campo("Raiz")
	_passo = _campo("Passo")


func campo_primitivo() -> CampoUnidade:
	return _primitivo


func campo_externo() -> CampoUnidade:
	return _externo


func campo_base() -> CampoUnidade:
	return _base


func campo_raiz() -> CampoUnidade:
	return _raiz


func campo_passo() -> CampoUnidade:
	return _passo


## Copia a engrenagem selecionada para os campos.
func atualizar() -> void:
	var p: PecaEngrenagem = null if _selecao == null else _selecao.peca() as PecaEngrenagem
	visible = p != null
	if p == null:
		return
	_copiar(_primitivo, GeometriaEngrenagem.diametro_primitivo(p.modulo, p.dentes))
	_copiar(_externo, GeometriaEngrenagem.diametro_externo(p.modulo, p.dentes))
	_copiar(_base, GeometriaEngrenagem.diametro_base(p.modulo, p.dentes, p.angulo_pressao))
	_copiar(_raiz, GeometriaEngrenagem.diametro_raiz(p.modulo, p.dentes))
	_copiar(_passo, GeometriaEngrenagem.passo(p.modulo))


func _campo(rotulo: String) -> CampoUnidade:
	var c := CampoUnidade.new(rotulo, "mm", CASAS)
	c.definir_derivado(true, false)
	add_child(c)
	return c


## Só reescreve quando o valor muda (quem seleciona o texto para copiar não perde a seleção).
func _copiar(campo: CampoUnidade, valor: float) -> void:
	if campo.valor_si() != valor:
		campo.definir_si(valor)
