class_name Inercia
extends RefCounted
## Momento de inércia J (parte 2.2-2), em kg·m². Funções puras, tudo em SI (kg, m), sem Node: roda e testa sem janela.
## Todas giram em torno do eixo do próprio cilindro (o eixo Z da peça).
## Entrada inválida (negativa, NaN, infinita, ou raio interno maior que o externo) devolve NAN:
## a simulação já pausa e avisa quando acha NaN, então o erro não passa calado.
##
## Fórmulas:
##   disco ou cilindro maciço: J = ½·m·r²
##   cilindro oco (tubo):      J = ½·m·(r_int² + r_ext²)
##   disco pelo material:      m = ρ·π·r²·h, logo J = ½·ρ·π·h·r⁴
## O eixo é um cilindro maciço fino: usa a mesma conta do disco (`eixo` só dá o nome certo à chamada).


## J de um disco (ou cilindro maciço) de massa `massa` (kg) e raio `raio` (m): ½·m·r².
static func disco(massa: float, raio: float) -> float:
	if not _bom(massa) or not _bom(raio):
		return NAN
	return 0.5 * massa * raio * raio


## J de um eixo maciço de massa `massa` (kg) e raio `raio` (m): mesma conta do disco.
static func eixo(massa: float, raio: float) -> float:
	return disco(massa, raio)


## J de um cilindro oco de massa `massa` (kg), raio interno `r_int` e externo `r_ext` (m): ½·m·(r_int² + r_ext²).
## Com r_int = 0 vira o disco; com r_int = r_ext vira um anel fino (m·r²).
static func cilindro_oco(massa: float, r_int: float, r_ext: float) -> float:
	if not _bom(massa) or not _bom(r_int) or not _bom(r_ext) or r_int > r_ext:
		return NAN
	return 0.5 * massa * (r_int * r_int + r_ext * r_ext)


## J de um disco feito de material de densidade `densidade` (kg/m³), raio `raio` e espessura `espessura` (m):
## m = ρ·π·r²·h e J = ½·m·r².
static func disco_de_material(densidade: float, raio: float, espessura: float) -> float:
	if not _bom(densidade) or not _bom(raio) or not _bom(espessura):
		return NAN
	return disco(densidade * PI * raio * raio * espessura, raio)


## Número finito e não negativo.
static func _bom(x: float) -> bool:
	return is_finite(x) and x >= 0.0
