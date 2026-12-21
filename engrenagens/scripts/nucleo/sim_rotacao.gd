class_name SimRotacao
extends RefCounted
## Giro dos eixos na simulação (parte 2.3-3): um `IntegradorRotacional` por eixo, ligado ao `RelogioSim` (sinal
## `subpasso`) e às peças. A cada sub-passo de 1/240 s, para cada eixo:
##   J = `EncaixeVolante.j_conjunto` (eixo + volantes presos), b = atrito viscoso do mancal em que ele está preso
##   (sem mancal, 0), τ = `integrador.torque` (nada o preenche ainda: o motor entra na 2.4); passo; confere ω e θ
##   contra NaN com `RelogioSim.verificar` (pausa e avisa); gira o eixo e os volantes presos em θ mod 2π.
## O ângulo é só desenho (`Peca.definir_angulo_sim`): não entra no arquivo, no desfazer nem no autosave.
## Eixo parado e sem torque não é integrado. Peça trocada ou tirada da lista perde o estado (ω, θ).
## Quem cria guarda a instância (o sinal do relógio não a mantém viva).

var lista: ListaPecas
var relogio: RelogioSim

var _integradores: Dictionary = {} # id do eixo -> IntegradorRotacional
var _donos: Dictionary = {} # id do eixo -> a `PecaEixo` a que o estado pertence


func _init(lista_: ListaPecas, relogio_: RelogioSim) -> void:
	lista = lista_
	relogio = relogio_
	relogio.subpasso.connect(_subpasso)


## Estado de giro do eixo (cria se não houver): quem quiser dar ω inicial ou torque mexe aqui.
func integrador(eixo: PecaEixo) -> IntegradorRotacional:
	if _donos.get(eixo.id) != eixo:
		_integradores[eixo.id] = IntegradorRotacional.new()
		_donos[eixo.id] = eixo
	return _integradores[eixo.id]


func quantidade() -> int:
	return _integradores.size()


## Volta tudo ao repouso: apaga ω e θ de todos os eixos e desgira o desenho das peças.
func zerar() -> void:
	_integradores.clear()
	_donos.clear()
	for p in lista.todas():
		p.definir_angulo_sim(0.0)


func _subpasso(dt: float) -> void:
	for p in lista.todas():
		var eixo := p as PecaEixo
		if eixo == null:
			continue
		var c: IntegradorRotacional = integrador(eixo)
		if c.omega != 0.0 or c.torque != 0.0: # parado e sem torque: continua parado
			c.j = EncaixeVolante.j_conjunto(lista, eixo)
			c.b = _atrito_viscoso(eixo)
			c.passo(dt)
			if not relogio.verificar(c.omega, "ω do eixo “%s”" % eixo.nome) or not relogio.verificar(c.angulo, "ângulo do eixo “%s”" % eixo.nome):
				_integradores.erase(eixo.id) # estado inválido: some, e o eixo recomeça do repouso
				_donos.erase(eixo.id)
				return
		var a: float = fposmod(c.angulo, TAU)
		eixo.definir_angulo_sim(a)
		for volante in EncaixeVolante.volantes_de(lista, eixo.id):
			volante.definir_angulo_sim(a)
	_limpar()


## Tira o estado de eixo que saiu da lista e desgira volante que já não está preso num eixo.
func _limpar() -> void:
	for id: int in _integradores.keys():
		if lista.por_id(id) != _donos.get(id):
			_integradores.erase(id)
			_donos.erase(id)
	for p in lista.todas():
		if p is PecaVolante and not lista.por_id(p.preso_a) is PecaEixo:
			p.definir_angulo_sim(0.0)


func _atrito_viscoso(eixo: PecaEixo) -> float:
	var mancal := lista.por_id(eixo.preso_a) as PecaMancal
	return mancal.atrito_viscoso if mancal != null else 0.0
