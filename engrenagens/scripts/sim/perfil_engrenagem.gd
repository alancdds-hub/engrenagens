class_name PerfilEngrenagem
extends RefCounted
## Perfil 2D da engrenagem reta externa (parte 3.1-2): contorno fechado, em metros, centro na origem,
## sentido anti-horário, sem repetir o primeiro ponto no fim. O dente 0 fica centrado no eixo +X.
## Entrada fora dos limites de `GeometriaEngrenagem` devolve lista vazia.
##
## Fórmulas (rp primitivo, rb de base, r um raio do flanco, α ângulo de pressão):
##   inv(a) = tan a − a          a_r = acos(rb / r)
##   meio ângulo do dente em r:  ψ(r) = π/(2z) + inv(α) − inv(a_r)    (no primitivo: espessura π·m/2)
##   evolvente pelo parâmetro t = tan a_r:  r = rb·√(1 + t²)   e   inv(a_r) = t − atan t
## Abaixo da base não há evolvente: o flanco é radial até a raiz. Sem adelgaçamento de pé.
## Há um vértice exatamente no primitivo (t = tan α): lá a espessura é a certa, sem erro de corda.

const PASSOS_FLANCO: int = 3  # trechos da evolvente abaixo do primitivo, e outros tantos acima
const PASSOS_TOPO: int = 2  # trechos do arco da cabeça
const PASSOS_RAIZ: int = 4  # trechos do arco do fundo do vão


static func pontos(m: float, z: int, alfa: float = GeometriaEngrenagem.ANGULO_PADRAO) -> PackedVector2Array:
	var lista := PackedVector2Array()
	var rb: float = GeometriaEngrenagem.diametro_base(m, z, alfa) / 2.0
	if is_nan(rb):
		return lista
	var ra: float = GeometriaEngrenagem.diametro_externo(m, z) / 2.0
	var rf: float = GeometriaEngrenagem.diametro_raiz(m, z) / 2.0

	# Um flanco, da raiz à cabeça: raios e meios ângulos.
	var raios := PackedFloat64Array()
	var meios := PackedFloat64Array()
	var psi_base: float = PI / (2.0 * z) + tan(alfa) - alfa  # ψ(rb)
	if rb > rf + m * 1e-4:
		raios.append(rf)
		meios.append(psi_base)
	var t0: float = sqrt(maxf(pow(rf / rb, 2.0) - 1.0, 0.0))
	var ta: float = sqrt(pow(ra / rb, 2.0) - 1.0)
	var tp: float = tan(alfa)  # no primitivo
	for i in 2 * PASSOS_FLANCO + 1:
		var t: float = lerpf(t0, tp, float(i) / PASSOS_FLANCO)
		if i > PASSOS_FLANCO:
			t = lerpf(tp, ta, float(i - PASSOS_FLANCO) / PASSOS_FLANCO)
		raios.append(rb * sqrt(1.0 + t * t))
		meios.append(psi_base - (t - atan(t)))

	var n: int = raios.size()
	var topo: float = meios[n - 1]
	var fundo: float = meios[0]
	var vao: float = TAU / z - 2.0 * fundo  # arco de raiz até o próximo dente
	for k in z:
		var centro: float = TAU * k / z
		for i in n:
			lista.append(_polar(raios[i], centro - meios[i]))
		for i in range(1, PASSOS_TOPO):
			lista.append(_polar(ra, centro + lerpf(-topo, topo, float(i) / PASSOS_TOPO)))
		for i in range(n - 1, -1, -1):
			lista.append(_polar(raios[i], centro + meios[i]))
		for i in range(1, PASSOS_RAIZ):
			lista.append(_polar(rf, centro + fundo + vao * i / PASSOS_RAIZ))
	return lista


static func _polar(r: float, angulo: float) -> Vector2:
	return Vector2(r * cos(angulo), r * sin(angulo))
