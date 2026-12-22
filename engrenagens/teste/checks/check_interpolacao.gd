extends RefCounted
## Check da 2.6-1, sem janela: o desenho do giro anda liso entre os sub-passos e a física não muda.

const DT: float = RelogioSim.PASSO
const QUADRO: float = 1.0 / 60.0
const W: float = 6.0 # rad/s

var _erros: Array[String] = []
var _lista: ListaPecas
var _relogio: RelogioSim
var _sim: SimRotacao
var _eixo: PecaEixo
var _vol: PecaVolante


func rodar() -> Array:
	_erros = []
	for i in RelogioSim.VELOCIDADES.size():
		_liso(i)
	_fisica_igual()
	_fracao()
	_pausa_e_passo()
	_parada_e_zerar()
	_peca_trocada()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _perto(v: float, esperado: float, texto: String) -> void:
	if not (absf(angle_difference(esperado, v)) <= 1.0e-6):
		_erros.append("%s: veio %.9f, esperado %.9f" % [texto, v, esperado])


## Eixo com volante preso, ω = `omega`, sem atrito.
func _montar(omega: float = W) -> void:
	_lista = ListaPecas.new()
	_relogio = RelogioSim.new()
	_eixo = PecaEixo.new()
	_lista.adicionar(_eixo)
	_vol = PecaVolante.new()
	_lista.adicionar(_vol)
	EncaixeVolante.encaixar(_lista, _vol)
	_sim = SimRotacao.new(_lista, _relogio)
	_sim.integrador(_eixo).omega = omega


## Em toda velocidade cada quadro anda o mesmo ângulo: ω·velocidade/60. O 1º quadro tem o arranque (sem Δθ antes).
func _liso(indice: int) -> void:
	_montar()
	_relogio.definir_velocidade(indice)
	_relogio.iniciar()
	var v: float = _relogio.velocidade()
	var esperado: float = W * v * QUADRO
	for i in 3:
		_relogio.avancar(QUADRO)
	var antes: float = _eixo.angulo_sim
	for i in 30:
		_relogio.avancar(QUADRO)
		var passo: float = angle_difference(antes, _eixo.angulo_sim)
		_confere(absf(passo - esperado) <= 1.0e-6, "%s×: quadro %d andou %.7f, esperado %.7f" % [str(v), i, passo, esperado])
		_confere(_vol.angulo_sim == _eixo.angulo_sim, "%s×: volante junto do eixo" % str(v))
		antes = _eixo.angulo_sim
	_perto(_eixo.angulo_sim, W * v * 33.0 * QUADRO, "%s×: sem atraso em relação ao tempo pedido" % str(v))
	_lista.free()


## A 0,1× a física continua em degraus de sub-passo (θ = ω × sub-passos feitos); só o desenho é intermediário.
func _fisica_igual() -> void:
	_montar()
	_relogio.definir_velocidade(0)
	_relogio.iniciar()
	for i in 4:
		_relogio.avancar(QUADRO)
	var c: IntegradorRotacional = _sim.integrador(_eixo)
	_confere(_relogio.subpassos == 1, "4 quadros a 0,1× = 1 sub-passo: %d" % _relogio.subpassos)
	_confere(absf(c.omega - W) < 1.0e-9 and absf(c.angulo - W * DT) < 1.0e-9, "a física não muda: ω = %.12f, θ = %.12f" % [c.omega, c.angulo])
	_perto(_eixo.angulo_sim, W * DT * 1.6, "desenho = θ + 0,6·Δθ")
	_lista.free()


func _fracao() -> void:
	var r := RelogioSim.new()
	var chamadas: Array[int] = [0]
	r.quadro_feito.connect(func() -> void: chamadas[0] += 1)
	_confere(r.fracao() == 0.0, "relógio novo: fração 0")
	r.definir_velocidade(0)
	r.iniciar()
	r.avancar(QUADRO)
	_confere(absf(r.fracao() - 0.4) < 1.0e-9 and chamadas[0] == 1, "0,1×: fração 0,4 e um aviso por quadro")
	r.parar_com_aviso("x")
	_confere(r.fracao() == 0.0, "erro zera a fração")


## Pausar segura o desenho onde está; o passo a passo anda exatamente 4 sub-passos a partir dali.
func _pausa_e_passo() -> void:
	_montar()
	_relogio.definir_velocidade(0)
	_relogio.iniciar()
	for i in 4:
		_relogio.avancar(QUADRO)
	_relogio.pausar()
	var parado: float = _eixo.angulo_sim
	for i in 5:
		_relogio.avancar(QUADRO)
	_confere(_eixo.angulo_sim == parado, "pausado: o desenho não mexe")
	_relogio.passo_a_passo()
	_relogio.avancar(QUADRO)
	_perto(_eixo.angulo_sim, parado + W * 4.0 * DT, "passo a passo anda 4 sub-passos")
	_lista.free()


## Freado até parar, o desenho não continua sozinho; `zerar` volta a 0 e fica.
func _parada_e_zerar() -> void:
	_montar(0.01)
	_eixo.freio = 1.0
	_relogio.definir_velocidade(0)
	_relogio.iniciar()
	for i in 20:
		_relogio.avancar(QUADRO)
	var c: IntegradorRotacional = _sim.integrador(_eixo)
	_confere(c.omega == 0.0, "o freio parou o eixo: ω = %f" % c.omega)
	var parado: float = _eixo.angulo_sim
	_perto(parado, c.angulo, "parado: desenho = θ")
	_relogio.avancar(QUADRO)
	_confere(_eixo.angulo_sim == parado, "parado: não treme")
	_eixo.freio = 0.0
	c.omega = W
	for i in 3:
		_relogio.avancar(QUADRO)
	_sim.zerar()
	_relogio.avancar(QUADRO)
	_confere(_eixo.angulo_sim == 0.0 and _vol.angulo_sim == 0.0, "zerar fica em 0")
	_lista.free()


## Peça tirada da lista num quadro sem sub-passo (antes de `_limpar`): não é mais desenhada.
func _peca_trocada() -> void:
	_montar()
	_relogio.definir_velocidade(0)
	_relogio.iniciar()
	for i in 3:
		_relogio.avancar(QUADRO)
	var desenho: float = _eixo.angulo_sim
	_lista.remover(_eixo.id)
	_relogio.avancar(QUADRO) # fração 0,2 -> 0,6, ainda sem sub-passo
	_confere(_relogio.subpassos == 1 and _eixo.angulo_sim == desenho, "peça fora da lista fica como estava")
	_eixo.free()
	_lista.free()
