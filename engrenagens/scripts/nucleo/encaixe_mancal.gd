class_name EncaixeMancal
extends RefCounted
## Regra do encaixe do eixo no mancal (parte 2.1-4), sem tela. O eixo encaixa quando o centro do furo está a até
## `DISTANCIA_ENCAIXE` da linha dele e ao longo do comprimento dele; alinhar só muda a posição de lado (o ponto ao
## longo do eixo fica). Preso = `eixo.preso_a` é o id do mancal. Um furo recebe um eixo só, e um eixo prende num
## mancal só. O raio do eixo não é conferido.

const DISTANCIA_ENCAIXE: float = 0.03 # m
const FOLGA: float = 1.0e-5 # m (os números do Godot têm 32 bits)
const PARALELO: float = 0.9999


## Distância em m do centro do furo à linha do eixo; -1 se os dois não são paralelos ou o mancal está além da ponta.
static func distancia(eixo: PecaEixo, mancal: PecaMancal) -> float:
	var dir: Vector3 = eixo.basis.z.normalized()
	if absf(dir.dot(mancal.basis.z.normalized())) < PARALELO:
		return -1.0
	var v: Vector3 = mancal.position - eixo.position
	var ao_longo: float = v.dot(dir)
	if absf(ao_longo) > eixo.comprimento * 0.5 + FOLGA:
		return -1.0
	return (v - dir * ao_longo).length()


## id do mancal livre mais perto em que o eixo encaixa (no empate, o de agora); 0 = nenhum.
static func mancal_para(lista: ListaPecas, eixo: PecaEixo) -> int:
	var melhor: int = 0
	var menor: float = DISTANCIA_ENCAIXE + FOLGA
	for p in lista.todas():
		var mancal := p as PecaMancal
		if mancal == null or _ocupado(lista, mancal.id, eixo.id):
			continue
		var d: float = distancia(eixo, mancal)
		if d < 0.0:
			continue
		var corte: float = menor - FOLGA if melhor != 0 and melhor == eixo.preso_a else menor
		if d < corte or (mancal.id == eixo.preso_a and d <= menor + FOLGA):
			melhor = mancal.id
			menor = d
	return melhor


## O eixo foi solto ali: alinha e prende, ou solta do mancal em que estava.
static func encaixar(lista: ListaPecas, eixo: PecaEixo) -> void:
	var alvo: int = mancal_para(lista, eixo)
	if alvo != 0:
		var dir: Vector3 = eixo.basis.z.normalized()
		var v: Vector3 = lista.por_id(alvo).position - eixo.position
		eixo.position += v - dir * v.dot(dir)
		LigacaoPecas.ligar(lista, eixo.id, alvo)
	elif lista.por_id(eixo.preso_a) is PecaMancal:
		LigacaoPecas.ligar(lista, eixo.id, 0)


## Eixos presos a um mancal que já não estão alinhados com ele (o mancal mexeu, posição digitada, eixo encurtado).
static func desalinhados(lista: ListaPecas) -> Array[PecaEixo]:
	var soltar: Array[PecaEixo] = []
	for p in lista.todas():
		var eixo := p as PecaEixo
		if eixo == null:
			continue
		var mancal := lista.por_id(eixo.preso_a) as PecaMancal
		if mancal == null:
			continue
		var d: float = distancia(eixo, mancal)
		if d < 0.0 or d > FOLGA:
			soltar.append(eixo)
	return soltar


static func _ocupado(lista: ListaPecas, mancal: int, menos: int) -> bool:
	for id in LigacaoPecas.presas_em(lista, mancal):
		if id != menos:
			return true
	return false
