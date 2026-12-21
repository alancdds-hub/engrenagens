extends RefCounted
## Check da 2.3-3, sem janela: `SimRotacao` liga o integrador ao relógio e às peças (eixo e volantes presos giram).
## Contas de caderno (SI), dt = 1/240 s. J do conjunto = J do eixo + J do volante (≈ 0,18727 kg·m² o volante padrão).
## Torque constante: ω = τ·t/J (exato) e θ = α·t·(t + dt)/2, α = τ/J. Atrito do mancal com J/b = 5 s e ω0 = 40 rad/s:
## ω(5 s) = 40·e^(−1) = 14,715 rad/s (o passo implícito fica 0,08% acima).

const DT: float = RelogioSim.PASSO

var _erros: Array = []
var _lista: ListaPecas
var _relogio: RelogioSim
var _sim: SimRotacao
var _eixo: PecaEixo
var _vol: PecaVolante
var _mancal: PecaMancal


func rodar() -> Array:
	_erros = []
	_torque_constante()
	_giro_acima_de_uma_volta()
	_atrito_do_mancal()
	_so_o_conjunto_gira()
	_desenho_gira_em_torno_do_eixo()
	_nao_entra_nos_dados()
	_parada_e_pausa()
	_nan()
	_zerar_e_remover()
	_determinismo()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _perto(v: float, esperado: float, tolerancia_relativa: float, texto: String) -> void:
	if not (absf(v - esperado) <= absf(esperado) * tolerancia_relativa):
		_erros.append("%s: veio %.9f, esperado %.9f" % [texto, v, esperado])


## Eixo (id 1) com o volante (id 2) preso e, se `com_mancal`, o mancal (id 3) com o furo no centro do eixo.
func _montar(com_mancal: bool = false) -> void:
	_lista = ListaPecas.new()
	_relogio = RelogioSim.new()
	_eixo = PecaEixo.new()
	_eixo.position = Vector3(1.0, 0.5, 0.2)
	_lista.adicionar(_eixo)
	_vol = PecaVolante.new()
	_vol.position = _eixo.position
	_lista.adicionar(_vol)
	EncaixeVolante.encaixar(_lista, _vol)
	_mancal = null
	if com_mancal:
		_mancal = PecaMancal.new()
		_mancal.position = _eixo.position
		_lista.adicionar(_mancal)
		EncaixeMancal.encaixar(_lista, _eixo)
	_sim = SimRotacao.new(_lista, _relogio)


## Roda `n` sub-passos (4 por quadro de 1/60 s).
func _andar(n: int) -> void:
	_relogio.iniciar()
	for i in n / 4:
		_relogio.avancar(1.0 / 60.0)


func _liberar() -> void:
	_lista.free()


func _torque_constante() -> void:
	_montar()
	_confere(_eixo.preso_a == 0 and _vol.preso_a == _eixo.id, "montagem: volante preso no eixo")
	var c: IntegradorRotacional = _sim.integrador(_eixo)
	c.torque = 0.4
	_andar(240)
	var j: float = EncaixeVolante.j_conjunto(_lista, _eixo)
	_perto(Inercia.disco(_vol.massa(), _vol.raio), 0.18727, 1.0e-3, "J do volante padrão")
	_confere(c.j == j and c.b == 0.0, "J do conjunto e b = 0 sem mancal")
	_perto(c.omega, 0.4 * 1.0 / j, 1.0e-9, "ω = τ·t/J em 1 s")
	var alfa: float = 0.4 / j
	var teta: float = alfa * 1.0 * (1.0 + DT) * 0.5
	_perto(c.angulo, teta, 1.0e-9, "θ = α·t·(t+dt)/2 em 1 s")
	_perto(_eixo.angulo_sim, teta, 1.0e-6, "o eixo gira θ")
	_perto(_vol.angulo_sim, teta, 1.0e-6, "o volante preso gira o mesmo θ")
	_confere(_relogio.aviso == "", "sem aviso")
	_liberar()


func _giro_acima_de_uma_volta() -> void:
	_montar()
	var c: IntegradorRotacional = _sim.integrador(_eixo)
	c.torque = 0.4
	_andar(1200) # 5 s
	_confere(c.angulo > TAU * 2.0, "passou de duas voltas (θ = %f)" % c.angulo)
	var a: float = fposmod(c.angulo, TAU)
	_confere(_eixo.angulo_sim >= 0.0 and _eixo.angulo_sim < TAU, "ângulo do desenho fica em [0, 2π)")
	_confere(absf(_eixo.angulo_sim - a) < 1.0e-6 and absf(_vol.angulo_sim - a) < 1.0e-6, "desenho = θ mod 2π")
	_liberar()


func _atrito_do_mancal() -> void:
	_montar(true)
	_confere(_eixo.preso_a == _mancal.id, "montagem: eixo preso no mancal")
	var c: IntegradorRotacional = _sim.integrador(_eixo)
	var j: float = EncaixeVolante.j_conjunto(_lista, _eixo)
	_confere(_mancal.definir_atrito_viscoso(j / 5.0), "mancal aceita b = J/5")
	c.omega = 40.0
	_andar(1200) # 5 s
	_perto(c.b, j / 5.0, 1.0e-12, "b vem do mancal")
	_perto(c.omega, 40.0 * exp(-1.0), 1.5e-3, "ω(5 s) = 40·e^(−1) com atrito do mancal")
	_confere(c.omega < 40.0 and c.omega > 0.0, "o atrito só freia (ω continua positivo)")
	_liberar()
	# Mancal sem atrito (padrão): nada freia.
	_montar(true)
	var livre: IntegradorRotacional = _sim.integrador(_eixo)
	livre.omega = 10.0
	_andar(240)
	_perto(livre.omega, 10.0, 1.0e-12, "mancal sem atrito: ω fica")
	_liberar()


func _so_o_conjunto_gira() -> void:
	_montar(true)
	var solto := PecaVolante.new()
	solto.position = Vector3(-1.0, 0.5, 0.2)
	_lista.adicionar(solto)
	_sim.integrador(_eixo).omega = 3.0
	_andar(240)
	_confere(_eixo.angulo_sim > 1.0, "o eixo girou")
	_confere(solto.angulo_sim == 0.0, "volante solto não gira")
	_confere(_mancal.angulo_sim == 0.0, "o mancal não gira")
	# Soltar o volante do eixo durante a simulação: ele volta a 0.
	LigacaoPecas.ligar(_lista, _vol.id, 0)
	_andar(4)
	_confere(_vol.angulo_sim == 0.0, "volante que saiu do eixo volta a 0")
	_liberar()


func _desenho_gira_em_torno_do_eixo() -> void:
	_montar()
	_sim.integrador(_eixo).omega = PI / 2.0
	_andar(240) # 1 s: 90°
	_perto(_vol.angulo_sim, PI / 2.0, 1.0e-9, "90° em 1 s a π/2 rad/s")
	var marca: Node3D = _vol.risco[0].get_parent()
	var d: Vector3 = marca.transform.basis * Vector3.RIGHT
	_confere(absf(atan2(d.y, d.x) - (PI / 4.0 + PI / 2.0)) < 1.0e-5, "o risco foi de 45° para 135°")
	_confere(((_vol.malha.transform.basis * Vector3.UP) - Vector3.BACK).length() < 1.0e-5, "a malha continua com o eixo em Z")
	_liberar()


func _nao_entra_nos_dados() -> void:
	_montar()
	var antes_eixo: String = JSON.stringify(_eixo.dados())
	var antes_vol: String = JSON.stringify(_vol.dados())
	var rot: Vector3 = _eixo.rotation
	_sim.integrador(_eixo).omega = 7.0
	_andar(480)
	_confere(_eixo.angulo_sim > 0.1, "girou de verdade")
	_confere(JSON.stringify(_eixo.dados()) == antes_eixo, "dados do eixo não mudam")
	_confere(JSON.stringify(_vol.dados()) == antes_vol, "dados do volante não mudam")
	_confere(_eixo.rotation == rot, "rotation do eixo não muda")
	_liberar()


func _parada_e_pausa() -> void:
	_montar()
	_andar(240) # ω = 0 e τ = 0: nada se mexe
	_confere(_eixo.angulo_sim == 0.0 and _sim.integrador(_eixo).angulo == 0.0, "parado e sem torque: continua parado")
	_sim.integrador(_eixo).omega = 5.0
	_relogio.pausar()
	_relogio.avancar(1.0)
	_confere(_eixo.angulo_sim == 0.0, "pausada: não gira")
	_relogio.passo_a_passo()
	_relogio.avancar(1.0 / 60.0)
	_perto(_eixo.angulo_sim, 5.0 * 4.0 * DT, 1.0e-9, "passo a passo: 4 sub-passos")
	_liberar()


func _nan() -> void:
	_montar()
	var c: IntegradorRotacional = _sim.integrador(_eixo)
	c.torque = NAN
	_andar(8)
	_confere(_relogio.aviso != "" and not _relogio.rodando, "torque NaN pausa e avisa")
	_confere(_sim.quantidade() == 0, "o estado inválido é apagado")
	_confere(is_finite(_eixo.angulo_sim) and _eixo.angulo_sim == 0.0, "o desenho não recebe NaN")
	_andar(8) # recomeça do repouso, sem torque
	_confere(_relogio.aviso == "" and _eixo.angulo_sim == 0.0, "depois de iniciar de novo, o eixo está em repouso")
	_liberar()


func _zerar_e_remover() -> void:
	_montar()
	_sim.integrador(_eixo).omega = 4.0
	_andar(240)
	_sim.zerar()
	_confere(_sim.quantidade() == 0 and _eixo.angulo_sim == 0.0 and _vol.angulo_sim == 0.0, "zerar volta ao repouso")
	_andar(4)
	_confere(_eixo.angulo_sim == 0.0, "depois de zerar fica parado")
	# Eixo removido da lista: o estado some no sub-passo seguinte.
	_sim.integrador(_eixo).omega = 4.0
	_andar(4)
	var tirado: Peca = _lista.remover(_eixo.id)
	_andar(4)
	_confere(_sim.quantidade() == 0, "eixo removido: sem estado")
	_confere(_vol.preso_a == 0 and _vol.angulo_sim == 0.0, "volante que ficou solto desgira")
	tirado.free()
	_liberar()


func _determinismo() -> void:
	var resultados: Array = []
	for vez in 2:
		_montar(true)
		_mancal.definir_atrito_viscoso(0.01)
		var c: IntegradorRotacional = _sim.integrador(_eixo)
		c.omega = 12.0
		c.torque = 0.3
		_andar(960)
		resultados.append([c.omega, c.angulo, _eixo.angulo_sim, _vol.angulo_sim])
		_liberar()
	_confere(resultados[0] == resultados[1], "mesma montagem, mesmo resultado: %s x %s" % [resultados[0], resultados[1]])
