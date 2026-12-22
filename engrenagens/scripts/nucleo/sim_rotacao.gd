class_name SimRotacao
extends RefCounted
## Giro na simulação (partes 2.3-3 e 2.4-3): um `IntegradorRotacional` por eixo, e um por volante preso direto num
## motor, ligado ao `RelogioSim` (sinal `subpasso`) e às peças. A cada sub-passo de 1/240 s, para cada um:
##   J = `EncaixeVolante.j_conjunto` (eixo + volantes presos) ou o J do disco (volante no motor);
##   b = atrito viscoso do mancal em que o eixo está preso (sem mancal, 0);
##   τ = `integrador.torque` (torque externo; ninguém o preenche no jogo ainda);
##   τc e k = `integrador.carga` e `carga_k` (externas) + carga, freio e carga por rpm do eixo e dos volantes presos
##   (`PecaGiratoria`, 2.5-3), só durante o passo;
##   motor ligado na peça: τ_motor = τmáx − (τmáx/ω₀)·ω (`CurvaMotor`): τmáx soma em τ e τmáx/ω₀ soma em b, só
##   durante o passo (assim entra com o ω novo, implícito e estável). O sentido é o do Z do motor;
##   passo; confere ω e θ contra NaN com `RelogioSim.verificar` (pausa e avisa); gira a peça (e os volantes do eixo)
##   em θ mod 2π. Motor desligado não empurra nem freia: a peça segue girando.
## O ângulo é só desenho (`Peca.definir_angulo_sim`): não entra no arquivo, no desfazer nem no autosave.
## Desenho liso (2.6-1): a 0,1× um quadro vale 0,4 sub-passo e a peça andaria aos trancos. No fim de cada quadro o
## desenho vira θ + fração·Δθ (`RelogioSim.fracao`; Δθ = avanço no último sub-passo). É uma previsão de menos de um
## sub-passo a partir do estado atual: sem atraso, e com fração 0 mostra θ exato. A física (ω, θ) não muda.
## Peça parada e sem torque não é integrada (a carga sozinha não a tira do repouso). Peça trocada ou tirada
## da lista perde o estado (ω, θ).
## Quem cria guarda a instância (o sinal do relógio não a mantém viva).

var lista: ListaPecas
var relogio: RelogioSim

var _integradores: Dictionary = {} # id da peça -> IntegradorRotacional
var _donos: Dictionary = {} # id da peça -> a `Peca` a que o estado pertence
var _avancos: Dictionary = {} # id da peça -> Δθ (rad) do último sub-passo, para o desenho
var _torques: Dictionary = {} # id da peça -> o que agiu no último sub-passo (`TorquesGiro.separar`), para as setas


func _init(lista_: ListaPecas, relogio_: RelogioSim) -> void:
	lista = lista_
	relogio = relogio_
	relogio.subpasso.connect(_subpasso)
	relogio.quadro_feito.connect(_desenhar_entre_subpassos)


## Estado de giro da peça (cria se não houver): quem quiser dar ω inicial ou torque mexe aqui.
func integrador(peca: Peca) -> IntegradorRotacional:
	if _donos.get(peca.id) != peca:
		_integradores[peca.id] = IntegradorRotacional.new()
		_donos[peca.id] = peca
		_avancos.erase(peca.id)
		_torques.erase(peca.id)
	return _integradores[peca.id]


func quantidade() -> int:
	return _integradores.size()


## Volta tudo ao repouso: apaga ω e θ de todos os eixos e desgira o desenho das peças.
func zerar() -> void:
	_integradores.clear()
	_donos.clear()
	_avancos.clear()
	_torques.clear()
	for p in lista.todas():
		p.definir_angulo_sim(0.0)


## Torques que agiram na peça no último sub-passo, em N·m ({"motor", "carga", "freio", "atrito"}); vazio se ela
## não foi integrada (parada e sem torque, sem giro próprio ou ainda sem simular).
func torques(peca: Peca) -> Dictionary:
	if _donos.get(peca.id) != peca or not _gira(peca):
		return {}
	return _torques.get(peca.id, {})


## ω da peça em rad/s, para os medidores; só lê (não cria estado). Volante preso num eixo gira com o eixo.
## NaN = a peça não tem giro (mancal, motor, volante solto, peça nula).
func omega(peca: Peca) -> float:
	if peca is PecaVolante and lista.por_id(peca.preso_a) is PecaEixo:
		peca = lista.por_id(peca.preso_a)
	if peca == null or not _gira(peca):
		return NAN
	if _donos.get(peca.id) != peca:
		return 0.0
	return (_integradores[peca.id] as IntegradorRotacional).omega


func _subpasso(dt: float) -> void:
	for p in lista.todas():
		if not _gira(p):
			continue
		var c: IntegradorRotacional = integrador(p)
		var eixo := p as PecaEixo
		var motor := lista.por_id(p.preso_a) as PecaMotor
		var empurrao: float = 0.0 # N·m, o torque do motor parado, no sentido da peça
		var b_motor: float = 0.0 # N·m·s/rad, a queda do torque com a rotação (τmáx/ω₀)
		if motor != null and motor.ligado:
			var sentido: float = signf(p.basis.z.dot(motor.basis.z)) # peça virada ao contrário: ω dela troca de sinal
			empurrao = sentido * motor.torque_maximo
			b_motor = motor.torque_maximo / motor.velocidade_alvo
		var antes: float = c.angulo
		if c.omega != 0.0 or c.torque != 0.0 or empurrao != 0.0: # parada e sem torque: continua parada
			c.j = EncaixeVolante.j_conjunto(lista, eixo) if eixo != null else Inercia.disco(p.massa(), (p as PecaVolante).raio)
			c.b = _atrito_viscoso(p) + b_motor
			var externo: float = c.torque
			var carga: float = c.carga
			var carga_k: float = c.carga_k
			c.torque = externo + empurrao
			var freio: float = 0.0 # N·m, só para separar as setas
			for girada: PecaGiratoria in _conjunto(p):
				c.carga += girada.torque_de_carga()
				c.carga_k += girada.carga_k
				freio += girada.freio * PecaGiratoria.FREIO_MAX
			var omega_antes: float = c.omega
			c.passo(dt)
			_torques[p.id] = TorquesGiro.separar(c.j, omega_antes, c.omega, dt, externo, empurrao, b_motor,
					c.b - b_motor, c.carga - freio, freio, c.carga_k)
			c.torque = externo
			c.carga = carga
			c.carga_k = carga_k
			var qual: String = "eixo" if eixo != null else "volante"
			if not relogio.verificar(c.omega, "ω do %s “%s”" % [qual, p.nome]) or not relogio.verificar(c.angulo, "ângulo do %s “%s”" % [qual, p.nome]):
				_integradores.erase(p.id) # estado inválido: some, e a peça recomeça do repouso
				_donos.erase(p.id)
				_torques.erase(p.id)
				return
		else:
			_torques.erase(p.id)
		_avancos[p.id] = c.angulo - antes
		_desenhar(p, c.angulo)
	_limpar()


## Fim do quadro: θ + fração·Δθ (ver o cabeçalho). Peça que saiu da lista ou do motor fica para `_limpar`.
func _desenhar_entre_subpassos() -> void:
	var fracao: float = relogio.fracao()
	for id: int in _integradores:
		var p: Peca = lista.por_id(id)
		if p != null and p == _donos.get(id) and _gira(p):
			var c: IntegradorRotacional = _integradores[id]
			_desenhar(p, c.angulo + fracao * float(_avancos.get(id, 0.0)))


## Gira o desenho da peça (e, se for eixo, o dos volantes presos) em `angulo` mod 2π.
func _desenhar(p: Peca, angulo: float) -> void:
	var a: float = fposmod(angulo, TAU)
	p.definir_angulo_sim(a)
	if p is PecaEixo:
		for volante in EncaixeVolante.volantes_de(lista, p.id):
			volante.definir_angulo_sim(a)


## Tem giro próprio: todo eixo, e o volante preso direto num motor (o volante no eixo gira com o eixo).
func _gira(p: Peca) -> bool:
	return p is PecaEixo or (p is PecaVolante and lista.por_id(p.preso_a) is PecaMotor)


## A peça com giro próprio e, se for eixo, os volantes presos nele: as cargas e os freios de todos se somam.
func _conjunto(p: Peca) -> Array:
	var todas: Array = [p]
	if p is PecaEixo:
		todas.append_array(EncaixeVolante.volantes_de(lista, p.id))
	return todas


## Tira o estado de peça que saiu da lista ou do motor e desgira volante que já não está preso em nada que gire.
func _limpar() -> void:
	for id: int in _integradores.keys():
		var p: Peca = lista.por_id(id)
		if p == null or p != _donos.get(id) or not _gira(p):
			_integradores.erase(id)
			_donos.erase(id)
			_avancos.erase(id)
			_torques.erase(id)
	for p in lista.todas():
		if p is PecaVolante:
			var dono: Peca = lista.por_id(p.preso_a)
			if not (dono is PecaEixo or dono is PecaMotor):
				p.definir_angulo_sim(0.0)


func _atrito_viscoso(peca: Peca) -> float:
	var mancal := lista.por_id(peca.preso_a) as PecaMancal
	return mancal.atrito_viscoso if mancal != null else 0.0
