extends RefCounted
## Check da 2.6-2, sem janela: torques que agiram em cada sub-passo (contas de caderno) e as setas.

const QUADRO: float = 1.0 / 60.0

var _erros: Array[String] = []
var _lista: ListaPecas
var _relogio: RelogioSim
var _sim: SimRotacao
var _setas: SetasTorque
var _eixo: PecaEixo
var _vol: PecaVolante
var _motor: PecaMotor
var _mancal: PecaMancal


func rodar() -> Array:
	_erros = []
	_travado()
	_girando()
	_contra_giro()
	_ao_contrario()
	_arco()
	_desenho()
	_sumico()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _torques(motor: float, carga: float, freio: float, atrito: float, texto: String) -> void:
	var t: Dictionary = _sim.torques(_eixo)
	var esperado: Dictionary = {"motor": motor, "carga": carga, "freio": freio, "atrito": atrito}
	for nome: String in esperado:
		if not (absf(float(t.get(nome, NAN)) - float(esperado[nome])) <= 1.0e-6):
			_erros.append("%s, %s: veio %s, esperado %.9f" % [texto, nome, str(t.get(nome)), esperado[nome]])


## Eixo (com volante) no motor de 4 N·m, ou no mancal.
func _montar(com_motor: bool = true) -> void:
	_lista = ListaPecas.new()
	_relogio = RelogioSim.new()
	_eixo = PecaEixo.new()
	_lista.adicionar(_eixo)
	_vol = PecaVolante.new()
	_lista.adicionar(_vol)
	EncaixeVolante.encaixar(_lista, _vol)
	_motor = PecaMotor.new()
	_lista.adicionar(_motor)
	_mancal = PecaMancal.new()
	_lista.adicionar(_mancal)
	LigacaoPecas.ligar(_lista, _eixo.id, _motor.id if com_motor else _mancal.id)
	_sim = SimRotacao.new(_lista, _relogio)
	_setas = SetasTorque.new(_lista, _sim, _relogio)
	_relogio.iniciar()


func _soltar() -> void:
	_setas.free()
	_lista.free()


## Parado: a carga e o freio só seguram o que o motor empurra, divididos pelo valor de cada um (3 e 7 N·m).
func _travado() -> void:
	_montar()
	_confere(_sim.torques(_eixo).is_empty(), "antes de simular não há torque")
	_eixo.carga = 6.0
	_relogio.avancar(QUADRO)
	_torques(4.0, -4.0, 0.0, 0.0, "travado pela carga de 6")
	_eixo.carga = 1.0
	_vol.carga = 2.0
	_vol.freio = 0.7
	_relogio.avancar(QUADRO)
	_torques(4.0, -1.2, -2.8, 0.0, "travado por carga 3 + freio 7")
	_confere(_sim.integrador(_eixo).omega == 0.0, "continua parado")
	_soltar()


## Atrito sozinho vale −b·ω; com motor, no fim motor = −atrito − carga.
func _girando() -> void:
	_montar(false)
	_mancal.atrito_viscoso = 0.2
	_sim.integrador(_eixo).omega = 10.0
	_relogio.avancar(QUADRO)
	var w: float = _sim.integrador(_eixo).omega
	_torques(0.0, 0.0, 0.0, -0.2 * w, "só atrito")
	_soltar()
	_montar()
	_eixo.carga = 1.0
	_eixo.carga_k = 0.01
	for i in 3:
		_relogio.avancar(QUADRO)
	w = _sim.integrador(_eixo).omega
	_confere(w > 0.0, "o motor venceu a carga")
	var tm: float = 4.0 - 4.0 / _motor.velocidade_alvo * w
	_torques(tm, -1.0 - 0.01 * w, 0.0, 0.0, "motor com carga e carga por rpm")
	_soltar()


## Girando no sentido negativo, carga e freio viram positivos; motor desligado vale 0.
func _contra_giro() -> void:
	_montar()
	_motor.ligado = false
	_eixo.freio = 0.2
	_sim.integrador(_eixo).omega = -20.0
	_relogio.avancar(QUADRO)
	_torques(0.0, 0.0, 2.0, 0.0, "freio contra giro negativo")
	_soltar()


func _ao_contrario() -> void:
	_montar()
	_eixo.basis = Basis(Vector3.UP, PI)
	_eixo.carga = 100.0
	_relogio.avancar(QUADRO)
	_torques(-4.0, 4.0, 0.0, 0.0, "eixo virado ao contrário do motor")
	_soltar()


func _arco() -> void:
	var casos: Dictionary = {10.0: 1.5 * PI, 4.0: 0.6 * PI, -2.0: -0.3 * PI, 1000.0: 1.5 * PI, 0.009: 0.0, 0.0: 0.0}
	for t: float in casos:
		_confere(absf(SetasTorque.arco(t) - float(casos[t])) < 1.0e-9, "arco(%s) = %f" % [t, SetasTorque.arco(t)])
	_confere(SetasTorque.arco(NAN) == 0.0 and SetasTorque.arco(INF) == 0.0, "arco de NaN e infinito = 0")


## A ponta do arco fica em INICIO + arco; a seta segue a peça e não gira junto com ela.
func _desenho() -> void:
	_montar()
	_eixo.position = Vector3(1.0, 2.0, 3.0)
	_eixo.carga = 2.0
	for i in 6:
		_relogio.avancar(QUADRO)
	_confere(_setas.quantidade() == 2, "motor e carga: 2 setas, veio %d" % _setas.quantidade())
	var m: MeshInstance3D = _setas.seta(_eixo.id, "carga")
	if m == null:
		_confere(false, "falta a seta da carga")
		_soltar()
		return
	_confere(m.position.is_equal_approx(Vector3(1.0, 2.0, 3.25)), "na ponta +Z do eixo: %s" % str(m.position))
	_confere(_eixo.angulo_sim != 0.0 and m.basis.is_equal_approx(Basis.IDENTITY), "a seta não gira com o eixo")
	var raio: float = SetasTorque.RAIO_BASE + SetasTorque.ENTRE
	var a: float = SetasTorque.INICIO + SetasTorque.arco(-2.0)
	var alvo := Vector3(cos(a), sin(a), 0.0) * raio
	var achou: bool = false
	for v: Vector3 in m.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		achou = achou or v.distance_to(alvo) < 1.0e-5
	_confere(achou, "ponta da carga em %s" % str(alvo))
	_soltar()


## Sem sub-passo (pausado): peça tirada perde a seta. Parada e sem torque: nenhuma.
func _sumico() -> void:
	_montar()
	_relogio.avancar(QUADRO)
	_confere(_setas.quantidade() == 1, "só o motor")
	_relogio.pausar()
	_relogio.avancar(QUADRO)
	_confere(_setas.quantidade() == 1, "pausado: a seta fica")
	_lista.remover(_eixo.id)
	_relogio.avancar(QUADRO)
	_confere(_setas.quantidade() == 0, "eixo excluído: sem seta")
	_eixo.free()
	_soltar()
	_montar()
	_relogio.avancar(QUADRO)
	_sim.integrador(_eixo).omega = 0.0
	_motor.ligado = false
	_relogio.avancar(QUADRO)
	_confere(_sim.torques(_eixo).is_empty() and _setas.quantidade() == 0, "parado e sem motor: sem seta")
	_motor.ligado = true
	_relogio.avancar(QUADRO)
	_sim.zerar()
	_relogio.pausar()
	_relogio.avancar(QUADRO)
	_confere(_setas.quantidade() == 0, "zerar apaga as setas")
	_soltar()
