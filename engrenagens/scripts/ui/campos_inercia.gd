class_name CamposInercia
extends VBoxContainer
## Bloco do volante no painel (parte 2.2-3): massa e momento de inércia J, em cinza, só leitura.
## J = ½·m·r² (`Inercia.disco`), com a massa da peça (automática ou manual) e o raio do disco.
## Aparece só com um volante selecionado e confere a cada quadro (massa, raio e material mudam por fora).

const CASAS_MASSA: int = 3 # como o campo de massa do material
const ALGARISMOS_J: int = 5 # J vai de 1e-10 a 1e9 kg·m²: as casas acompanham o tamanho


## Campo só de leitura cujas casas podem mudar junto com o valor.
class Leitura extends CampoUnidade:
	func mostrar(valor: float, casas: int) -> void:
		if valor == valor_si() and casas == _casas:
			return # não reescreve o texto à toa (quem seleciona para copiar não perde a seleção)
		_casas = casas
		definir_si(valor)


## `Unidades` não tem kg·m² (J é só leitura e já está em SI): o número sai no formato pt-BR de lá, com a unidade.
class LeituraJ extends Leitura:
	func _mostrar() -> void:
		_mostrado = Unidades.formatar_numero(_valor_si, _casas) + " " + _unidade
		_caixa.text = _mostrado


var _selecao: Selecao
var _massa: Leitura
var _j: LeituraJ


func _init(selecao: Selecao = null) -> void:
	_selecao = selecao
	name = "CamposInercia"
	visible = false
	add_theme_constant_override("separation", 4)
	_massa = Leitura.new("Massa", "kg", CASAS_MASSA)
	_preparar(_massa)
	_j = LeituraJ.new("Inércia J", "kg·m²", ALGARISMOS_J)
	_preparar(_j)


func _process(_delta: float) -> void:
	atualizar()


func campo_massa() -> CampoUnidade:
	return _massa


func campo_j() -> CampoUnidade:
	return _j


## Copia o volante selecionado para os campos; sem volante, o bloco some.
func atualizar() -> void:
	var v: PecaVolante = null if _selecao == null else _selecao.peca() as PecaVolante
	visible = v != null
	if v == null:
		return
	var j: float = Inercia.disco(v.massa(), v.raio)
	_massa.mostrar(v.massa(), CASAS_MASSA)
	_j.mostrar(j, casas_de(j))


## Casas decimais para J aparecer com `ALGARISMOS_J` algarismos (0,18727; 0,000012 não vira "0").
static func casas_de(j: float) -> int:
	if not is_finite(j) or j <= 0.0:
		return 0
	return clampi(ALGARISMOS_J - 1 - floori(log(j) / log(10.0)), 0, 12)


func _preparar(campo: CampoUnidade) -> void:
	campo.definir_derivado(true, false)
	add_child(campo)
