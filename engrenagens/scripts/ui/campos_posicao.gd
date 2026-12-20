class_name CamposPosicao
extends VBoxContainer
## Campos de posição, giro e passos da peça selecionada (parte 1.5-3). X, Y e Z em m (aceita "25 cm"), giro em Z em °,
## e dois campos de passo: de posição (cm) e de giro (°). Passo 0 = sem encaixe.
## - O valor digitado passa por `Manipulacao` (posição: `encaixar`; giro: `girar_em_z`), como o arrasto: o campo
##   mostra o valor já encaixado. Fora de ±`Peca.LIMITE_POSICAO` é recusado (aviso por `invalido`).
## - Giro só se `Manipulacao.pode_girar(tipo, EIXO_Z)`; senão o campo fica cinza e fechado.
## - Os passos não pertencem à peça: valem para o painel e para o `Manipulador` (sinais `passo_*_mudou`).
## - `atualizar()` copia a peça para os campos (a peça pode ter sido movida pelo arrasto); campo com foco não é tocado.
## Só mexe na peça que está selecionada no momento da confirmação.

signal invalido(mensagem: String)
signal passo_posicao_mudou(metros: float)
signal passo_angulo_mudou(radianos: float)

const PASSO_POSICAO_MAX: float = 1.0 # m
const PASSO_ANGULO_MAX: float = PI # rad (180°)

var _selecao: Selecao
var _passo_posicao: float = Manipulacao.PASSO_POSICAO_PADRAO
var _passo_angulo: float = Manipulacao.PASSO_ANGULO_PADRAO
var _eixos: Array[CampoUnidade] = []
var _giro: CampoUnidade
var _campo_passo_posicao: CampoUnidade
var _campo_passo_angulo: CampoUnidade


func _init(selecao: Selecao = null) -> void:
	_selecao = selecao
	name = "CamposPosicao"
	add_theme_constant_override("separation", 4)
	for i in 3:
		var c := CampoUnidade.new(["X", "Y", "Z"][i], "m", 3)
		c.definir_limites(-Peca.LIMITE_POSICAO, Peca.LIMITE_POSICAO)
		c.mudou.connect(_ao_mudar_posicao.bind(i))
		c.invalido.connect(func(m: String) -> void: invalido.emit(m))
		_eixos.append(c)
		add_child(c)
	_giro = CampoUnidade.new("Giro Z", "°", 1)
	_giro.definir_limites(-Peca.LIMITE_ROTACAO, Peca.LIMITE_ROTACAO)
	_giro.mudou.connect(_ao_mudar_giro)
	_giro.invalido.connect(func(m: String) -> void: invalido.emit(m))
	add_child(_giro)

	_campo_passo_posicao = CampoUnidade.new("Passo mover", "cm", 2)
	_campo_passo_posicao.definir_limites(0.0, PASSO_POSICAO_MAX)
	_campo_passo_posicao.definir_si(_passo_posicao)
	_campo_passo_posicao.mudou.connect(_ao_mudar_passo_posicao)
	_campo_passo_posicao.invalido.connect(func(m: String) -> void: invalido.emit(m))
	add_child(_campo_passo_posicao)
	_campo_passo_angulo = CampoUnidade.new("Passo giro", "°", 2)
	_campo_passo_angulo.definir_limites(0.0, PASSO_ANGULO_MAX)
	_campo_passo_angulo.definir_si(_passo_angulo)
	_campo_passo_angulo.mudou.connect(_ao_mudar_passo_angulo)
	_campo_passo_angulo.invalido.connect(func(m: String) -> void: invalido.emit(m))
	add_child(_campo_passo_angulo)


## Campo de posição do eixo `eixo` (`Manipulacao.EIXO_X`, `EIXO_Y` ou `EIXO_Z`).
func campo_eixo(eixo: int) -> CampoUnidade:
	return _eixos[eixo]


func campo_giro() -> CampoUnidade:
	return _giro


func campo_passo_posicao() -> CampoUnidade:
	return _campo_passo_posicao


func campo_passo_angulo() -> CampoUnidade:
	return _campo_passo_angulo


## Passo de posição em m (0 = sem encaixe) e de giro em rad (0 = sem encaixe).
func passo_posicao() -> float:
	return _passo_posicao


func passo_angulo() -> float:
	return _passo_angulo


## Copia a peça selecionada para os campos (os que não estão em foco).
func atualizar() -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	if p == null:
		return
	for i in 3:
		_copiar(_eixos[i], p.position[i])
	_copiar(_giro, p.rotation.z)
	var gira: bool = Manipulacao.pode_girar(p.tipo, Manipulacao.EIXO_Z)
	_giro.definir_derivado(not gira, false)


func _copiar(campo: CampoUnidade, valor: float) -> void:
	if campo.caixa().has_focus() or campo.valor_si() == valor:
		return
	campo.definir_si(valor)


func _ao_mudar_posicao(valor: float, eixo: int) -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	if p == null:
		return
	var novo: float = Manipulacao.encaixar(valor, _passo_posicao)
	if not is_finite(novo) or absf(novo) > Peca.LIMITE_POSICAO:
		_eixos[eixo].definir_si(p.position[eixo])
		invalido.emit("posição fora do limite (±%s)" % Unidades.formatar(Peca.LIMITE_POSICAO, "m", 0))
		return
	var pos: Vector3 = p.position
	pos[eixo] = novo
	p.position = pos
	_eixos[eixo].definir_si(p.position[eixo])


func _ao_mudar_giro(valor: float) -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	if p == null:
		return
	if not Manipulacao.pode_girar(p.tipo, Manipulacao.EIXO_Z):
		_giro.definir_si(p.rotation.z)
		invalido.emit("esta peça não gira em Z")
		return
	var rot: Vector3 = p.rotation
	rot.z = Manipulacao.girar_em_z(0.0, valor, _passo_angulo)
	p.rotation = rot
	_giro.definir_si(p.rotation.z)


func _ao_mudar_passo_posicao(valor: float) -> void:
	_passo_posicao = valor
	passo_posicao_mudou.emit(valor)


func _ao_mudar_passo_angulo(valor: float) -> void:
	_passo_angulo = valor
	passo_angulo_mudou.emit(valor)
