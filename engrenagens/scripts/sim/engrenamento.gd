class_name Engrenamento
extends RefCounted
## Regras de engrenamento entre duas engrenagens retas externas (partes 3.2-1 e 3.2-2). Funções puras, sem Node.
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

# Folgas adotadas (o usuário pode mudar): só cobrem arredondamento e um desalinhamento mínimo.
const FOLGA_EIXOS: float = 0.5 * PI / 180.0  # 0,5°
const FOLGA_MODULO: float = 1e-6  # 0,001 mm
const FOLGA_ANGULO: float = 0.01 * PI / 180.0  # 0,01°
const FOLGA_DISTANCIA: float = 0.0005  # ± 0,5 mm entre centros
## `Vector3` tem 32 bits: 1 µm de arredondamento não decide nos limites.
const _ARREDONDAMENTO: float = 1e-6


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


static func _posicoes_validas(centro_a: Vector3, centro_b: Vector3, eixo_a: Vector3) -> bool:
	return centro_a.is_finite() and centro_b.is_finite() and (centro_b - centro_a).is_finite() and _eixo_valido(eixo_a)


## O comprimento também é conferido: num vetor enorme ele estoura em 32 bits e `normalized` daria lixo.
static func _eixo_valido(v: Vector3) -> bool:
	var n: float = v.length()
	return v.is_finite() and is_finite(n) and n > 1e-6
