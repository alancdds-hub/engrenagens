class_name CamposCilindro
extends VBoxContainer
## Campos das medidas do cilindro selecionado (parte 1.5-5): raio e comprimento em m (aceita "15 cm", "150 mm"),
## de 1 mm a 10 m (os limites são os de `PecaCilindro`). Valor fora deles volta ao anterior, com aviso em `invalido`.
## - A peça redesenha a malha e o contorno; volume e massa automática (`CamposMaterial`) e setas e anel
##   (`Manipulador`) leem a peça a cada quadro. O centro da peça não se move.
## - `atualizar()` copia a peça para os campos (campo com foco não é tocado). Outra peça que não seja cilindro
##   esconde o bloco.
## - No volante (2.2-1) o comprimento aparece como “Espessura”.

## Emitido depois de uma medida aceita, não pelo `atualizar`.
signal mudou()
signal invalido(mensagem: String)

const TEXTO_RAIO_FORA: String = "raio fora de 1 mm a 10 m"
const TEXTO_COMPRIMENTO_FORA: String = "comprimento fora de 1 mm a 10 m"
const TEXTO_ESPESSURA_FORA: String = "espessura fora de 1 mm a 10 m"

var _selecao: Selecao
var _raio: CampoUnidade
var _comprimento: CampoUnidade


func _init(selecao: Selecao = null) -> void:
	_selecao = selecao
	name = "CamposCilindro"
	add_theme_constant_override("separation", 4)

	_raio = CampoUnidade.new("Raio", "m", 3)
	_raio.definir_limites(PecaCilindro.RAIO_MIN, PecaCilindro.RAIO_MAX)
	_raio.mudou.connect(_ao_mudar_raio)
	_raio.invalido.connect(_ao_invalido.bind(TEXTO_RAIO_FORA))
	add_child(_raio)

	_comprimento = CampoUnidade.new("Comprimento", "m", 3)
	_comprimento.definir_limites(PecaCilindro.COMPRIMENTO_MIN, PecaCilindro.COMPRIMENTO_MAX)
	_comprimento.mudou.connect(_ao_mudar_comprimento)
	_comprimento.invalido.connect(_ao_invalido.bind(TEXTO_COMPRIMENTO_FORA))
	add_child(_comprimento)


func campo_raio() -> CampoUnidade:
	return _raio


func campo_comprimento() -> CampoUnidade:
	return _comprimento


## Copia o cilindro selecionado para os campos.
func atualizar() -> void:
	var p: PecaCilindro = _peca()
	visible = p != null
	if p == null:
		return
	# O primeiro filho de `CampoUnidade` é o rótulo.
	(_comprimento.get_child(0) as Label).text = "Espessura" if p is PecaVolante else "Comprimento"
	_copiar(_raio, p.raio)
	_copiar(_comprimento, p.comprimento)


func _peca() -> PecaCilindro:
	return null if _selecao == null else _selecao.peca() as PecaCilindro


func _copiar(campo: CampoUnidade, valor: float) -> void:
	if campo.caixa().has_focus() or campo.valor_si() == valor:
		return
	campo.definir_si(valor)


func _ao_mudar_raio(metros: float) -> void:
	var p: PecaCilindro = _peca()
	if p == null:
		return
	if not p.definir_raio(metros):
		_raio.definir_si(p.raio)
		invalido.emit(TEXTO_RAIO_FORA)
		return
	mudou.emit()


func _ao_mudar_comprimento(metros: float) -> void:
	var p: PecaCilindro = _peca()
	if p == null:
		return
	if not p.definir_comprimento(metros):
		_comprimento.definir_si(p.comprimento)
		invalido.emit(TEXTO_COMPRIMENTO_FORA)
		return
	mudou.emit()


## O campo fala dos limites em m; aqui a frase diz de qual medida é o erro.
func _ao_invalido(mensagem: String, fora: String) -> void:
	if fora == TEXTO_COMPRIMENTO_FORA and _peca() is PecaVolante:
		fora = TEXTO_ESPESSURA_FORA
	invalido.emit(fora if mensagem.begins_with("fora do limite") else mensagem)
