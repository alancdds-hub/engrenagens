extends RefCounted
## Check da 2.7-2, sem janela: `Torquimetro.leitura` (P = τ·ω; 1 cv = 735,49875 W) e o quadro ligado à simulação.
## Motor 4 N·m e 1.750 rpm com carga de 1 N·m: fim em 1.750·(1 − 1/4) = 1.312,5 rpm; P = 1·137,445 = 137,4 W = 0,187 cv.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_contas()
	_quadro()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _caso(motor: float, carga: float, freio: float, atrito: float, omega: float, esperado: Array, nome: String) -> void:
	var t: Dictionary = {"motor": motor, "carga": carga, "freio": freio, "atrito": atrito}
	var r: Dictionary = Torquimetro.leitura(t, omega)
	var veio: Array = [r["Motor"][0], r["Motor"][1], r["Cargas"][0], r["Cargas"][1]]
	for i in 4:
		_confere(absf(veio[i] - esperado[i]) < 1.0e-9, "%s: veio %s, esperado %s" % [nome, veio, esperado])


func _contas() -> void:
	_caso(4.0, -2.0, -1.5, -0.5, 10.0, [4.0, 40.0, 4.0, 40.0], "anti-horário")
	_caso(-4.0, 2.0, 1.5, 0.5, -10.0, [4.0, 40.0, 4.0, 40.0], "horário")
	_caso(4.0, -1.2, -2.8, 0.0, 0.0, [4.0, 0.0, 4.0, 0.0], "travado")
	_caso(-4.0, 4.0, 0.0, 0.0, 0.0, [4.0, 0.0, 4.0, 0.0], "travado, motor ao contrário")
	_caso(-0.5, 0.0, 0.0, -0.2, 200.0, [-0.5, -100.0, 0.2, 40.0], "motor freando")
	var vazio: Dictionary = Torquimetro.leitura({}, 5.0)
	_confere(vazio["Motor"] == [0.0, 0.0] and vazio["Cargas"] == [0.0, 0.0], "sem torque: zeros")


func _quadro() -> void:
	var lista := ListaPecas.new()
	var relogio := RelogioSim.new()
	var eixo := PecaEixo.new()
	lista.adicionar(eixo)
	var vol := PecaVolante.new()
	lista.adicionar(vol)
	EncaixeVolante.encaixar(lista, vol)
	var motor := PecaMotor.new()
	lista.adicionar(motor)
	var mancal := PecaMancal.new()
	lista.adicionar(mancal)
	LigacaoPecas.ligar(lista, eixo.id, motor.id)
	var sim := SimRotacao.new(lista, relogio)
	var selecao := Selecao.new(lista)
	var medidor := Torquimetro.new(selecao, sim)
	medidor.atualizar()
	_confere(not medidor.visible, "sem seleção: escondido")
	selecao.selecionar(mancal)
	medidor.atualizar()
	_confere(not medidor.visible, "mancal: escondido")
	selecao.selecionar(eixo)
	medidor.atualizar()
	_confere(medidor.visible and medidor.texto("Motor", "N·m") == "0", "parado sem simular: 0")
	vol.carga = 1.0 # a carga do volante conta no eixo
	relogio.iniciar()
	for i in 9000: # 150 s: várias constantes de tempo (J·ω₀/τmáx)
		relogio.avancar(1.0 / 60.0)
	for peca: Peca in [eixo, vol]:
		selecao.selecionar(peca)
		medidor.atualizar()
		for linha: String in Torquimetro.LINHAS:
			var veio: Array = [medidor.texto(linha, "N·m"), medidor.texto(linha, "W"), medidor.texto(linha, "cv")]
			_confere(veio == ["1", "137,4", "0,187"], "regime, %s em %s: %s" % [linha, peca.tipo, veio])
	medidor.free()
	lista.free()
