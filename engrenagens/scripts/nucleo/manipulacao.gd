class_name Manipulacao
extends RefCounted
## Matemática de mexer na peça (parte 1.4a): encaixe, mover por eixo, girar em Z e a regra de quais eixos
## cada peça pode girar. Funções estáticas, sem Node e sem tela; tudo em SI (m e rad). Quem usa na cena
## (setas e anel, parte 1.4b) converte cm e graus na borda por `Unidades`.
## Regra de entrada inválida (NaN, infinito, passo negativo, eixo fora de 0 a 2, resultado maior que o limite
## de posição da peça): a função RECUSA e devolve o valor de entrada sem mudar nada.

const EIXO_X: int = 0
const EIXO_Y: int = 1
const EIXO_Z: int = 2

const PASSO_POSICAO_PADRAO: float = 0.01 # m (1 cm)
const PASSO_ANGULO_PADRAO: float = 0.08726646259971647 # rad (5° = 5 × π / 180)

## Passo 0 = sem encaixe.
const SEM_ENCAIXE: float = 0.0

## Tipos de peça que podem girar em X e Y. Na fase A não há nenhum: toda peça de transmissão (e qualquer tipo
## desconhecido) só gira em torno de Z. Tipos livres (chassi, peso...) entram aqui quando existirem; a única
## exceção de transmissão, o sem-fim, vem na 4.4.
const TIPOS_LIVRES: Array = []

## Folga contra erro de arredondamento do computador: 0,015 / 0,01 vale 1,4999999999999998, e o meio do passo
## precisa arredondar sempre para longe do zero.
const _FOLGA_MEIO: float = 1.0e-9
## Folga para reconhecer exatamente -π (que vira +π).
const _FOLGA_PI: float = 1.0e-12


static func _finito(x: float) -> bool:
	return not is_nan(x) and not is_inf(x)


## Passo válido: número finito, 0 (sem encaixe) ou positivo.
static func passo_valido(passo: float) -> bool:
	return _finito(passo) and passo >= 0.0


## Arredonda `valor` ao múltiplo de `passo` mais próximo (o meio do passo vai para longe do zero, igual para
## positivos e negativos). Passo 0 = sem encaixe (devolve o valor). Zero nunca sai com sinal negativo (-0).
## Entrada inválida: devolve `valor` sem mudar.
static func encaixar(valor: float, passo: float) -> float:
	if not _finito(valor) or not passo_valido(passo):
		return valor
	if passo == 0.0:
		return _sem_zero_negativo(valor)
	var n: float = floorf(absf(valor) / passo + 0.5 + _FOLGA_MEIO)
	var r: float = n * passo
	if not _finito(r):
		return valor
	return _sem_zero_negativo(r if valor >= 0.0 else -r)


static func _sem_zero_negativo(x: float) -> float:
	return 0.0 if x == 0.0 else x


## Posição depois de mover `deslocamento` (m) pelo eixo `eixo` (EIXO_X, EIXO_Y ou EIXO_Z), com encaixe de
## `passo` (m) só na coordenada movida; as outras duas não mudam.
## Recusa (devolve `posicao` igual): eixo inválido, deslocamento ou passo inválidos, posição de entrada
## inválida, ou resultado além de `Peca.LIMITE_POSICAO`.
static func mover_por_eixo(posicao: Vector3, eixo: int, deslocamento: float, passo: float = PASSO_POSICAO_PADRAO) -> Vector3:
	if eixo < EIXO_X or eixo > EIXO_Z:
		return posicao
	if not _finito(deslocamento) or not passo_valido(passo):
		return posicao
	if not (_finito(posicao.x) and _finito(posicao.y) and _finito(posicao.z)):
		return posicao
	var nova: float = encaixar(posicao[eixo] + deslocamento, passo)
	if not _finito(nova) or absf(nova) > Peca.LIMITE_POSICAO:
		return posicao
	var saida: Vector3 = posicao
	saida[eixo] = nova
	return saida


## Leva um ângulo (rad) para o intervalo de −π (exclusive) a +π (inclusive): π e −π são o mesmo giro e saem
## como +π; zero nunca sai como -0. Entrada inválida: devolve o ângulo sem mudar.
static func normalizar_angulo(angulo: float) -> float:
	if not _finito(angulo):
		return angulo
	var r: float = fposmod(angulo + PI, TAU) - PI # [−π, π)
	if r <= -PI + _FOLGA_PI:
		r = PI
	return _sem_zero_negativo(r)


## Ângulo em Z (rad) depois de girar `deslocamento` (rad), com encaixe de `passo` (rad) e resultado
## normalizado de −π (exclusive) a +π. Passo 0 = sem encaixe.
## Recusa (devolve `angulo` igual): ângulo, deslocamento ou passo inválidos.
static func girar_em_z(angulo: float, deslocamento: float, passo: float = PASSO_ANGULO_PADRAO) -> float:
	if not _finito(angulo) or not _finito(deslocamento) or not passo_valido(passo):
		return angulo
	var soma: float = normalizar_angulo(angulo + deslocamento)
	if not _finito(soma):
		return angulo
	return normalizar_angulo(encaixar(soma, passo))


## A peça de tipo `tipo` (o texto de `Peca.tipo`, ex.: "cilindro") pode girar em torno do eixo `eixo`?
## Z: sim. X e Y: só os tipos de `livres` (padrão `TIPOS_LIVRES`; peça de transmissão fica bloqueada). Tipo
## vazio ou eixo fora de 0 a 2: não. (`livres` existe para o check provar o caminho dos tipos livres.)
static func pode_girar(tipo: String, eixo: int, livres: Array = TIPOS_LIVRES) -> bool:
	if tipo.is_empty() or eixo < EIXO_X or eixo > EIXO_Z:
		return false
	if eixo == EIXO_Z:
		return true
	return livres.has(tipo)
