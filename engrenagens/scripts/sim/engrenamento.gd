class_name Engrenamento
extends RefCounted
## Regras de engrenamento entre duas engrenagens retas externas (parte 3.2-1). Funções puras, sem Node.
## Aqui só o que o par precisa ter para poder engrenar: eixos paralelos, mesmo módulo e mesmo ângulo de pressão.
## Distância entre centros e largura sobreposta: parte 3.2-2.
## O eixo é a direção do Z da peça no mundo (`transform_no_mundo().basis.z`); não precisa ter módulo 1 e o
## sentido não importa (engrenagem virada de costas continua paralela). Módulo em m, ângulos em rad.
## Entrada inválida (NaN, infinito, fora dos limites, eixo nulo) devolve false.
##
## Fórmulas (a, b = eixos com módulo 1):
##   paralelos:    |a × b| = sen θ ≤ sen(folga)
##   mesmo módulo: |m1 − m2| ≤ folga
##   mesmo ângulo: |α1 − α2| ≤ folga

# Folgas adotadas (o usuário pode mudar): só cobrem arredondamento e um desalinhamento mínimo.
const FOLGA_EIXOS: float = 0.5 * PI / 180.0  # 0,5°
const FOLGA_MODULO: float = 1e-6  # 0,001 mm
const FOLGA_ANGULO: float = 0.01 * PI / 180.0  # 0,01°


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


## O comprimento também é conferido: num vetor enorme ele estoura em 32 bits e `normalized` daria lixo.
static func _eixo_valido(v: Vector3) -> bool:
	var n: float = v.length()
	return v.is_finite() and is_finite(n) and n > 1e-6
