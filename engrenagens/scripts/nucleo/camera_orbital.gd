class_name CameraOrbital
extends Camera3D
## Câmera orbital (parte 0.4): gira em volta de um alvo, desloca o alvo, aproxima, enquadra e tem as
## vistas ortográficas frente, lado e topo (docs/gdd/jogo.md).
##
## Controles: botão direito + arrastar = girar; botão do meio + arrastar = deslocar; roda = zoom;
## F = enquadrar; 1 = frente, 3 = lado, 7 = topo (também no teclado numérico).
## Girar com o mouse sai da vista ortográfica e volta para a perspectiva livre.
##
## A matemática fica em funções estáticas (testadas em teste/checks/check_camera.gd, sem janela);
## o mouse e o teclado só chamam os métodos mais abaixo.
## Convenção: a câmera sempre olha para o alvo. Azimute 0 e elevação 0 = câmera em +Z olhando para -Z
## (vista de frente); azimute 90° = câmera em +X (vista de lado); elevação positiva = câmera acima.
## Tudo em SI (m, rad).

## Avisa que a câmera mudou (posição, vista ou zoom): a tela usa para atualizar o texto.
signal mudou

enum Vista { LIVRE, FRENTE, LADO, TOPO }

const FOV_GRAUS: float = 45.0 # campo de visão vertical da perspectiva
const ELEVACAO_MAX: float = 89.0 * PI / 180.0 # limite de inclinação ao girar (a câmera nunca vira de cabeça para baixo)
const DIST_MIN: float = 0.05 # m
const DIST_MAX: float = 200.0 # m
const SENS_ORBITA: float = 0.005 # rad por pixel arrastado
const PASSO_ZOOM: float = 1.15 # a distância muda por este fator a cada passo da roda
const MARGEM_ENQUADRAR: float = 1.2
const AZIMUTE_INICIAL: float = 35.0 * PI / 180.0
const ELEVACAO_INICIAL: float = 25.0 * PI / 180.0

var alvo: Vector3 = Vector3(0.5, 0.4, 0.5) # ponto para onde a câmera olha (m)
var azimute: float = AZIMUTE_INICIAL # rad, giro em torno do eixo Y
var elevacao: float = ELEVACAO_INICIAL # rad, inclinação (positiva = câmera acima do alvo)
var distancia: float = 4.0 # m, do alvo até a câmera
var vista: Vista = Vista.LIVRE
## O que a tecla F enquadra: centro e raio de uma esfera (m). Quem manda na câmera pode trocá-los a qualquer
## hora e/ou pôr em `antes_de_enquadrar` uma função sem argumentos, chamada a cada F, que os atualiza (1.3a:
## a peça selecionada, ou a cena de teste quando não há seleção).
var foco_centro: Vector3 = Vector3(0.5, 0.5, 0.5)
var foco_raio: float = 1.0
var antes_de_enquadrar: Callable = Callable()


# ---------------------------------------------------------------- matemática (estática, testada sem janela)

## Orientação da câmera: gira `az` em torno de Y e depois inclina `el` (ordem YXZ).
## O eixo z da base aponta para trás da câmera (do alvo para a câmera).
static func orientacao(az: float, el: float) -> Basis:
	return Basis.from_euler(Vector3(-el, az, 0.0))


## Posição da câmera: alvo + dist * (cos el * sen az, sen el, cos el * cos az).
static func posicao(alvo_: Vector3, az: float, el: float, dist: float) -> Vector3:
	return alvo_ + orientacao(az, el).z * dist


static func limitar_elevacao(el: float) -> float:
	return clampf(el, -ELEVACAO_MAX, ELEVACAO_MAX)


static func limitar_distancia(dist: float) -> float:
	return clampf(dist, DIST_MIN, DIST_MAX)


## Nova distância depois de `passos` passos da roda (positivo aproxima, negativo afasta).
static func zoom_distancia(dist: float, passos: float) -> float:
	return limitar_distancia(dist * pow(PASSO_ZOOM, -passos))


## Altura (m) que a câmera ortográfica enxerga na distância `dist`: a mesma que a perspectiva
## enxerga no plano do alvo, 2 * dist * tan(fov / 2). Assim o zoom é igual nos dois modos.
static func tamanho_ortogonal(dist: float, fov_graus: float = FOV_GRAUS) -> float:
	return 2.0 * dist * tan(fov_graus * PI / 180.0 * 0.5)


## Quanto o alvo anda (m) ao arrastar `rel_px` pixels com o botão do meio. O mundo acompanha o
## mouse: arrastar para a direita move o alvo para a esquerda da tela.
## m por pixel = altura visível (m) / altura da janela (px).
static func deslocamento(az: float, el: float, dist: float, rel_px: Vector2, altura_px: float, fov_graus: float = FOV_GRAUS) -> Vector3:
	var m_por_px: float = tamanho_ortogonal(dist, fov_graus) / maxf(altura_px, 1.0)
	var b: Basis = orientacao(az, el)
	return (-b.x * rel_px.x + b.y * rel_px.y) * m_por_px


## Distância para uma esfera de raio `raio` caber na tela (com margem de 20%). `aspecto` = largura / altura.
## d = margem * raio / sen(meio ângulo de visão); em janela mais alta que larga vale o ângulo horizontal.
static func distancia_para_enquadrar(raio: float, fov_graus: float = FOV_GRAUS, aspecto: float = 1.0) -> float:
	var meio_v: float = fov_graus * PI / 180.0 * 0.5
	var meio: float = atan(tan(meio_v) * minf(1.0, maxf(aspecto, 0.01)))
	return limitar_distancia(MARGEM_ENQUADRAR * raio / sin(meio))


## Azimute (x) e elevação (y) de cada vista. Topo: câmera em cima, a frente fica embaixo na tela.
static func angulos_da_vista(v: Vista) -> Vector2:
	match v:
		Vista.FRENTE:
			return Vector2(0.0, 0.0)
		Vista.LADO:
			return Vector2(PI * 0.5, 0.0)
		Vista.TOPO:
			return Vector2(0.0, PI * 0.5)
	return Vector2(AZIMUTE_INICIAL, ELEVACAO_INICIAL)


static func nome_da_vista(v: Vista) -> String:
	match v:
		Vista.FRENTE:
			return "Frente (ortográfica)"
		Vista.LADO:
			return "Lado (ortográfica)"
		Vista.TOPO:
			return "Topo (ortográfica)"
	return "Perspectiva livre"


# ---------------------------------------------------------------- câmera

func _init() -> void:
	fov = FOV_GRAUS
	far = 2500.0
	_aplicar()


func _ready() -> void:
	make_current()


## Gira em volta do alvo. `rel_px` é o movimento do mouse em pixels (direita = x positivo, baixo = y positivo).
func orbitar(rel_px: Vector2) -> void:
	vista = Vista.LIVRE
	azimute = wrapf(azimute - rel_px.x * SENS_ORBITA, -PI, PI)
	elevacao = limitar_elevacao(elevacao + rel_px.y * SENS_ORBITA)
	_aplicar()


func deslocar(rel_px: Vector2, altura_px: float) -> void:
	alvo += deslocamento(azimute, elevacao, distancia, rel_px, altura_px, fov)
	_aplicar()


## Aproxima (passos positivos) ou afasta (negativos).
func zoom(passos: float) -> void:
	distancia = zoom_distancia(distancia, passos)
	_aplicar()


func enquadrar(centro: Vector3, raio: float, aspecto: float = 1.0) -> void:
	alvo = centro
	distancia = distancia_para_enquadrar(raio, fov, aspecto)
	_aplicar()


func enquadrar_foco() -> void:
	if antes_de_enquadrar.is_valid():
		antes_de_enquadrar.call()
	enquadrar(foco_centro, foco_raio, _aspecto())


## Muda de vista. LIVRE só volta para a perspectiva, mantendo os ângulos de agora.
func definir_vista(v: Vista) -> void:
	vista = v
	if v != Vista.LIVRE:
		var a: Vector2 = angulos_da_vista(v)
		azimute = a.x
		elevacao = a.y
	_aplicar()


func _aspecto() -> float:
	if not is_inside_tree():
		return 1.0
	var tam: Vector2 = get_viewport().get_visible_rect().size
	return tam.x / maxf(tam.y, 1.0)


func _altura_janela() -> float:
	if not is_inside_tree():
		return 600.0
	return get_viewport().get_visible_rect().size.y


func _aplicar() -> void:
	var ortogonal: bool = vista != Vista.LIVRE
	projection = Camera3D.PROJECTION_ORTHOGONAL if ortogonal else Camera3D.PROJECTION_PERSPECTIVE
	if ortogonal:
		size = tamanho_ortogonal(distancia, fov)
	near = clampf(distancia * 0.02, 0.01, 0.5)
	transform = Transform3D(orientacao(azimute, elevacao), posicao(alvo, azimute, elevacao, distancia))
	mudou.emit()


# ---------------------------------------------------------------- entrada (mouse e teclado)

func _unhandled_input(evento: InputEvent) -> void:
	if evento is InputEventMouseButton:
		var botao := evento as InputEventMouseButton
		if botao.pressed and botao.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom(1.0)
		elif botao.pressed and botao.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom(-1.0)
	elif evento is InputEventMouseMotion:
		var mov := evento as InputEventMouseMotion
		if mov.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			orbitar(mov.relative)
		elif mov.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			deslocar(mov.relative, _altura_janela())
	elif evento is InputEventKey:
		var tecla := evento as InputEventKey
		if not tecla.pressed or tecla.echo or tecla.ctrl_pressed or tecla.alt_pressed or tecla.meta_pressed:
			return
		match tecla.keycode:
			KEY_1, KEY_KP_1:
				definir_vista(Vista.FRENTE)
			KEY_3, KEY_KP_3:
				definir_vista(Vista.LADO)
			KEY_7, KEY_KP_7:
				definir_vista(Vista.TOPO)
			KEY_F:
				enquadrar_foco()
