class_name EncaixeDentes
extends RefCounted
## Contas do encaixe assistido entre duas engrenagens (partes 3.3). Funções puras, sem Node; comprimentos em m.
##
## Posição ideal (3.3-1): no plano da engrenagem fixa, à distância a = m·(z1 + z2)/2 do centro dela, do lado
## para onde o arrasto levou a outra. Com d = centro arrastado − centro fixo e n = eixo fixo com módulo 1:
##   r = d − (d·n)·n        posição = centro fixo + a · r/|r|
## Não confere se as duas são compatíveis (ver `Engrenamento.compativeis`) nem o alcance da captura (3.3-3).

## Resposta sem posição: entrada inválida ou centro arrastado em cima do eixo fixo (não há lado).
const SEM_POSICAO: Vector3 = Vector3(NAN, NAN, NAN)
## `Vector3` tem 32 bits: abaixo disto o lado é só arredondamento.
const RAIO_MINIMO: float = 1e-6


## `m` e os dentes são os da engrenagem fixa e da arrastada. Testar a resposta com `is_finite()`.
static func posicao_ideal(centro_fixa: Vector3, eixo_fixa: Vector3, centro_arrastada: Vector3,
		m: float, z_fixa: int, z_arrastada: int) -> Vector3:
	var a: float = Engrenamento.distancia_centros(m, z_fixa, z_arrastada)
	var raio: float = Engrenamento.distancia_no_plano(centro_fixa, centro_arrastada, eixo_fixa)
	if not is_finite(a) or not is_finite(raio) or raio <= RAIO_MINIMO:
		return SEM_POSICAO
	var d: Vector3 = centro_arrastada - centro_fixa
	var n: Vector3 = eixo_fixa.normalized()
	return centro_fixa + (d - n * d.dot(n)).normalized() * a
