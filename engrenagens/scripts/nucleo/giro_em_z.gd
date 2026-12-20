class_name GiroEmZ
extends RefCounted
## Parte 1.4b-4: girar a peça em Z arrastando o anel do `Manipulador`. Este arquivo tem a conta (estática) do ângulo
## do mouse em torno de Z e o estado de UM giro em andamento. Tudo em SI (m e rad); o encaixe vem de `Manipulacao`.
##
## Conta do ângulo: o raio do mouse corta o plano horizontal z = z do centro da peça (o plano do anel); o ângulo é
## o de (ponto - centro) no plano XY, `atan2(dy, dx)`. Girar a peça pelo MESMO ângulo que o mouse girou em torno do
## centro mantém o ponto da peça debaixo do mouse. Sempre a partir do ângulo inicial (sem acumular erro).
## Recusa (NAN ou false, a peça não muda) quando: raio quase paralelo ao plano (seno do ângulo com o plano abaixo
## de `SENO_MIN_PLANO`, uns 5,7°: o ponto explode), plano atrás da câmera, mouse quase em cima do centro (menos de
## `FRACAO_MIN_CENTRO` do comprimento: o ângulo vira ruído) ou qualquer valor inválido (NaN, infinito).

## Seno mínimo do ângulo entre o raio e o plano do anel.
const SENO_MIN_PLANO: float = 0.1
## Distância mínima do mouse ao centro, em fração do comprimento da seta.
const FRACAO_MIN_CENTRO: float = 0.1

## Há um giro em andamento.
var ativo: bool = false
## Peça que está girando (pode já ter sido liberada: conferir com `is_instance_valid`).
var peca: Peca = null

var _angulo_peca: float = 0.0
var _angulo_mouse: float = 0.0


## Ponto onde o raio corta o plano z = `z`. Devolve um Vector3 com NAN se o raio for inválido, quase paralelo ao
## plano (seno abaixo de `SENO_MIN_PLANO`) ou se o plano estiver atrás da origem do raio.
static func ponto_no_plano(origem: Vector3, direcao: Vector3, z: float) -> Vector3:
	var invalido := Vector3(NAN, NAN, NAN)
	if not _finito_v(origem) or not _finito_v(direcao) or not is_finite(z) or direcao.length() < 1.0e-9:
		return invalido
	var d: Vector3 = direcao.normalized()
	if absf(d.z) < SENO_MIN_PLANO:
		return invalido
	var t: float = (z - origem.z) / d.z
	if not is_finite(t) or t < 0.0:
		return invalido
	return origem + d * t


## Ângulo (rad, de −π a +π) do mouse em torno de `centro`, no plano z = centro.z. NAN se recusado (ver o topo).
## `comprimento` é o comprimento da seta em m (define a zona morta em volta do centro).
static func angulo_do_mouse(origem: Vector3, direcao: Vector3, centro: Vector3, comprimento: float) -> float:
	if not _finito_v(centro) or not is_finite(comprimento) or comprimento <= 0.0:
		return NAN
	var ponto: Vector3 = ponto_no_plano(origem, direcao, centro.z)
	if not _finito_v(ponto):
		return NAN
	var dx: float = ponto.x - centro.x
	var dy: float = ponto.y - centro.y
	if sqrt(dx * dx + dy * dy) < FRACAO_MIN_CENTRO * comprimento:
		return NAN
	return atan2(dy, dx)


## O raio do mouse pega o anel? O anel é a circunferência de raio `raio_anel` (m) no plano z = centro.z; pega
## quando o ponto do raio nesse plano fica a no máximo `tolerancia` (m) dela.
static func anel_no_raio(origem: Vector3, direcao: Vector3, centro: Vector3, raio_anel: float, tolerancia: float) -> bool:
	if not _finito_v(centro) or not is_finite(raio_anel) or raio_anel <= 0.0 or not is_finite(tolerancia):
		return false
	var ponto: Vector3 = ponto_no_plano(origem, direcao, centro.z)
	if not _finito_v(ponto):
		return false
	var dx: float = ponto.x - centro.x
	var dy: float = ponto.y - centro.y
	return absf(sqrt(dx * dx + dy * dy) - raio_anel) <= maxf(tolerancia, 0.0)


## Começa o giro de `p` com o mouse no raio dado. Devolve false (sem giro) se a peça for inválida ou o ângulo do
## mouse for recusado. A peça só se mexe em `girar`.
func iniciar(p: Peca, origem: Vector3, direcao: Vector3, centro: Vector3, comprimento: float) -> bool:
	terminar()
	if p == null or not is_instance_valid(p):
		return false
	var a: float = angulo_do_mouse(origem, direcao, centro, comprimento)
	var inicial: float = Manipulacao.normalizar_angulo(p.rotation.z)
	if is_nan(a) or not is_finite(inicial):
		return false
	ativo = true
	peca = p
	_angulo_peca = inicial
	_angulo_mouse = a
	return true


## Mouse mexeu: a peça vai para o ângulo inicial mais o que o mouse girou, encaixado em `passo` (rad; 0 = sem
## encaixe). Só o giro em Z muda (X e Y da rotação ficam como estão). Devolve true se a rotação da peça mudou.
## Sem giro, peça liberada ou mouse recusado: nada muda e devolve false.
func girar(origem: Vector3, direcao: Vector3, centro: Vector3, comprimento: float, passo: float) -> bool:
	if not ativo:
		return false
	if not is_instance_valid(peca):
		terminar()
		return false
	var a: float = angulo_do_mouse(origem, direcao, centro, comprimento)
	if is_nan(a):
		return false
	var nova: float = Manipulacao.girar_em_z(_angulo_peca, a - _angulo_mouse, passo)
	var antes: Vector3 = peca.rotation
	var depois := Vector3(antes.x, antes.y, nova)
	if not is_finite(nova) or depois == antes:
		return false
	peca.rotation = depois
	return true


## Solta o anel. A peça fica onde está.
func terminar() -> void:
	ativo = false
	peca = null


static func _finito_v(v: Vector3) -> bool:
	return is_finite(v.x) and is_finite(v.y) and is_finite(v.z)
