class_name EncaixeMotor
extends RefCounted
## Regra do encaixe na saída do motor (parte 2.4-1), sem tela. A saída recebe UMA peça: um eixo ou um volante,
## paralelo ao motor. Eixo: a saída tem de estar a até `EncaixeMancal.DISTANCIA_ENCAIXE` da linha dele e ao longo do
## comprimento dele. Volante: o centro tem de estar a essa distância da linha do motor e ao longo da ponta de saída.
## Alinhar só muda a posição de lado. Preso = `peca.preso_a` é o id do motor.


## Ponto de encaixe, nas coordenadas da lista.
static func saida(motor: PecaMotor) -> Vector3:
	return motor.position + motor.basis.z.normalized() * PecaMotor.Z_SAIDA


## Distância de lado em m; -1 se a peça não é eixo nem volante, não é paralela ou está fora do comprimento.
static func distancia(peca: Peca, motor: PecaMotor) -> float:
	var frente: Vector3 = motor.basis.z.normalized()
	if absf(peca.basis.z.normalized().dot(frente)) < EncaixeMancal.PARALELO:
		return -1.0
	if peca is PecaEixo:
		var dir: Vector3 = peca.basis.z.normalized()
		var v: Vector3 = saida(motor) - peca.position
		var ao_longo: float = v.dot(dir)
		if absf(ao_longo) > (peca as PecaEixo).comprimento * 0.5 + EncaixeMancal.FOLGA:
			return -1.0
		return (v - dir * ao_longo).length()
	if peca is PecaVolante:
		var w: Vector3 = peca.position - motor.position
		var z: float = w.dot(frente)
		if absf(z - PecaMotor.Z_SAIDA) > PecaMotor.COMPRIMENTO_PONTA * 0.5 + EncaixeMancal.FOLGA:
			return -1.0
		return (w - frente * z).length()
	return -1.0


## id do motor com a saída livre mais perto (no empate, o de agora); 0 = nenhum.
static func motor_para(lista: ListaPecas, peca: Peca) -> int:
	var melhor: int = 0
	var menor: float = EncaixeMancal.DISTANCIA_ENCAIXE + EncaixeMancal.FOLGA
	for p in lista.todas():
		var motor := p as PecaMotor
		if motor == null or _ocupado(lista, motor.id, peca.id):
			continue
		var d: float = distancia(peca, motor)
		if d < 0.0:
			continue
		var empate: bool = d <= menor + EncaixeMancal.FOLGA and (melhor == 0 or motor.id == peca.preso_a)
		if d < menor - EncaixeMancal.FOLGA or empate:
			melhor = motor.id
			menor = d
	return melhor


## A peça foi solta ali: alinha e prende (devolve true), ou solta do motor em que estava (false).
static func encaixar(lista: ListaPecas, peca: Peca) -> bool:
	var alvo: int = motor_para(lista, peca)
	if alvo == 0:
		if lista.por_id(peca.preso_a) is PecaMotor:
			LigacaoPecas.ligar(lista, peca.id, 0)
		return false
	var motor := lista.por_id(alvo) as PecaMotor
	if peca is PecaEixo:
		var dir: Vector3 = peca.basis.z.normalized()
		var v: Vector3 = saida(motor) - peca.position
		peca.position += v - dir * v.dot(dir)
	else:
		var frente: Vector3 = motor.basis.z.normalized()
		peca.position = motor.position + frente * (peca.position - motor.position).dot(frente)
	return LigacaoPecas.ligar(lista, peca.id, alvo)


## Peças presas a um motor que já não estão na saída (motor ou peça movidos, posição digitada, eixo encurtado).
static func desalinhados(lista: ListaPecas) -> Array[Peca]:
	var soltar: Array[Peca] = []
	for p in lista.todas():
		var motor := lista.por_id(p.preso_a) as PecaMotor
		if motor == null:
			continue
		var d: float = distancia(p, motor)
		if d < 0.0 or d > EncaixeMancal.FOLGA:
			soltar.append(p)
	return soltar


static func _ocupado(lista: ListaPecas, motor: int, menos: int) -> bool:
	for id in LigacaoPecas.presas_em(lista, motor):
		if id != menos:
			return true
	return false
