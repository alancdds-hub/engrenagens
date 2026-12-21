extends RefCounted
## Parte 2.4-1: peça motor (dados, arquivo, clique) e encaixe na saída. Saída a (0,16 + 0,05) / 2 = 0,105 m em Z.

var _falhas: Array = []


func rodar() -> Array:
	_peca()
	_encaixe()
	return _falhas


func _peca() -> void:
	var l := ListaPecas.new()
	var m := ListaPecas.criar_por_tipo("motor") as PecaMotor
	_conf(m != null and l.adicionar(m) and m.nome == "Motor 1" and "motor" in ListaPecas.tipos(), "tipo motor")
	if m == null:
		l.free()
		return
	_perto(m.velocidade_alvo, 183.2595714594, "1.750 rpm em rad/s")
	_perto(m.torque_maximo, 4.0, "torque inicial")
	# π(0,06²·0,16 + 0,0125²·0,05) + 0,12·0,02·0,12
	_perto(m.volume(), 0.0021221, "volume")
	_conf(m.definir_velocidade_alvo(100.0) and m.definir_torque_maximo(0.0), "aceita 100 rad/s e 0 N·m")
	for ruim: float in [0.0, -5.0, NAN, INF, 3000.0]:
		_conf(not m.definir_velocidade_alvo(ruim), "recusa velocidade %s" % ruim)
	for ruim: float in [-0.1, NAN, INF, 100001.0]:
		_conf(not m.definir_torque_maximo(ruim), "recusa torque %s" % ruim)
	_conf(m.velocidade_alvo == 100.0 and m.torque_maximo == 0.0, "recusa não muda")
	m.definir_torque_maximo(12.5)
	var texto: String = FormatoProjeto.para_texto(l)
	var outra := ListaPecas.new()
	var erro: String = FormatoProjeto.carregar(texto, outra)
	var n := outra.por_id(m.id) as PecaMotor
	_conf(erro == "" and n != null and n.velocidade_alvo == 100.0 and n.torque_maximo == 12.5, "salva e abre " + erro)
	_conf(FormatoProjeto.para_texto(outra) == texto, "salvar de novo dá o mesmo texto")
	for chave: String in ["velocidade_alvo", "torque_maximo"]:
		var d: Dictionary = m.dados()
		d.erase(chave)
		_conf(m.validar(d) != "", "falta " + chave)
		d[chave] = -1.0
		_conf(m.validar(d) != "", chave + " negativo")
	_perto(m.distancia_do_raio(Vector3(1, 0, 0), Vector3.LEFT), 0.94, "clique na carcaça")
	_perto(m.distancia_do_raio(Vector3(1, 0, 0.11), Vector3.LEFT), 0.9875, "clique na ponta")
	_perto(m.distancia_do_raio(Vector3(1, -0.065, 0), Vector3.LEFT), 0.94, "clique no pé")
	_conf(m.distancia_do_raio(Vector3(1, 0.04, 0.11), Vector3.LEFT) < 0.0, "ao lado da ponta não pega")
	l.free()
	outra.free()


func _encaixe() -> void:
	var l := ListaPecas.new()
	var m := PecaMotor.new()
	var e := PecaEixo.new() # 50 cm
	var v := PecaVolante.new()
	for p: Peca in [m, e, v]:
		l.adicionar(p)
	m.position = Vector3(2, 1, 0)

	e.position = Vector3(2.02, 1, 0.3) # 2 cm de lado; a saída (z 0,105) está dentro do eixo
	_conf(EncaixeMotor.encaixar(l, e) and e.preso_a == m.id and e.position.distance_to(Vector3(2, 1, 0.3)) < 1.0e-5, "eixo encaixa e só anda de lado")
	_conf(EncaixeMotor.desalinhados(l).is_empty(), "alinhado não solta")
	v.position = Vector3(2, 1, 0.105)
	_conf(not EncaixeMotor.encaixar(l, v) and v.preso_a == 0, "saída ocupada recusa o volante")
	e.position.x = 2.04
	_conf(EncaixeMotor.desalinhados(l) == [e], "fora de linha: solta")
	_conf(not EncaixeMotor.encaixar(l, e) and e.preso_a == 0, "4 cm: não encaixa e solta")
	e.position = Vector3(2, 1, 0.36) # começa em z 0,11, depois da saída
	_conf(not EncaixeMotor.encaixar(l, e), "eixo além da saída")
	e.position = Vector3(2, 1, 0.3)
	e.rotation.y = PI / 2.0
	_conf(not EncaixeMotor.encaixar(l, e), "eixo atravessado")
	e.position = Vector3(5, 1, 0)

	v.position = Vector3(2, 1.02, 0.12)
	_conf(EncaixeMotor.encaixar(l, v) and v.preso_a == m.id and v.position.distance_to(Vector3(2, 1, 0.12)) < 1.0e-5, "volante encaixa na ponta")
	v.position.z = 0.0 # dentro da carcaça
	_conf(EncaixeMotor.desalinhados(l) == [v], "volante fora da ponta solta")
	_conf(not EncaixeMotor.encaixar(l, v) and v.preso_a == 0, "no meio do motor não encaixa")
	v.position.z = 0.2
	_conf(not EncaixeMotor.encaixar(l, v), "além da ponta não encaixa")

	var longe := PecaMotor.new()
	l.adicionar(longe)
	longe.position = Vector3(2.025, 1, 0)
	v.position = Vector3(2.02, 1, 0.105)
	_conf(EncaixeMotor.motor_para(l, v) == longe.id, "dois motores: o mais perto")
	l.free()


func _perto(deu: float, certo: float, frase: String) -> void:
	_conf(absf(deu - certo) <= maxf(absf(certo) * 0.001, 1.0e-9), "%s (deu %s)" % [frase, deu])


func _conf(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append(mensagem)
