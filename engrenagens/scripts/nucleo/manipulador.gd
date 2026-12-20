class_name Manipulador
extends Node3D
## Parte 1.4b-1: as setas dos eixos X, Y e Z desenhadas na peça selecionada (só visual: ainda não respondem ao
## mouse; arrastar a seta é a 1.4b-2) e o modo mover ou girar (teclas W e E, ligadas em `principal.gd`).
## No modo girar as setas somem (o anel de giro em Z vem na 1.4b-3).
##
## As setas ficam alinhadas com os eixos do MUNDO (X vermelho, Y verde, Z azul, as cores da grade), não com a
## rotação da peça: `Manipulacao.mover_por_eixo` mexe na posição do mundo. Este nó precisa ficar sob um pai sem
## transformação (a cena principal), porque `position` aqui é a posição do mundo.
## Cada seta tem comprimento 1 no próprio desenho e o nó inteiro é escalado: comprimento = 1,6 × raio de enquadre
## da peça (mínimo de 10 cm). Sem contorno, sem sombra, sem luz e por cima das peças (sem teste de profundidade).
## Não é uma `Peca`: não entra na lista de peças, nem na contagem “Peças: N”, nem no raio da seleção.

## Avisa quando o modo muda (só quando muda de verdade).
signal modo_mudou

enum Modo { MOVER, GIRAR }

const COR_X: Color = Color(0.90, 0.15, 0.15)
const COR_Y: Color = Color(0.20, 0.70, 0.20)
const COR_Z: Color = Color(0.15, 0.35, 0.95)
## Comprimento da seta = FATOR_COMPRIMENTO × raio de enquadre da peça, mas nunca menos que COMPRIMENTO_MIN (m).
const FATOR_COMPRIMENTO: float = 1.6
const COMPRIMENTO_MIN: float = 0.10
## Desenho de uma seta de comprimento 1: haste fina e ponta em cone (as medidas são frações do comprimento).
const FRACAO_PONTA: float = 0.22
const RAIO_HASTE: float = 0.025
const RAIO_PONTA: float = 0.07

var modo: Modo = Modo.MOVER

var _selecao: Selecao = null


func _init(selecao: Selecao = null) -> void:
	name = "Manipulador"
	visible = false
	_selecao = selecao
	_criar_seta("seta_x", COR_X, Vector3(0.0, 0.0, -90.0)) # o cilindro do Godot fica em Y; -90° em Z leva Y para +X
	_criar_seta("seta_y", COR_Y, Vector3.ZERO)
	_criar_seta("seta_z", COR_Z, Vector3(90.0, 0.0, 0.0)) # +90° em X leva Y para +Z
	if _selecao != null:
		_selecao.mudou.connect(atualizar)
	atualizar()


## Mostra as setas na peça selecionada (só no modo mover) e as leva para o centro e o tamanho certos.
## Chamada pelo sinal da seleção e a cada quadro (a peça pode ter se mexido).
func atualizar() -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	var mostrar: bool = p != null and modo == Modo.MOVER
	visible = mostrar
	if not mostrar:
		return
	position = p.centro_no_mundo()
	scale = Vector3.ONE * comprimento_para(p.raio_de_enquadre())


## Troca o modo (Modo.MOVER ou Modo.GIRAR). Valor inválido ou o mesmo modo: nada muda e nada é avisado.
func definir_modo(novo: int) -> void:
	if novo != Modo.MOVER and novo != Modo.GIRAR:
		return
	if novo == modo:
		return
	modo = novo as Modo
	atualizar()
	modo_mudou.emit()


## Ponta da seta do eixo `eixo` (0, 1 ou 2) no mundo, com o tamanho de agora. Eixo inválido: o centro das setas.
func ponta_no_mundo(eixo: int) -> Vector3:
	return position + direcao_do_eixo(eixo) * scale.x


## Comprimento da seta em m para uma peça de raio de enquadre dado (1,6 × raio, no mínimo 10 cm).
## Valor inválido (NaN, infinito, zero ou negativo) dá o mínimo.
static func comprimento_para(raio_de_enquadre: float) -> float:
	if not is_finite(raio_de_enquadre) or raio_de_enquadre <= 0.0:
		return COMPRIMENTO_MIN
	return maxf(COMPRIMENTO_MIN, raio_de_enquadre * FATOR_COMPRIMENTO)


## Direção da seta de um eixo (Manipulacao.EIXO_X, EIXO_Y, EIXO_Z). Eixo fora de 0 a 2: vetor zero.
static func direcao_do_eixo(eixo: int) -> Vector3:
	match eixo:
		Manipulacao.EIXO_X:
			return Vector3.RIGHT
		Manipulacao.EIXO_Y:
			return Vector3.UP
		Manipulacao.EIXO_Z:
			return Vector3.BACK
	return Vector3.ZERO


## Nome do modo para o texto da tela.
static func nome_do_modo(m: int) -> String:
	return "girar" if m == Modo.GIRAR else "mover"


func _criar_seta(nome: String, cor: Color, rotacao_graus: Vector3) -> void:
	var seta := Node3D.new()
	seta.name = nome
	seta.rotation_degrees = rotacao_graus
	add_child(seta)
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = true
	material.render_priority = 10
	var comprimento_haste: float = 1.0 - FRACAO_PONTA
	seta.add_child(_malha("haste", RAIO_HASTE, RAIO_HASTE, comprimento_haste, comprimento_haste * 0.5, material))
	seta.add_child(_malha("ponta", 0.0, RAIO_PONTA, FRACAO_PONTA, comprimento_haste + FRACAO_PONTA * 0.5, material))


## Cilindro (ou cone, com raio de cima 0) ao longo de Y, de altura `altura`, com o centro em y = `centro_y`.
func _malha(nome: String, raio_cima: float, raio_baixo: float, altura: float, centro_y: float, material: Material) -> MeshInstance3D:
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = raio_cima
	cilindro.bottom_radius = raio_baixo
	cilindro.height = altura
	cilindro.radial_segments = 12
	cilindro.rings = 1
	var no := MeshInstance3D.new()
	no.name = nome
	no.mesh = cilindro
	no.material_override = material
	no.position = Vector3(0.0, centro_y, 0.0)
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return no
