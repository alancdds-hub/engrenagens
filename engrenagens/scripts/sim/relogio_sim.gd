class_name RelogioSim
extends RefCounted
## Relógio de simulação (parte 0.5): passo fixo de 1/240 s, separado do desenho. Sem Node: roda e testa sem janela.
## Uso: quem manda (a cena) chama `avancar(delta)` uma vez por quadro de física (`_physics_process`).
## A cada sub-passo o sinal `subpasso(dt)` é emitido: é nele que a física entra nas etapas seguintes.
## Tempo simulado = sub-passos × PASSO (conta inteira: não acumula erro de ponto flutuante).
## Determinismo: nada de aleatório; a mesma sequência de `delta` e de comandos dá sempre o mesmo resultado.
## Proteção: valor inválido (NaN ou infinito) pausa a simulação e deixa o texto em `aviso` (a tela o mostra).

## Um sub-passo de simulação (dt em segundos, sempre PASSO).
signal subpasso(dt: float)
## Mudou play/pausa, velocidade ou aviso (a tela se atualiza).
signal mudou
## Fim de um `avancar`, depois dos sub-passos do quadro: hora de acertar o desenho (`fracao`).
signal quadro_feito

const PASSO: float = 1.0 / 240.0 # s por sub-passo
const SUBPASSOS_POR_QUADRO: int = 4 # a 60 Hz de física: 4 × 1/240 s = 1/60 s; é também o tamanho de um "passo" do passo a passo
const VELOCIDADES: Array[float] = [0.1, 0.25, 0.5, 1.0, 2.0]
const INDICE_PADRAO: int = 3 # 1×
## Teto de sub-passos por chamada de `avancar`: se o quadro demorar demais, o excesso é descartado (a simulação
## roda mais devagar que o relógio da parede) em vez de travar tentando recuperar o atraso.
const MAX_SUBPASSOS_POR_CHAMADA: int = 32
const TOLERANCIA: float = 1.0e-9 # contra erro de ponto flutuante ao contar sub-passos (3,9999999999 conta como 4)

var rodando: bool = false # começa pausada (modo Montar)
var indice_velocidade: int = INDICE_PADRAO
var subpassos: int = 0 # total de sub-passos feitos
var descartados: int = 0 # sub-passos que o teto por chamada jogou fora
var aviso: String = "" # texto para a tela quando algo pausou a simulação; vazio = tudo bem

var _acumulado: float = 0.0 # fração de sub-passo ainda não feita (em sub-passos)
var _pendentes: int = 0 # sub-passos pedidos pelo passo a passo
var _erro_no_passo: bool = false # um erro durante `avancar` interrompe o resto dos sub-passos do quadro


func velocidade() -> float:
	return VELOCIDADES[indice_velocidade]


## Parte do próximo sub-passo que já passou e ainda não foi simulada, de 0 a 1. Só para o desenho (2.6-1).
func fracao() -> float:
	return clampf(_acumulado, 0.0, 1.0)


## Tempo simulado em segundos (SI).
func tempo() -> float:
	return float(subpassos) * PASSO


func iniciar() -> void:
	aviso = ""
	rodando = true
	mudou.emit()


func pausar() -> void:
	rodando = false
	mudou.emit()


func alternar() -> void:
	if rodando:
		pausar()
	else:
		iniciar()


## Pausa e avança um quadro de física (4 sub-passos = 1/60 s) no próximo `avancar`.
func passo_a_passo() -> void:
	aviso = ""
	rodando = false
	_pendentes += SUBPASSOS_POR_QUADRO
	mudou.emit()


func definir_velocidade(indice: int) -> void:
	indice_velocidade = clampi(indice, 0, VELOCIDADES.size() - 1)
	mudou.emit()


## Chamar uma vez por quadro de física com o `delta` do quadro (segundos reais). Devolve quantos sub-passos fez.
## Tempo que passa × velocidade = tempo simulado; sobra menos de um sub-passo fica guardada para o próximo quadro.
func avancar(delta: float) -> int:
	_erro_no_passo = false
	if not is_finite(delta) or delta < 0.0:
		parar_com_aviso("Tempo do quadro inválido (%s): simulação pausada." % str(delta))
		return 0
	var a_fazer: int = _pendentes
	_pendentes = 0
	if rodando:
		_acumulado += delta * velocidade() / PASSO
		var n: int = int(floor(_acumulado + TOLERANCIA))
		_acumulado = maxf(_acumulado - float(n), 0.0)
		a_fazer += n
	if a_fazer > MAX_SUBPASSOS_POR_CHAMADA:
		descartados += a_fazer - MAX_SUBPASSOS_POR_CHAMADA
		a_fazer = MAX_SUBPASSOS_POR_CHAMADA
	var feitos: int = 0
	while feitos < a_fazer:
		subpassos += 1
		feitos += 1
		subpasso.emit(PASSO)
		if _erro_no_passo:
			break # alguém achou valor inválido neste sub-passo: o resto do quadro não roda
	quadro_feito.emit()
	return feitos


## Para a simulação e deixa o texto do aviso para a tela. Pode ser chamada de dentro de um sub-passo.
func parar_com_aviso(texto: String) -> void:
	rodando = false
	_pendentes = 0
	_acumulado = 0.0
	_erro_no_passo = true
	aviso = texto
	mudou.emit()


## Confere um número da simulação. Se for NaN ou infinito: pausa, avisa na tela e devolve falso.
func verificar(valor: float, nome: String) -> bool:
	if is_finite(valor):
		return true
	parar_com_aviso("Valor inválido (NaN ou infinito) em “%s” aos %s: simulação pausada." % [nome, texto_tempo(tempo())])
	return false


func verificar_vetor(v: Vector3, nome: String) -> bool:
	if is_finite(v.x) and is_finite(v.y) and is_finite(v.z):
		return true
	parar_com_aviso("Valor inválido (NaN ou infinito) em “%s” aos %s: simulação pausada." % [nome, texto_tempo(tempo())])
	return false


## Tempo para a tela, pt-BR com 3 casas: 1,25 s vira "1,250 s".
static func texto_tempo(segundos: float) -> String:
	return Unidades.formatar_numero(segundos, 3, true) + " s"
