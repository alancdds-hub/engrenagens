extends RefCounted
## Check da 2.7-4, sem janela: peça medida (fixa ou selecionada), a caixa e a série do gráfico.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	var lista := ListaPecas.new()
	var relogio := RelogioSim.new()
	var vol := PecaVolante.new()
	lista.adicionar(vol)
	var motor := PecaMotor.new()
	lista.adicionar(motor)
	var mancal := PecaMancal.new()
	lista.adicionar(mancal)
	LigacaoPecas.ligar(lista, vol.id, motor.id)
	var sim := SimRotacao.new(lista, relogio)
	var sel := Selecao.new(lista)
	var med := Medicao.new(lista, sel)
	var caixa := CamposMedicao.new(sel, med, sim)
	var grafico := GraficoTempo.new(med, sim)

	_confere(med.peca() == null and med.fixa() == null, "nada selecionado: nada medido")
	sel.selecionar(mancal)
	caixa.atualizar()
	_confere(med.peca() == mancal and not caixa.visible, "sem fixa segue a seleção; mancal sem caixa")
	sel.selecionar(vol)
	caixa.atualizar()
	_confere(caixa.visible and not caixa.button_pressed and caixa.text == "Fixar medidores", "volante: caixa desmarcada")
	caixa.button_pressed = true
	_confere(med.fixa() == vol and caixa.button_pressed, "marcar fixa o volante")
	grafico.atualizar()
	grafico.amostrar(10.0)
	sel.selecionar(mancal)
	caixa.atualizar()
	grafico.atualizar()
	_confere(med.peca() == vol, "outra selecionada: continua no volante")
	_confere(caixa.visible and caixa.button_pressed and caixa.text.begins_with("Medindo: "), "no mancal dá para soltar")
	_confere(grafico.quantidade() == 1, "a série não apaga ao trocar de seleção")
	sel.limpar()
	caixa.atualizar()
	_confere(med.peca() == vol and not caixa.visible, "sem seleção a fixa continua")
	var fora := PecaVolante.new()
	_confere(not med.fixar(fora) and med.fixa() == vol, "recusa peça fora da lista")
	fora.free()
	sel.selecionar(mancal)
	caixa.button_pressed = false
	_confere(med.fixa() == null and med.peca() == mancal, "desmarcar volta a seguir a seleção")
	med.fixar(vol)
	lista.remover(vol.id)
	_confere(med.fixa() == null and med.peca() == mancal, "excluir a fixa solta sozinho")

	caixa.free()
	grafico.free()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)
