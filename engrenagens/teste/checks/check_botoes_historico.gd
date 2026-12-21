extends RefCounted
## Parte 1.7-5: o componente dos botões Desfazer e Refazer.


func rodar() -> Array:
	var falhas: Array = []
	var b := BotoesHistorico.new()
	var avisos: Array[String] = []
	b.desfazer.connect(func() -> void: avisos.append("d"))
	b.refazer.connect(func() -> void: avisos.append("r"))
	for caso: Array in [[false, false], [true, false], [false, true], [true, true]]:
		b.definir_pode(caso[0], caso[1])
		if b.botao_desfazer().disabled == caso[0] or b.botao_refazer().disabled == caso[1]:
			falhas.append("ligar e desligar errado em %s" % str(caso))
	b.botao_desfazer().pressed.emit()
	b.botao_refazer().pressed.emit()
	if avisos != ["d", "r"]:
		falhas.append("sinais trocados: %s" % str(avisos))
	for botao: Button in [b.botao_desfazer(), b.botao_refazer()]:
		if botao.focus_mode != Control.FOCUS_NONE:
			falhas.append("botão com foco (o Espaço deixaria de simular)")
	b.free()
	return falhas
