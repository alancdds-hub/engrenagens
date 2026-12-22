extends RefCounted
## Check da 2.7-3, sem janela: buffer circular, escala, posição na tela e a série ligada à simulação.
## Volante no motor (4 N·m, 1.750 rpm) com carga de 1 N·m: regime em 1.312,5 rpm (escala 2.000).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_buffer_e_escala()
	_serie()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _buffer_e_escala() -> void:
	var g := GraficoTempo.new()
	_confere(g.quantidade() == 0 and g.valores().is_empty(), "começa vazio")
	for i in 400:
		g.amostrar(float(i))
	var v: PackedFloat32Array = g.valores()
	_confere(v.size() == 301 and v[0] == 99.0 and v[1] == 100.0 and v[300] == 399.0, "buffer cheio guarda as 301 últimas, em ordem")
	g.amostrar(NAN)
	g.amostrar(INF)
	_confere(g.valores() == v, "recusa NaN e infinito")
	g.limpar()
	g.amostrar(7.0)
	_confere(g.valores() == PackedFloat32Array([7.0]), "limpar recomeça")
	for caso: Array in [[0.0, 100.0], [100.4, 100.0], [101.0, 200.0], [201.0, 500.0], [501.0, 1000.0], [1312.5, 2000.0], [2001.0, 5000.0], [12000.0, 20000.0], [NAN, 100.0], [INF, 100.0]]:
		_confere(GraficoTempo.fundo_de_escala(caso[0]) == caso[1], "escala de %s: %s" % [caso[0], GraficoTempo.fundo_de_escala(caso[0])])
	var area: Rect2 = GraficoTempo.AREA
	_confere(GraficoTempo.ponto(0, 301, 0.0, 100.0).is_equal_approx(Vector2(area.position.x, area.end.y)), "10 s atrás, 0 rpm: canto de baixo à esquerda")
	_confere(GraficoTempo.ponto(300, 301, 100.0, 100.0).is_equal_approx(Vector2(area.end.x, area.position.y)), "agora, fundo: canto de cima à direita")
	_confere(GraficoTempo.ponto(0, 1, 50.0, 100.0).is_equal_approx(Vector2(area.end.x, area.get_center().y)), "uma amostra: borda direita, meio")
	g.free()


func _serie() -> void:
	var lista := ListaPecas.new()
	var relogio := RelogioSim.new()
	var vol := PecaVolante.new()
	lista.adicionar(vol)
	var motor := PecaMotor.new()
	lista.adicionar(motor)
	var eixo := PecaEixo.new()
	lista.adicionar(eixo)
	LigacaoPecas.ligar(lista, vol.id, motor.id)
	vol.carga = 1.0
	var sim := SimRotacao.new(lista, relogio)
	var selecao := Selecao.new(lista)
	var g := GraficoTempo.new(selecao, sim)
	g.atualizar()
	_confere(not g.visible, "sem seleção: escondido")
	selecao.selecionar(motor)
	g.atualizar()
	_confere(not g.visible, "motor: escondido")
	selecao.selecionar(vol)
	g.atualizar()
	_confere(g.visible and g.quantidade() == 0, "volante no motor: visível e vazio")
	relogio.iniciar()
	for i in 60: # 1 s = 240 sub-passos = 30 amostras
		relogio.avancar(1.0 / 60.0)
	_confere(g.quantidade() == 30, "1 s: %d amostras" % g.quantidade())
	var v: PackedFloat32Array = g.valores()
	var rpm: float = absf(sim.omega(vol)) / Unidades.RPM
	_confere(rpm > 1.0 and absf(v[-1] - rpm) < 0.001 and v[0] < v[-1], "última amostra é a rpm de agora (%f, %f)" % [v[-1], rpm])
	relogio.pausar()
	relogio.avancar(1.0)
	_confere(g.quantidade() == 30, "pausado não amostra")
	relogio.iniciar()
	for i in 9000:
		relogio.avancar(1.0 / 60.0)
	v = g.valores()
	_confere(v.size() == 301 and absf(v[0] - 1312.5) < 1.3 and absf(v[-1] - 1312.5) < 1.3, "regime: 1.312,5 rpm (%f a %f)" % [v[0], v[-1]])
	_confere(g.rotulo() == "2.000 rpm", "rótulo: " + g.rotulo())
	selecao.selecionar(eixo)
	g.atualizar()
	_confere(g.visible and g.quantidade() == 0, "outra peça: série nova")
	for i in 60:
		relogio.avancar(1.0 / 60.0)
	_confere(g.quantidade() == 30 and g.valores()[-1] == 0.0, "eixo parado: zeros")
	g.free()
	lista.free()
