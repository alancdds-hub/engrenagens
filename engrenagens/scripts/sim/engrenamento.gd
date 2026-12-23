class_name Engrenamento
extends RefCounted
## Regras de engrenamento entre duas engrenagens retas externas (partes 3.2-1 a 3.2-3). Funções puras, sem Node.
## O par precisa de eixos paralelos, mesmo módulo, mesmo ângulo de pressão, distância certa entre centros
## e larguras sobrepostas. Centros no mundo, larguras e folgas em m.
## O eixo é a direção do Z da peça no mundo (`transform_no_mundo().basis.z`); não precisa ter módulo 1 e o
## sentido não importa (engrenagem virada de costas continua paralela). Módulo em m, ângulos em rad.
## Entrada inválida (NaN, infinito, fora dos limites, eixo nulo) devolve false.
##
## Fórmulas (a, b = eixos com módulo 1):
##   paralelos:    |a × b| = sen θ ≤ sen(folga)
##   mesmo módulo: |m1 − m2| ≤ folga
##   mesmo ângulo: |α1 − α2| ≤ folga
## Com d = centro B − centro A e n = eixo de A com módulo 1:
##   distância certa:    a = m·(z1 + z2)/2
##   distância no plano: |d − (d·n)·n|, aceita em a ± folga
##   larguras:           sobrepõem se |d·n| < (l1 + l2)/2 (faces só encostadas não contam)
##
## `resultado` decide nesta ordem: entrada inválida → "" · módulos diferentes (em qualquer posição) ·
## eixo torto ou α diferente → "" (sem texto definido) · larguras separadas → longe ·
## distância < a − folga → sobreposta · > a + folga → longe · senão engrenada.

# Folgas adotadas (o usuário pode mudar): só cobrem arredondamento e um desalinhamento mínimo.
const FOLGA_EIXOS: float = 0.5 * PI / 180.0  # 0,5°
const FOLGA_MODULO: float = 1e-6  # 0,001 mm
const FOLGA_ANGULO: float = 0.01 * PI / 180.0  # 0,01°
const FOLGA_DISTANCIA: float = 0.0005  # ± 0,5 mm entre centros
## `Vector3` tem 32 bits: 1 µm de arredondamento não decide nos limites.
const _ARREDONDAMENTO: float = 1e-6

# Respostas de `resultado`.
const ENGRENADA: String = "engrenada"
const LONGE: String = "longe"
const SOBREPOSTA: String = "sobreposta"
const MODULOS_DIFERENTES: String = "módulos diferentes"
const SEM_RESULTADO: String = ""


## Dados de uma engrenagem para `resultado`: centro e eixo no mundo, m e largura em m, α em rad.
class Roda:
	var centro: Vector3
	var eixo: Vector3
	var m: float
	var z: int
	var alfa: float
	var largura: float

	func _init(p_centro: Vector3, p_eixo: Vector3, p_m: float, p_z: int, p_alfa: float, p_largura: float) -> void:
		centro = p_centro
		eixo = p_eixo
		m = p_m
		z = p_z
		alfa = p_alfa
		largura = p_largura


static func eixos_paralelos(eixo_a: Vector3, eixo_b: Vector3) -> bool:
	if not _eixo_valido(eixo_a) or not _eixo_valido(eixo_b):
		return false
	return eixo_a.normalized().cross(eixo_b.normalized()).length() <= sin(FOLGA_EIXOS)


static func mesmo_modulo(m_a: float, m_b: float) -> bool:
	if not GeometriaEngrenagem.modulo_valido(m_a) or not GeometriaEngrenagem.modulo_valido(m_b):
		return false
	return absf(m_a - m_b) <= FOLGA_MODULO


static func mesmo_angulo(alfa_a: float, alfa_b: float) -> bool:
	if not GeometriaEngrenagem.angulo_valido(alfa_a) or not GeometriaEngrenagem.angulo_valido(alfa_b):
		return false
	return absf(alfa_a - alfa_b) <= FOLGA_ANGULO


## true: o par pode engrenar (falta conferir distância e largura).
static func compativeis(eixo_a: Vector3, m_a: float, alfa_a: float, eixo_b: Vector3, m_b: float, alfa_b: float) -> bool:
	return eixos_paralelos(eixo_a, eixo_b) and mesmo_modulo(m_a, m_b) and mesmo_angulo(alfa_a, alfa_b)


## a = m·(z1 + z2)/2, em m. NAN se o módulo ou os dentes forem inválidos.
static func distancia_centros(m: float, z_a: int, z_b: int) -> float:
	return (GeometriaEngrenagem.diametro_primitivo(m, z_a) + GeometriaEngrenagem.diametro_primitivo(m, z_b)) / 2.0


## Distância entre os centros medida no plano das engrenagens (sem a parte ao longo do eixo). NAN se inválido.
static func distancia_no_plano(centro_a: Vector3, centro_b: Vector3, eixo_a: Vector3) -> float:
	if not _posicoes_validas(centro_a, centro_b, eixo_a):
		return NAN
	var d: Vector3 = centro_b - centro_a
	var n: Vector3 = eixo_a.normalized()
	return (d - n * d.dot(n)).length()


## Quanto o centro B está deslocado do A ao longo do eixo, sem sinal. NAN se inválido.
static func deslocamento_axial(centro_a: Vector3, centro_b: Vector3, eixo_a: Vector3) -> float:
	if not _posicoes_validas(centro_a, centro_b, eixo_a):
		return NAN
	return absf((centro_b - centro_a).dot(eixo_a.normalized()))


static func distancia_certa(centro_a: Vector3, centro_b: Vector3, eixo_a: Vector3, m: float, z_a: int, z_b: int,
		folga: float = FOLGA_DISTANCIA) -> bool:
	var real: float = distancia_no_plano(centro_a, centro_b, eixo_a)
	var certa: float = distancia_centros(m, z_a, z_b)
	if not is_finite(real) or not is_finite(certa) or not is_finite(folga) or folga < 0.0:
		return false
	return absf(real - certa) <= folga + _ARREDONDAMENTO


static func larguras_sobrepoem(centro_a: Vector3, centro_b: Vector3, eixo_a: Vector3,
		largura_a: float, largura_b: float) -> bool:
	var axial: float = deslocamento_axial(centro_a, centro_b, eixo_a)
	if not is_finite(axial) or not is_finite(largura_a) or not is_finite(largura_b):
		return false
	if largura_a <= 0.0 or largura_b <= 0.0:
		return false
	return axial < (largura_a + largura_b) / 2.0 - _ARREDONDAMENTO


static func resultado(a: Roda, b: Roda) -> String:
	if not _roda_valida(a) or not _roda_valida(b):
		return SEM_RESULTADO
	if not mesmo_modulo(a.m, b.m):
		return MODULOS_DIFERENTES
	if not eixos_paralelos(a.eixo, b.eixo) or not mesmo_angulo(a.alfa, b.alfa):
		return SEM_RESULTADO
	if not larguras_sobrepoem(a.centro, b.centro, a.eixo, a.largura, b.largura):
		return LONGE
	if distancia_certa(a.centro, b.centro, a.eixo, a.m, a.z, b.z):
		return ENGRENADA
	if distancia_no_plano(a.centro, b.centro, a.eixo) < distancia_centros(a.m, a.z, b.z):
		return SOBREPOSTA
	return LONGE


static func _roda_valida(r: Roda) -> bool:
	if r == null or not r.centro.is_finite() or not _eixo_valido(r.eixo):
		return false
	if not is_finite(r.largura) or r.largura <= 0.0:
		return false
	return GeometriaEngrenagem.modulo_valido(r.m) and GeometriaEngrenagem.dentes_validos(r.z) \
			and GeometriaEngrenagem.angulo_valido(r.alfa)


static func _posicoes_validas(centro_a: Vector3, centro_b: Vector3, eixo_a: Vector3) -> bool:
	return centro_a.is_finite() and centro_b.is_finite() and (centro_b - centro_a).is_finite() and _eixo_valido(eixo_a)


## O comprimento também é conferido: num vetor enorme ele estoura em 32 bits e `normalized` daria lixo.
static func _eixo_valido(v: Vector3) -> bool:
	var n: float = v.length()
	return v.is_finite() and is_finite(n) and n > 1e-6
