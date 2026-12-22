class_name Torquimetro
extends GridContainer
## Torquímetro e potência (parte 2.7-2): sob o tacômetro, torque (N·m) e potência (W e cv) da peça selecionada, lidos
## de `SimRotacao.torques` (só lê; último sub-passo). Volante preso num eixo mostra os do eixo. Potência P = τ·ω.
##   Motor: o que o motor entrega; negativo = o motor está freando (rpm acima da alvo).
##   Cargas: o que carga, freio e atrito juntos seguram.
## Peça parada: torque em módulo e potência 0. Peça que não gira esconde o quadro (como o tacômetro).

const LINHAS: Array[String] = ["Motor", "Cargas"]
const COLUNAS: Array[String] = ["N·m", "W", "cv"]
const CASAS: Array[int] = [2, 1, 3]
const COR_TEXTO: Color = Color(0.10, 0.12, 0.16)
const COR_TITULO: Color = Color(0.40, 0.44, 0.52)

var _selecao: Selecao
var _simulacao: SimRotacao
var _celulas: Dictionary = {} # "linha/coluna" -> Label


func _init(selecao: Selecao = null, simulacao: SimRotacao = null) -> void:
	_selecao = selecao
	_simulacao = simulacao
	name = "Torquimetro"
	visible = false
	columns = COLUNAS.size() + 1
	add_theme_constant_override("h_separation", 8)
	add_theme_constant_override("v_separation", 2)
	_novo("", COR_TITULO, false)
	for coluna in COLUNAS:
		_novo(coluna, COR_TITULO, true)
	for linha in LINHAS:
		_novo(linha, COR_TEXTO, false)
		for coluna in COLUNAS:
			_celulas[linha + "/" + coluna] = _novo("0", COR_TEXTO, true)


func _process(_delta: float) -> void:
	atualizar()


func atualizar() -> void:
	var p: Peca = null if _selecao == null else _selecao.peca()
	var omega: float = NAN if p == null or _simulacao == null else _simulacao.omega(p)
	visible = is_finite(omega)
	if not visible:
		return
	var dona: Peca = p # o volante preso num eixo não tem torques próprios: são os do eixo (como em `omega`)
	if p is PecaVolante and _simulacao.lista.por_id(p.preso_a) is PecaEixo:
		dona = _simulacao.lista.por_id(p.preso_a)
	var lido: Dictionary = leitura(_simulacao.torques(dona), omega)
	for linha in LINHAS:
		var tau: float = lido[linha][0]
		var watts: float = lido[linha][1]
		var valores: Array[float] = [tau, watts, Unidades.de_si(watts, "cv")]
		for i in COLUNAS.size():
			(_celulas[linha + "/" + COLUNAS[i]] as Label).text = Unidades.formatar_numero(valores[i], CASAS[i])


## Texto de uma célula agora (para testes).
func texto(linha: String, coluna: String) -> String:
	return (_celulas[linha + "/" + coluna] as Label).text


## De `SimRotacao.torques` e ω (rad/s): {"Motor": [N·m, W], "Cargas": [N·m, W]}. Motor: positivo a favor do giro.
## Cargas: positivo contra o giro. W = N·m × |ω|.
static func leitura(torques: Dictionary, omega: float) -> Dictionary:
	var motor: float = torques.get("motor", 0.0)
	var contra: float = float(torques.get("carga", 0.0)) + float(torques.get("freio", 0.0)) + float(torques.get("atrito", 0.0))
	var tau_motor: float = absf(motor) if omega == 0.0 else motor * signf(omega)
	var tau_cargas: float = absf(contra) if omega == 0.0 else -contra * signf(omega)
	return {
		"Motor": [tau_motor, tau_motor * absf(omega)],
		"Cargas": [tau_cargas, tau_cargas * absf(omega)],
	}


func _novo(conteudo: String, cor: Color, direita: bool) -> Label:
	var t := Label.new()
	t.text = conteudo
	t.add_theme_color_override("font_color", cor)
	t.add_theme_font_size_override("font_size", 14)
	if direita:
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(t)
	return t
