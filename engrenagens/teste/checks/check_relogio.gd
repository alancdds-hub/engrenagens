extends RefCounted
## Check da parte 0.5: relógio de simulação em passo fixo (sem janela). Respostas de caderno, tolerância 0,1%
## (valores que valem 0 usam tolerância absoluta de 1e-6). Contagens de sub-passos são inteiras e exatas.
## Caderno: 1/240 s por sub-passo; a 60 Hz são 4 por quadro; 1 s de simulação = 240 sub-passos;
## velocidade 2× = 8 por quadro, 0,5× = 2, 0,25× = 1, 0,1× = 0,4 (1 s simulado em 10 s reais).

const QUADRO: float = 1.0 / 60.0 # delta de um quadro de física a 60 Hz

var _erros: Array = []
var _dts: Array = [] # dt de cada sub-passo visto
var _contagem: int = 0
var _falhar_no: int = -1 # número do sub-passo em que o "gancho" acha NaN (-1 = nunca)
var _relogio_do_gancho: RelogioSim
var _avisos_mudou: int = 0


func rodar() -> Array:
	_erros = []
	_constantes()
	_estado_inicial_e_pausa()
	_passo_fixo()
	_velocidades()
	_troca_de_velocidade_no_meio()
	_passo_a_passo()
	_pausa_e_retomada()
	_valores_invalidos()
	_erro_no_meio_do_quadro()
	_delta_invalido()
	_teto_por_chamada()
	_sinal_mudou()
	_determinismo()
	_texto_do_tempo()
	return _erros


func _perto(valor: float, esperado: float, nome: String) -> void:
	var tol: float = maxf(0.001 * absf(esperado), 1.0e-6)
	if absf(valor - esperado) > tol:
		_erros.append("%s: veio %s, esperado %s" % [nome, valor, esperado])


func _igual(valor: int, esperado: int, nome: String) -> void:
	if valor != esperado:
		_erros.append("%s: veio %s, esperado %s" % [nome, valor, esperado])


func _verdade(cond: bool, nome: String) -> void:
	if not cond:
		_erros.append(nome)


# Roda `quadros` quadros de 1/60 s e devolve o total de sub-passos feitos neles.
func _rodar_quadros(r: RelogioSim, quadros: int) -> int:
	var total: int = 0
	for i in quadros:
		total += r.avancar(QUADRO)
	return total


func _ao_subpasso(dt: float) -> void:
	_dts.append(dt)
	_contagem += 1
	if _falhar_no > 0 and _contagem == _falhar_no:
		_relogio_do_gancho.verificar(NAN, "posição da peça de teste")


func _constantes() -> void:
	_perto(RelogioSim.PASSO * 240.0, 1.0, "240 sub-passos = 1 s")
	_perto(RelogioSim.PASSO * float(RelogioSim.SUBPASSOS_POR_QUADRO), QUADRO, "4 sub-passos = 1/60 s")
	_igual(RelogioSim.VELOCIDADES.size(), 5, "5 velocidades")
	var esperadas: Array = [0.1, 0.25, 0.5, 1.0, 2.0]
	for i in esperadas.size():
		_perto(RelogioSim.VELOCIDADES[i], esperadas[i], "velocidade %d" % i)
	_perto(RelogioSim.VELOCIDADES[RelogioSim.INDICE_PADRAO], 1.0, "velocidade padrão é 1×")


func _estado_inicial_e_pausa() -> void:
	var r := RelogioSim.new()
	_verdade(not r.rodando, "começa pausado")
	_igual(r.subpassos, 0, "começa com 0 sub-passos")
	_perto(r.tempo(), 0.0, "começa em 0 s")
	_perto(r.velocidade(), 1.0, "começa em 1×")
	_verdade(r.aviso == "", "começa sem aviso")
	# Pausado: o tempo real passa e nada simula.
	_igual(_rodar_quadros(r, 600), 0, "pausado não faz sub-passos")
	_igual(r.subpassos, 0, "pausado: contador parado")


func _passo_fixo() -> void:
	var r := RelogioSim.new()
	_dts = []
	r.subpasso.connect(_ao_subpasso)
	r.iniciar()
	# 1×: exatamente 4 sub-passos em cada quadro de 1/60 s.
	var todos_quatro: bool = true
	for i in 600:
		if r.avancar(QUADRO) != 4:
			todos_quatro = false
	_verdade(todos_quatro, "1×: sempre 4 sub-passos por quadro")
	_igual(r.subpassos, 2400, "10 s a 1× = 2400 sub-passos")
	_perto(r.tempo(), 10.0, "10 s a 1× = 10 s simulados")
	_igual(_dts.size(), 2400, "o sinal subpasso saiu 2400 vezes")
	var todos_iguais: bool = true
	for dt in _dts:
		if absf(float(dt) - RelogioSim.PASSO) > 1.0e-15:
			todos_iguais = false
	_verdade(todos_iguais, "todo sub-passo tem dt = 1/240 s")
	# Longa duração: 100 s a 1× sem desvio de contagem.
	var r2 := RelogioSim.new()
	r2.iniciar()
	_rodar_quadros(r2, 6000)
	_igual(r2.subpassos, 24000, "100 s a 1× = 24000 sub-passos, sem desvio")
	# O passo não depende do tamanho do quadro: 120 Hz (quadros de 1/120 s) dá os mesmos 240 por segundo.
	var r3 := RelogioSim.new()
	r3.iniciar()
	for i in 120:
		r3.avancar(1.0 / 120.0)
	_igual(r3.subpassos, 240, "120 quadros de 1/120 s = 240 sub-passos")
	# Quadros "quebrados" (144 Hz, 50 Hz): em ponto flutuante a conta chega a 3,9999999999999996; a tolerância
	# não pode deixar escapar um sub-passo. 10 s reais a 144 Hz = 2400; 10 s reais a 50 Hz e 0,1× = 240.
	var r4 := RelogioSim.new()
	r4.iniciar()
	for i in 1440:
		r4.avancar(1.0 / 144.0)
	_igual(r4.subpassos, 2400, "1440 quadros de 1/144 s a 1× = 2400 sub-passos")
	var r5 := RelogioSim.new()
	r5.definir_velocidade(0)
	r5.iniciar()
	for i in 500:
		r5.avancar(1.0 / 50.0)
	_igual(r5.subpassos, 240, "500 quadros de 1/50 s a 0,1× = 240 sub-passos")


func _velocidades() -> void:
	# 10 s reais (600 quadros) em cada velocidade.
	var esperado: Array = [240, 600, 1200, 2400, 4800] # 0,1× 0,25× 0,5× 1× 2×
	for i in esperado.size():
		var r := RelogioSim.new()
		r.definir_velocidade(i)
		r.iniciar()
		_rodar_quadros(r, 600)
		_igual(r.subpassos, int(esperado[i]), "10 s reais na velocidade %d" % i)
		_perto(r.tempo(), float(esperado[i]) / 240.0, "tempo simulado na velocidade %d" % i)
	# Por quadro: 2× = 8, 0,5× = 2, 0,25× = 1.
	var r2 := RelogioSim.new()
	r2.definir_velocidade(4)
	r2.iniciar()
	_igual(r2.avancar(QUADRO), 8, "2×: 8 por quadro")
	var r3 := RelogioSim.new()
	r3.definir_velocidade(2)
	r3.iniciar()
	_igual(r3.avancar(QUADRO), 2, "0,5×: 2 por quadro")
	# 0,1×: 0,4 por quadro, então nunca mais de 1 por quadro e 4 sub-passos a cada 10 quadros.
	var r4 := RelogioSim.new()
	r4.definir_velocidade(0)
	r4.iniciar()
	var max_por_quadro: int = 0
	var em_dez: int = 0
	for i in 10:
		var n: int = r4.avancar(QUADRO)
		max_por_quadro = maxi(max_por_quadro, n)
		em_dez += n
	_igual(max_por_quadro, 1, "0,1×: no máximo 1 por quadro")
	_igual(em_dez, 4, "0,1×: 4 sub-passos em 10 quadros")
	# Índice fora da faixa fica dentro da faixa.
	var r5 := RelogioSim.new()
	r5.definir_velocidade(99)
	_igual(r5.indice_velocidade, 4, "índice alto vira o último")
	r5.definir_velocidade(-3)
	_igual(r5.indice_velocidade, 0, "índice negativo vira o primeiro")


func _troca_de_velocidade_no_meio() -> void:
	# 1 s a 1× (240) + 1 s a 2× (480) + 1 s a 0,5× (120) = 840 sub-passos, tempo simulado 3,5 s.
	var r := RelogioSim.new()
	r.iniciar()
	_rodar_quadros(r, 60)
	r.definir_velocidade(4)
	_rodar_quadros(r, 60)
	r.definir_velocidade(2)
	_rodar_quadros(r, 60)
	_igual(r.subpassos, 840, "trocar a velocidade no meio: 240 + 480 + 120")
	_perto(r.tempo(), 3.5, "tempo simulado 3,5 s")


func _passo_a_passo() -> void:
	var r := RelogioSim.new()
	_dts = []
	r.subpasso.connect(_ao_subpasso)
	# Pausado: um passo = 4 sub-passos (1/60 s) no próximo quadro, e depois nada.
	r.passo_a_passo()
	_verdade(not r.rodando, "passo a passo continua pausado")
	_igual(r.subpassos, 0, "o passo só roda no próximo avancar")
	_igual(r.avancar(QUADRO), 4, "um passo = 4 sub-passos")
	_igual(r.avancar(QUADRO), 0, "depois do passo, nada")
	_perto(r.tempo(), 1.0 / 60.0, "um passo = 1/60 s")
	# Três passos seguidos antes do quadro: 12 sub-passos.
	r.passo_a_passo()
	r.passo_a_passo()
	r.passo_a_passo()
	_igual(r.avancar(QUADRO), 12, "três passos = 12 sub-passos")
	# Passo com a simulação rodando: pausa e faz só o passo (4 do passo; o quadro rodando não soma).
	var r2 := RelogioSim.new()
	r2.iniciar()
	_rodar_quadros(r2, 5)
	r2.passo_a_passo()
	_verdade(not r2.rodando, "passo a passo pausa quem estava rodando")
	_igual(r2.avancar(QUADRO), 4, "passo depois de rodar: 4 sub-passos")
	_igual(r2.subpassos, 24, "20 do play + 4 do passo")


func _pausa_e_retomada() -> void:
	var r := RelogioSim.new()
	r.iniciar()
	_igual(_rodar_quadros(r, 10), 40, "10 quadros rodando = 40")
	r.pausar()
	_igual(_rodar_quadros(r, 10), 0, "10 quadros pausado = 0")
	r.alternar() # volta a rodar
	_verdade(r.rodando, "alternar retoma")
	_igual(_rodar_quadros(r, 10), 40, "10 quadros depois de retomar = 40")
	_igual(r.subpassos, 80, "total 80")
	r.alternar()
	_verdade(not r.rodando, "alternar pausa")
	# Pausar e retomar no meio de uma fração (0,1×) não perde nem inventa sub-passo.
	var r2 := RelogioSim.new()
	r2.definir_velocidade(0)
	r2.iniciar()
	_rodar_quadros(r2, 3) # 1,2 sub-passo: 1 feito, sobra 0,2
	r2.pausar()
	_rodar_quadros(r2, 50)
	r2.iniciar()
	_rodar_quadros(r2, 7) # +2,8: 0,2 + 2,8 = 3,0 -> 3 (total 4)
	_igual(r2.subpassos, 4, "0,1×: 10 quadros rodando em dois pedaços = 4")


func _valores_invalidos() -> void:
	var r := RelogioSim.new()
	r.iniciar()
	_verdade(r.verificar(1.5, "x"), "número normal passa")
	_verdade(r.verificar(0.0, "x"), "zero passa")
	_verdade(r.verificar(-1.0e30, "x"), "número grande passa")
	_verdade(r.verificar_vetor(Vector3(1, 2, 3), "v"), "vetor normal passa")
	_verdade(r.rodando and r.aviso == "", "valor normal não pausa nem avisa")
	_verdade(not r.verificar(NAN, "velocidade da roda"), "NaN é recusado")
	_verdade(not r.rodando, "NaN pausa")
	_verdade(r.aviso.contains("velocidade da roda"), "o aviso diz qual valor")
	_verdade(r.aviso.contains("pausada"), "o aviso diz que pausou")
	var r2 := RelogioSim.new()
	r2.iniciar()
	_verdade(not r2.verificar(INF, "torque"), "infinito é recusado")
	_verdade(not r2.rodando and r2.aviso != "", "infinito pausa e avisa")
	var r3 := RelogioSim.new()
	r3.iniciar()
	_verdade(not r3.verificar(-INF, "torque"), "menos infinito é recusado")
	var r4 := RelogioSim.new()
	r4.iniciar()
	_verdade(not r4.verificar_vetor(Vector3(1.0, NAN, 3.0), "posição"), "vetor com NaN é recusado")
	_verdade(not r4.rodando and r4.aviso.contains("posição"), "vetor com NaN pausa e avisa")
	# Depois do erro, nenhum quadro simula; apertar play limpa o aviso e volta a rodar.
	_igual(_rodar_quadros(r4, 10), 0, "depois do erro, pausado")
	r4.iniciar()
	_verdade(r4.rodando and r4.aviso == "", "play limpa o aviso")
	_igual(_rodar_quadros(r4, 10), 40, "e a simulação volta")


func _erro_no_meio_do_quadro() -> void:
	# Um sub-passo (o 3º) acha NaN: o resto do quadro não roda, pausa, e o contador mostra só os 3 feitos.
	var r := RelogioSim.new()
	_relogio_do_gancho = r
	_contagem = 0
	_falhar_no = 3
	r.subpasso.connect(_ao_subpasso)
	r.iniciar()
	var feitos: int = r.avancar(QUADRO)
	_falhar_no = -1
	_igual(feitos, 3, "erro no 3º sub-passo: só 3 feitos no quadro")
	_igual(r.subpassos, 3, "contador = 3")
	_verdade(not r.rodando, "pausou")
	_verdade(r.aviso != "", "avisou")
	_igual(r.avancar(QUADRO), 0, "e o quadro seguinte não simula")


func _delta_invalido() -> void:
	for ruim in [NAN, INF, -INF, -0.01]:
		var r := RelogioSim.new()
		r.iniciar()
		_igual(r.avancar(ruim), 0, "delta inválido (%s) não simula" % str(ruim))
		_verdade(not r.rodando and r.aviso != "", "delta inválido (%s) pausa e avisa" % str(ruim))
	# Delta zero é válido: não simula e não avisa.
	var r2 := RelogioSim.new()
	r2.iniciar()
	_igual(r2.avancar(0.0), 0, "delta 0 não simula")
	_verdade(r2.rodando and r2.aviso == "", "delta 0 não é erro")


func _teto_por_chamada() -> void:
	# Um quadro de 10 s reais (travou, por exemplo): faz só o teto e descarta o resto, sem laço gigante.
	var r := RelogioSim.new()
	r.iniciar()
	_igual(r.avancar(10.0), RelogioSim.MAX_SUBPASSOS_POR_CHAMADA, "quadro enorme faz só o teto")
	_igual(r.descartados, 2400 - RelogioSim.MAX_SUBPASSOS_POR_CHAMADA, "o excesso é contado como descartado")
	_igual(r.avancar(QUADRO), 4, "depois do quadro enorme, volta ao normal")


func _ao_mudar() -> void:
	_avisos_mudou += 1


func _sinal_mudou() -> void:
	var r := RelogioSim.new()
	r.mudou.connect(_ao_mudar)
	_avisos_mudou = 0
	r.iniciar()
	r.pausar()
	r.alternar()
	r.definir_velocidade(1)
	r.passo_a_passo()
	_igual(_avisos_mudou, 5, "iniciar, pausar, alternar, velocidade e passo emitem mudou")
	r.verificar(NAN, "x")
	_igual(_avisos_mudou, 6, "NaN emite mudou")
	r.avancar(QUADRO) # quadro normal não precisa avisar a tela por sinal
	_igual(_avisos_mudou, 6, "avançar sem erro não emite mudou")


func _determinismo() -> void:
	# Duas execuções com a mesma sequência de comandos e de deltas dão resultado idêntico.
	var a: Array = _roteiro()
	var b: Array = _roteiro()
	_verdade(a == b, "a mesma sequência dá o mesmo resultado nas duas execuções")
	_verdade(a.size() > 100, "o roteiro rodou de verdade")


# Roteiro misto (play, pausa, velocidades, passos, deltas irregulares); devolve a contagem por quadro e o total.
func _roteiro() -> Array:
	var r := RelogioSim.new()
	var saida: Array = []
	var deltas: Array = [QUADRO, QUADRO, 0.02, 0.0, QUADRO, 0.001, 0.05, QUADRO]
	r.iniciar()
	for i in 300:
		if i == 40:
			r.definir_velocidade(0)
		if i == 90:
			r.pausar()
		if i == 100:
			r.passo_a_passo()
		if i == 120:
			r.definir_velocidade(4)
			r.iniciar()
		if i == 200:
			r.definir_velocidade(2)
		saida.append(r.avancar(float(deltas[i % deltas.size()])))
	saida.append(r.subpassos)
	saida.append(r.tempo())
	return saida


func _texto_do_tempo() -> void:
	_verdade(RelogioSim.texto_tempo(0.0) == "0,000 s", "0 s: veio '%s'" % RelogioSim.texto_tempo(0.0))
	_verdade(RelogioSim.texto_tempo(1.25) == "1,250 s", "1,25 s: veio '%s'" % RelogioSim.texto_tempo(1.25))
	_verdade(RelogioSim.texto_tempo(1.0 / 60.0) == "0,017 s", "1/60 s: veio '%s'" % RelogioSim.texto_tempo(1.0 / 60.0))
	_verdade(RelogioSim.texto_tempo(1234.5678) == "1.234,568 s", "1234,5678 s: veio '%s'" % RelogioSim.texto_tempo(1234.5678))
