class_name GraficoTempo
extends Control
## Gráfico no tempo (parte 2.7-3): uma série, a rpm da peça selecionada nos últimos 10 s simulados.
## Amostra |ω| (de `SimRotacao.omega`, só lê) a cada 8 sub-passos do relógio (1/30 s) num buffer circular.
## O tempo é o da simulação: pausado, o desenho para. Trocar de peça apaga a série. Escala automática 1-2-5.
## Criar depois da `SimRotacao`: o sinal `subpasso` dela precisa rodar antes deste.

const JANELA: float = 10.0 # s simulados
const CADA: int = 8 # sub-passos por amostra
const CAPACIDADE: int = 301 # 10 s × 30 amostras/s, mais a do começo
const ESCALA_MIN: float = 100.0 # rpm
const FOLGA: float = 0.5 # rpm: ruído acima do fim da escala não a troca
const LARGURA: float = 256.0
const ALTURA: float = 96.0
const AREA := Rect2(2.0, 18.0, LARGURA - 4.0, ALTURA - 34.0) # onde passa a linha
const COR_GRADE: Color = Color(0.45, 0.50, 0.60)
const COR_TEXTO: Color = Color(0.10, 0.12, 0.16)
const COR_LINHA: Color = Color(0.10, 0.36, 0.75)

var _selecao: Selecao
var _simulacao: SimRotacao
var _buffer := PackedFloat32Array()
var _inicio: int = 0 # posição da amostra mais antiga
var _quantos: int = 0
var _id_peca: int = 0 # instância da peça da série; 0 = nenhuma


func _init(selecao: Selecao = null, simulacao: SimRotacao = null) -> void:
	_selecao = selecao
	_simulacao = simulacao
	name = "GraficoTempo"
	visible = false
	mouse_filter = Control.MOUSE_FILTER_PASS # a roda continua rolando o painel
	custom_minimum_size = Vector2(LARGURA, ALTURA)
	_buffer.resize(CAPACIDADE)
	if _simulacao != null:
		_simulacao.relogio.subpasso.connect(_subpasso)


func _process(_delta: float) -> void:
	atualizar()


func atualizar() -> void:
	visible = is_finite(_ler())


func quantidade() -> int:
	return _quantos


## As amostras (rpm), da mais antiga para a mais nova.
func valores() -> PackedFloat32Array:
	var saida := PackedFloat32Array()
	for i in _quantos:
		saida.append(_buffer[(_inicio + i) % CAPACIDADE])
	return saida


## Põe uma amostra; cheio, a mais antiga sai. NaN e infinito são recusados.
func amostrar(rpm: float) -> void:
	if not is_finite(rpm):
		return
	_buffer[(_inicio + _quantos) % CAPACIDADE] = rpm
	if _quantos < CAPACIDADE:
		_quantos += 1
	else:
		_inicio = (_inicio + 1) % CAPACIDADE
	queue_redraw()


func limpar() -> void:
	_inicio = 0
	_quantos = 0
	queue_redraw()


## Fim da escala (rpm): 100, 200, 500, 1.000, 2.000, 5.000… o primeiro que cabe.
static func fundo_de_escala(maior: float) -> float:
	var base: float = ESCALA_MIN
	while is_finite(maior):
		for f: float in [1.0, 2.0, 5.0]:
			if maior <= base * f + FOLGA:
				return base * f
		base *= 10.0
	return ESCALA_MIN


## Onde cai a amostra `i` de `n` (0 = mais antiga): a mais nova fica sempre na borda direita.
static func ponto(i: int, n: int, rpm: float, fundo: float) -> Vector2:
	var x: float = AREA.end.x - AREA.size.x * float(n - 1 - i) / float(CAPACIDADE - 1)
	return Vector2(x, AREA.end.y - AREA.size.y * clampf(rpm / fundo, 0.0, 1.0))


## Texto do alto da escala agora.
func rotulo() -> String:
	var maior: float = 0.0
	for v in valores():
		maior = maxf(maior, v)
	return Unidades.formatar(fundo_de_escala(maior) * Unidades.RPM, "rpm", 0)


## ω da peça selecionada (NaN = sem giro); peça diferente começa série nova.
func _ler() -> float:
	var p: Peca = null if _selecao == null else _selecao.peca()
	var omega: float = NAN if p == null or _simulacao == null else _simulacao.omega(p)
	var id: int = p.get_instance_id() if is_finite(omega) else 0
	if id != _id_peca:
		_id_peca = id
		limpar()
	return omega


func _subpasso(_dt: float) -> void:
	if _simulacao.relogio.subpassos % CADA != 0:
		return
	var omega: float = _ler()
	if is_finite(omega):
		amostrar(absf(omega) / Unidades.RPM)


func _draw() -> void:
	var fonte: Font = get_theme_default_font()
	var dados: PackedFloat32Array = valores()
	var maior: float = 0.0
	for v in dados:
		maior = maxf(maior, v)
	var fundo: float = fundo_de_escala(maior)
	for fracao: float in [0.0, 0.5, 1.0]:
		var y: float = AREA.end.y - AREA.size.y * fracao
		draw_line(Vector2(AREA.position.x, y), Vector2(AREA.end.x, y), Color(COR_GRADE, 1.0 if fracao == 0.0 else 0.35), 1.0)
	if dados.size() > 1:
		var linha := PackedVector2Array()
		for i in dados.size():
			linha.append(ponto(i, dados.size(), dados[i], fundo))
		draw_polyline(linha, COR_LINHA, 2.0, true)
	draw_string(fonte, Vector2(AREA.position.x, 13.0), rotulo(), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, COR_TEXTO)
	var baixo: float = ALTURA - 3.0
	draw_string(fonte, Vector2(AREA.position.x, baixo), "−%s s" % Unidades.formatar_numero(JANELA, 0), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, COR_TEXTO)
	draw_string(fonte, Vector2(AREA.position.x, baixo), "agora", HORIZONTAL_ALIGNMENT_RIGHT, AREA.size.x, 12, COR_TEXTO)
