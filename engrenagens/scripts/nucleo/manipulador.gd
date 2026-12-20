class_name Manipulador
extends Node3D
## Parte 1.4b-1: as setas dos eixos X, Y e Z desenhadas na peça selecionada e o modo mover ou girar (teclas W e E,
## ligadas em `principal.gd`). No modo girar as setas somem.
## Parte 1.4b-3: no modo girar aparece o anel de giro em Z (`anel_z`), só visual: um toro no plano XY do mundo (gira em
## torno de Z), em volta do centro da peça, do tamanho do comprimento das setas, por cima de tudo. Anéis de X e Y não
## existem (`Manipulacao.pode_girar` recusa X e Y para peça de transmissão).
## Parte 1.4b-4: arrastar o anel gira a peça em Z (`iniciar_giro`, `girar`, `terminar_giro`; a conta fica em `GiroEmZ`),
## em passos de `passo_angulo` (5°). Como as setas, o anel é só malha: o clique é uma conta do raio contra o plano dele.
## `visible` do manipulador vale “há algo desenhado” (setas no modo mover ou anel no modo girar); quem quer saber
## de cada parte usa `setas_visiveis()` e `anel_visivel()`.
## Parte 1.4b-2: arrastar uma seta move a peça por aquele eixo (`iniciar_arrasto`, `arrastar`, `terminar_arrasto`),
## com `Manipulacao.mover_por_eixo` (encaixe de `passo_posicao`, 1 cm). As setas são só malhas, sem colisão: o clique
## nelas é uma conta do raio contra cada seta (`eixo_no_raio`). Quem chama (`principal.gd`) tenta a seta ANTES da seleção.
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
## Anel de giro (comprimento da seta = 1): raio da linha central do tubo e raio do tubo. Azul perto do da seta Z,
## mas de outro tom (os testes contam as setas pela cor; o anel não pode entrar nessa conta nem na do contorno amarelo).
const COR_ANEL: Color = Color(0.30, 0.60, 1.0)
const RAIO_ANEL: float = 1.0
const RAIO_TUBO_ANEL: float = 0.03

## Parte clicável da seta: começa em 20% do comprimento (perto do centro as três se misturam, e o clique no centro
## da peça tem que continuar sendo da seleção) e vai até a ponta.
const INICIO_CLIQUE: float = 0.2
## Seta quase apontando para a câmera (cosseno do ângulo entre o raio e o eixo acima disto, uns 11°): não dá para
## arrastar por ela (o movimento do mouse quase não projeta no eixo), então ela não pega o clique.
const COSSENO_PARALELO: float = 0.98

var modo: Modo = Modo.MOVER
## Passo do encaixe da posição ao arrastar, em m (0 = sem encaixe). A tela para editar vem na 1.5-3.
var passo_posicao: float = Manipulacao.PASSO_POSICAO_PADRAO
## Passo do encaixe do giro em Z ao arrastar o anel, em rad (0 = sem encaixe). A tela para editar vem na 1.5-3.
var passo_angulo: float = Manipulacao.PASSO_ANGULO_PADRAO
## Há um arrasto em andamento (clique numa seta, mouse ainda apertado).
var arrastando: bool = false
## Há um giro em andamento (clique no anel, mouse ainda apertado).
var girando: bool:
	get:
		return _giro.ativo

var _selecao: Selecao = null
var _giro: GiroEmZ = GiroEmZ.new()
var _setas: Array[Node3D] = []
var _anel: MeshInstance3D = null
var _mostrando_setas: bool = false
var _mostrando_anel: bool = false
var _eixo_arrasto: int = -1
var _peca_arrasto: Peca = null
var _posicao_inicial: Vector3 = Vector3.ZERO
var _ponto_da_linha: Vector3 = Vector3.ZERO
var _parametro_inicial: float = 0.0


func _init(selecao: Selecao = null) -> void:
	name = "Manipulador"
	visible = false
	_selecao = selecao
	_criar_seta("seta_x", COR_X, Vector3(0.0, 0.0, -90.0)) # o cilindro do Godot fica em Y; -90° em Z leva Y para +X
	_criar_seta("seta_y", COR_Y, Vector3.ZERO)
	_criar_seta("seta_z", COR_Z, Vector3(90.0, 0.0, 0.0)) # +90° em X leva Y para +Z
	_criar_anel()
	if _selecao != null:
		_selecao.mudou.connect(atualizar)
	atualizar()


## Mostra as setas (modo mover) ou o anel de giro em Z (modo girar) na peça selecionada e os leva para o centro e o
## tamanho certos. Chamada pelo sinal da seleção e a cada quadro (a peça pode ter se mexido).
func atualizar() -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	_mostrando_setas = p != null and modo == Modo.MOVER
	# O anel só existe para quem pode girar em Z (hoje toda peça com tipo; vale o que `pode_girar` disser).
	_mostrando_anel = p != null and modo == Modo.GIRAR and Manipulacao.pode_girar(p.tipo, Manipulacao.EIXO_Z)
	visible = _mostrando_setas or _mostrando_anel
	for seta in _setas:
		seta.visible = _mostrando_setas
	_anel.visible = _mostrando_anel
	if arrastando and (not _mostrando_setas or p != _peca_arrasto):
		terminar_arrasto() # trocou a peça, desmarcou, liberou ou virou o modo girar no meio do arrasto
	if _giro.ativo and (not _mostrando_anel or p != _giro.peca):
		terminar_giro() # trocou a peça, desmarcou, liberou ou virou o modo mover no meio do giro
	if p == null:
		return
	position = p.centro_no_mundo()
	scale = Vector3.ONE * comprimento_para(p.raio_de_enquadre())


## As três setas de mover estão desenhadas (peça selecionada e modo mover)?
func setas_visiveis() -> bool:
	return _mostrando_setas


## O anel de giro em Z está desenhado (peça selecionada que pode girar em Z e modo girar)?
func anel_visivel() -> bool:
	return _mostrando_anel


## Troca o modo (Modo.MOVER ou Modo.GIRAR). Valor inválido ou o mesmo modo: nada muda e nada é avisado.
func definir_modo(novo: int) -> void:
	if novo != Modo.MOVER and novo != Modo.GIRAR:
		return
	if novo == modo:
		return
	modo = novo as Modo
	atualizar()
	modo_mudou.emit()


## Eixo (0, 1 ou 2) da seta que o raio (`origem`, `direcao`) pega, ou -1 se nenhuma. Só pega com as setas visíveis
## (peça selecionada e modo mover; o anel de giro tem a conta própria, `anel_no_raio`). A seta é pega quando o raio passa a menos que o raio do cone dela (7% do
## comprimento) mais `folga` (m; `principal.gd` passa uns 6 pixels) do trecho clicável. Setas quase apontando para a
## câmera não pegam. Entre duas setas pega a que o raio passa mais perto.
func eixo_no_raio(origem: Vector3, direcao: Vector3, folga: float = 0.0) -> int:
	if not _mostrando_setas or not _finito_v(origem) or not _finito_v(direcao) or direcao.length() < 1.0e-9:
		return -1
	var d: Vector3 = direcao.normalized()
	var comprimento: float = scale.x
	var tolerancia: float = RAIO_PONTA * comprimento + maxf(folga, 0.0)
	var melhor: int = -1
	var menor: float = INF
	for eixo in 3:
		var e: Vector3 = direcao_do_eixo(eixo)
		if absf(d.dot(e)) > COSSENO_PARALELO:
			continue
		var s: float = parametro_no_eixo(origem, d, position, e)
		if is_nan(s):
			continue
		s = clampf(s, INICIO_CLIQUE * comprimento, comprimento)
		var ponto: Vector3 = position + e * s
		var t: float = maxf(0.0, d.dot(ponto - origem)) # o raio só vai para a frente
		var dist: float = (origem + d * t).distance_to(ponto)
		if dist <= tolerancia and dist < menor:
			menor = dist
			melhor = eixo
	return melhor


## Começa o arrasto se o raio pega uma seta (ver `eixo_no_raio`). Devolve true se pegou: quem chama não deve
## deixar esse clique chegar à seleção. A peça só se mexe em `arrastar`, então clicar sem mover não muda nada.
func iniciar_arrasto(origem: Vector3, direcao: Vector3, folga: float = 0.0) -> bool:
	terminar_arrasto()
	var p: Peca = null if _selecao == null else _selecao.peca()
	if p == null:
		return false
	var eixo: int = eixo_no_raio(origem, direcao, folga)
	if eixo < 0:
		return false
	var s: float = parametro_no_eixo(origem, direcao, position, direcao_do_eixo(eixo))
	if is_nan(s):
		return false
	arrastando = true
	_eixo_arrasto = eixo
	_peca_arrasto = p
	_posicao_inicial = p.position
	_ponto_da_linha = position
	_parametro_inicial = s
	return true


## Mouse mexeu com o arrasto em andamento: a peça vai para a posição inicial mais o deslocamento do mouse
## projetado no eixo, encaixado em `passo_posicao` (sempre contado da posição de partida: não acumula erro).
## Devolve true se a posição da peça mudou. Sem arrasto, raio quase paralelo ao eixo ou posição além do limite
## (`Peca.LIMITE_POSICAO`): nada muda (a peça fica onde estava) e devolve false.
func arrastar(origem: Vector3, direcao: Vector3) -> bool:
	if not arrastando:
		return false
	var p: Peca = null if _selecao == null else _selecao.peca()
	if p == null or p != _peca_arrasto or not _mostrando_setas:
		terminar_arrasto()
		return false
	var e: Vector3 = direcao_do_eixo(_eixo_arrasto)
	if direcao.length() < 1.0e-9 or absf(direcao.normalized().dot(e)) > COSSENO_PARALELO:
		return false
	var s: float = parametro_no_eixo(origem, direcao, _ponto_da_linha, e)
	if is_nan(s):
		return false
	var deslocamento: float = s - _parametro_inicial
	# Além do limite de posição a peça fica onde está (`mover_por_eixo` recusaria e devolveria a posição de PARTIDA,
	# e a peça pularia de volta para lá); a margem de um passo garante que o encaixe também não passe do limite.
	if not is_finite(deslocamento) or absf(_posicao_inicial[_eixo_arrasto] + deslocamento) > Peca.LIMITE_POSICAO - maxf(passo_posicao, 0.0):
		return false
	var nova: Vector3 = Manipulacao.mover_por_eixo(_posicao_inicial, _eixo_arrasto, deslocamento, passo_posicao)
	if nova == p.position:
		return false
	p.position = nova
	return true


## Solta a seta (mouse solto, peça trocada, modo girar...). A peça fica onde está.
func terminar_arrasto() -> void:
	arrastando = false
	_eixo_arrasto = -1
	_peca_arrasto = null


## Eixo da seta que está sendo arrastada (0, 1 ou 2), ou -1.
func eixo_do_arrasto() -> int:
	return _eixo_arrasto if arrastando else -1


## O raio pega o anel de giro? Só com o anel visível (peça selecionada que gira em Z e modo girar). Pega quando o
## ponto do raio no plano do anel fica a menos que o raio do tubo (3% do comprimento) mais `folga` (m) da circunferência.
## Anel quase de lado para a câmera (raio quase paralelo ao plano) não pega.
func anel_no_raio(origem: Vector3, direcao: Vector3, folga: float = 0.0) -> bool:
	if not _mostrando_anel:
		return false
	var comprimento: float = scale.x
	return GiroEmZ.anel_no_raio(origem, direcao, position, RAIO_ANEL * comprimento, RAIO_TUBO_ANEL * comprimento + maxf(folga, 0.0))


## Começa o giro se o raio pega o anel. Devolve true se pegou: quem chama não deve deixar esse clique chegar à
## seleção. A peça só gira em `girar`, então clicar sem mover não muda nada.
func iniciar_giro(origem: Vector3, direcao: Vector3, folga: float = 0.0) -> bool:
	terminar_giro()
	var p: Peca = null if _selecao == null else _selecao.peca()
	if p == null or not anel_no_raio(origem, direcao, folga):
		return false
	return _giro.iniciar(p, origem, direcao, position, scale.x)


## Mouse mexeu com o giro em andamento: a peça vai para o ângulo inicial mais o que o mouse girou em torno do
## centro, encaixado em `passo_angulo` (sempre contado da partida: não acumula erro). Devolve true se a rotação mudou.
func girar(origem: Vector3, direcao: Vector3) -> bool:
	if not _giro.ativo:
		return false
	var p: Peca = null if _selecao == null else _selecao.peca()
	if p == null or p != _giro.peca or not _mostrando_anel:
		terminar_giro()
		return false
	return _giro.girar(origem, direcao, position, scale.x, passo_angulo)


## Solta o anel (mouse solto, peça trocada, modo mover...). A peça fica onde está.
func terminar_giro() -> void:
	_giro.terminar()


## Há um arrasto de seta ou um giro de anel em andamento?
func em_gesto() -> bool:
	return arrastando or _giro.ativo


## Termina o arrasto e o giro, o que estiver em andamento.
func terminar_gesto() -> void:
	terminar_arrasto()
	terminar_giro()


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


## Posição, na reta `ponto + s × eixo`, do ponto mais perto da reta do raio (`origem + t × direcao`): devolve `s`
## em m. Serve para projetar o mouse num eixo: a diferença entre dois `s` é quanto o mouse andou pelo eixo.
## Devolve NAN se algo for inválido (NaN, infinito, direção ou eixo zero) ou se o raio for quase paralelo ao eixo
## (cosseno acima de `COSSENO_PARALELO`: aí `s` explode).
static func parametro_no_eixo(origem: Vector3, direcao: Vector3, ponto: Vector3, eixo: Vector3) -> float:
	if not _finito_v(origem) or not _finito_v(direcao) or not _finito_v(ponto) or not _finito_v(eixo):
		return NAN
	if direcao.length() < 1.0e-9 or eixo.length() < 1.0e-9:
		return NAN
	var d: Vector3 = direcao.normalized()
	var e: Vector3 = eixo.normalized()
	var b: float = d.dot(e)
	if absf(b) > COSSENO_PARALELO:
		return NAN
	var w: Vector3 = origem - ponto
	return (e.dot(w) - b * d.dot(w)) / (1.0 - b * b)


static func _finito_v(v: Vector3) -> bool:
	return is_finite(v.x) and is_finite(v.y) and is_finite(v.z)


## Nome do modo para o texto da tela.
static func nome_do_modo(m: int) -> String:
	return "girar" if m == Modo.GIRAR else "mover"


func _criar_seta(nome: String, cor: Color, rotacao_graus: Vector3) -> void:
	var seta := Node3D.new()
	seta.name = nome
	seta.rotation_degrees = rotacao_graus
	add_child(seta)
	_setas.append(seta)
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = true
	material.render_priority = 10
	var comprimento_haste: float = 1.0 - FRACAO_PONTA
	seta.add_child(_malha("haste", RAIO_HASTE, RAIO_HASTE, comprimento_haste, comprimento_haste * 0.5, material))
	seta.add_child(_malha("ponta", 0.0, RAIO_PONTA, FRACAO_PONTA, comprimento_haste + FRACAO_PONTA * 0.5, material))


## O anel de giro em Z: um toro de comprimento de seta 1 (escalado com o nó), no plano XY do mundo.
func _criar_anel() -> void:
	var toro := TorusMesh.new()
	toro.inner_radius = RAIO_ANEL - RAIO_TUBO_ANEL
	toro.outer_radius = RAIO_ANEL + RAIO_TUBO_ANEL
	toro.rings = 64
	toro.ring_segments = 8
	var material := StandardMaterial3D.new()
	material.albedo_color = COR_ANEL
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.no_depth_test = true
	material.render_priority = 10
	_anel = MeshInstance3D.new()
	_anel.name = "anel_z"
	_anel.mesh = toro
	_anel.material_override = material
	_anel.rotation_degrees = Vector3(90.0, 0.0, 0.0) # o toro do Godot gira em torno de Y; +90° em X leva Y para +Z
	_anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_anel.visible = false
	add_child(_anel)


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
