class_name EncaixeVolante
extends RefCounted
## Regra do volante no eixo (parte 2.2-4), sem tela. O volante encaixa quando o centro dele está a até
## `EncaixeMancal.DISTANCIA_ENCAIXE` da linha do eixo e ao longo do comprimento dele; alinhar só muda a posição de
## lado. Preso = `volante.preso_a` é o id do eixo. Um eixo recebe vários volantes. Volante sobre volante ou sobre
## mancal não é conferido.


## Distância em m do centro do volante à linha do eixo; -1 se não são paralelos ou o centro está além da ponta.
static func distancia(eixo: PecaEixo, volante: PecaVolante) -> float:
	var dir: Vector3 = eixo.basis.z.normalized()
	if absf(dir.dot(volante.basis.z.normalized())) < EncaixeMancal.PARALELO:
		return -1.0
	var v: Vector3 = volante.position - eixo.position
	var ao_longo: float = v.dot(dir)
	if absf(ao_longo) > eixo.comprimento * 0.5 + EncaixeMancal.FOLGA:
		return -1.0
	return (v - dir * ao_longo).length()


## id do eixo mais perto em que o volante encaixa (no empate, o de agora); 0 = nenhum.
static func eixo_para(lista: ListaPecas, volante: PecaVolante) -> int:
	var melhor: int = 0
	var menor: float = EncaixeMancal.DISTANCIA_ENCAIXE + EncaixeMancal.FOLGA
	for p in lista.todas():
		var eixo := p as PecaEixo
		if eixo == null:
			continue
		var d: float = distancia(eixo, volante)
		if d < 0.0:
			continue
		var empate: bool = d <= menor + EncaixeMancal.FOLGA and (melhor == 0 or eixo.id == volante.preso_a)
		if d < menor - EncaixeMancal.FOLGA or empate:
			melhor = eixo.id
			menor = d
	return melhor


## O volante foi solto ali: alinha e prende, ou solta do eixo em que estava.
static func encaixar(lista: ListaPecas, volante: PecaVolante) -> void:
	var alvo: int = eixo_para(lista, volante)
	if alvo != 0:
		var eixo := lista.por_id(alvo) as PecaEixo
		var dir: Vector3 = eixo.basis.z.normalized()
		volante.position = eixo.position + dir * (volante.position - eixo.position).dot(dir)
		LigacaoPecas.ligar(lista, volante.id, alvo)
	elif lista.por_id(volante.preso_a) is PecaEixo:
		LigacaoPecas.ligar(lista, volante.id, 0)


## Volantes presos a um eixo que já não estão nele (posição digitada, eixo encurtado).
static func desalinhados(lista: ListaPecas) -> Array[PecaVolante]:
	var soltar: Array[PecaVolante] = []
	for p in lista.todas():
		var volante := p as PecaVolante
		if volante == null:
			continue
		var eixo := lista.por_id(volante.preso_a) as PecaEixo
		if eixo == null:
			continue
		var d: float = distancia(eixo, volante)
		if d < 0.0 or d > EncaixeMancal.FOLGA:
			soltar.append(volante)
	return soltar


static func volantes_de(lista: ListaPecas, eixo_id: int) -> Array[PecaVolante]:
	var volantes: Array[PecaVolante] = []
	for id in LigacaoPecas.presas_em(lista, eixo_id):
		var volante := lista.por_id(id) as PecaVolante
		if volante != null:
			volantes.append(volante)
	return volantes


## J do conjunto em kg·m²: J do eixo + soma dos J dos volantes presos nele (todos giram na mesma linha).
static func j_conjunto(lista: ListaPecas, eixo: PecaEixo) -> float:
	var j: float = Inercia.eixo(eixo.massa(), eixo.raio)
	for volante in volantes_de(lista, eixo.id):
		j += Inercia.disco(volante.massa(), volante.raio)
	return j
