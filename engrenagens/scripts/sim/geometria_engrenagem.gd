class_name GeometriaEngrenagem
extends RefCounted
## Geometria da engrenagem reta externa (parte 3.1-1). Funções puras, sem Node: roda e testa sem janela.
## Tudo em SI: módulo e diâmetros em metros (o painel mostra mm), ângulo de pressão em radianos.
## Dente normal: altura da cabeça = m, altura do pé = 1,25·m.
## Entrada fora dos limites (ou NaN, infinita) devolve NAN, como em `Inercia`.
##
## Fórmulas (m = módulo, z = número de dentes, α = ângulo de pressão):
##   primitivo: d  = m·z
##   externo:   da = m·(z + 2)
##   de base:   db = d·cos α        (dele nasce a evolvente)
##   de raiz:   df = m·(z − 2,5)
##   passo:     p  = π·m            (medido no círculo primitivo)
## A base pode ficar fora da raiz (a 20°, até 41 dentes) ou dentro dela (42 ou mais).

# Limites adotados (o usuário pode mudar). Entre eles o dente nunca fica pontudo.
const MODULO_MIN: float = 0.0005  # 0,5 mm
const MODULO_MAX: float = 0.02  # 20 mm
const DENTES_MIN: int = 6
const DENTES_MAX: int = 200
const ANGULO_PADRAO: float = 20.0 * PI / 180.0
const ANGULO_MIN: float = 14.5 * PI / 180.0
const ANGULO_MAX: float = 25.0 * PI / 180.0

## Folga para o erro de arredondamento da conversão (mm para m, graus para radianos) nos limites.
const _FOLGA: float = 1e-9


static func modulo_valido(m: float) -> bool:
	return is_finite(m) and m >= MODULO_MIN - _FOLGA and m <= MODULO_MAX + _FOLGA


static func dentes_validos(z: int) -> bool:
	return z >= DENTES_MIN and z <= DENTES_MAX


static func angulo_valido(alfa: float) -> bool:
	return is_finite(alfa) and alfa >= ANGULO_MIN - _FOLGA and alfa <= ANGULO_MAX + _FOLGA


static func diametro_primitivo(m: float, z: int) -> float:
	if not modulo_valido(m) or not dentes_validos(z):
		return NAN
	return m * z


static func diametro_externo(m: float, z: int) -> float:
	if not modulo_valido(m) or not dentes_validos(z):
		return NAN
	return m * (z + 2)


static func diametro_base(m: float, z: int, alfa: float = ANGULO_PADRAO) -> float:
	if not angulo_valido(alfa):
		return NAN
	return diametro_primitivo(m, z) * cos(alfa)


static func diametro_raiz(m: float, z: int) -> float:
	if not modulo_valido(m) or not dentes_validos(z):
		return NAN
	return m * (z - 2.5)


static func passo(m: float) -> float:
	if not modulo_valido(m):
		return NAN
	return PI * m
