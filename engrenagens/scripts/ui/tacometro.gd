class_name Tacometro
extends Control
## Tacômetro (parte 2.7-1): mostrador de ponteiro com a rpm da peça selecionada, lida de `SimRotacao.omega` (só lê).
## rpm = |ω|/(2π/60): o sentido não aparece. Escala de 0 a 3.000 rpm, que dobra quando a rpm passa do fim.
## Peça que não gira (mancal, motor, volante solto, nada selecionado) esconde o mostrador.

const ESCALA_MIN: float = 3000.0 # rpm
const LARGURA: float = 256.0
const ALTURA: float = 132.0
const RAIO: float = 84.0
const CENTRO := Vector2(LARGURA / 2.0, 96.0)
const DIVISOES: int = 6
const FOLGA: float = 0.5 # rpm: ruído acima do fim da escala não a troca
const COR_ARCO: Color = Color(0.45, 0.50, 0.60)
const COR_TEXTO: Color = Color(0.10, 0.12, 0.16)
const COR_PONTEIRO: Color = Color(0.80, 0.16, 0.10)

var _selecao: Selecao
var _simulacao: SimRotacao
var _rpm: float = 0.0
var _texto: String = ""


func _init(selecao: Selecao = null, simulacao: SimRotacao = null) -> void:
	_selecao = selecao
	_simulacao = simulacao
	name = "Tacometro"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_PASS # a roda continua rolando o painel
	custom_minimum_size = Vector2(LARGURA, ALTURA)


func _process(_delta: float) -> void:
	atualizar()


func atualizar() -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	var omega: float = NAN if p == null or _simulacao == null else _simulacao.omega(p)
	visible = is_finite(omega)
	if not visible:
		return
	var rpm: float = absf(omega) / Unidades.RPM
	var texto: String = formatar_rpm(rpm)
	if texto != _texto:
		_rpm = rpm
		_texto = texto
		queue_redraw()


## Texto do visor agora (para testes).
func texto() -> String:
	return _texto


## Abaixo de 100 rpm mostra uma casa; daí para cima, rpm inteira.
static func formatar_rpm(rpm: float) -> String:
	return Unidades.formatar(rpm * Unidades.RPM, "rpm", 1 if rpm < 99.95 else 0)


## Fim da escala (rpm): 3.000, 6.000, 12.000… o primeiro que cabe.
static func fundo_de_escala(rpm: float) -> float:
	var fundo: float = ESCALA_MIN
	while is_finite(rpm) and rpm > fundo + FOLGA:
		fundo *= 2.0
	return fundo


## Direção do ponteiro na tela (y para baixo): 0 aponta para a esquerda, metade para cima, o fim para a direita.
static func direcao(rpm: float, fundo: float) -> Vector2:
	return Vector2.from_angle(PI + PI * clampf(rpm / fundo, 0.0, 1.0))


func _draw() -> void:
	var fundo: float = fundo_de_escala(_rpm)
	var fonte: Font = get_theme_default_font()
	draw_arc(CENTRO, RAIO, PI, TAU, 48, COR_ARCO, 3.0, true)
	for i in DIVISOES + 1:
		var valor: float = fundo * i / DIVISOES
		var d: Vector2 = direcao(valor, fundo)
		draw_line(CENTRO + d * (RAIO - 8.0), CENTRO + d * RAIO, COR_ARCO, 2.0, true)
		if i % 2 == 0: # números só nas divisões pares, para não encavalar
			var n: String = Unidades.formatar_numero(valor, 0)
			var tam: Vector2 = fonte.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
			var onde: Vector2 = CENTRO + d * (RAIO + 18.0)
			draw_string(fonte, onde + Vector2(-tam.x / 2.0, 4.0), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, COR_TEXTO)
	draw_line(CENTRO, CENTRO + direcao(_rpm, fundo) * (RAIO - 12.0), COR_PONTEIRO, 3.0, true)
	draw_circle(CENTRO, 6.0, COR_TEXTO)
	draw_string(fonte, Vector2(0.0, ALTURA - 8.0), _texto, HORIZONTAL_ALIGNMENT_CENTER, LARGURA, 22, COR_TEXTO)
