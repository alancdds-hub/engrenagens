extends RefCounted
## Parte 2.1-2: a linha “Adicionar:” e onde a peça nova nasce. Meias medidas do eixo: (0,0125; 0,0125; 0,25) m.

var _falhas: Array = []


func rodar() -> Array:
	var cena: GDScript = load("res://scripts/principal_adicionar.gd")
	var m := Vector3(0.0125, 0.0125, 0.25)
	_pos(cena, Vector3(3.0, 0.4, 2.0), m, Vector3(3.0, 0.4, 2.0), "fora do cubo: no alvo")
	_pos(cena, Vector3(3.0, -2.0, 2.0), m, Vector3(3.0, 0.0125, 2.0), "alvo sob o piso: apoia no piso")
	_pos(cena, Vector3(0.5, 0.4, 0.5), m, Vector3(0.5, 1.0125, 0.5), "alvo no cubo: sobe")
	_pos(cena, Vector3(1.01, 0.4, 0.5), m, Vector3(1.01, 1.0125, 0.5), "encosta por x: sobe")
	_pos(cena, Vector3(1.02, 0.4, 0.5), m, Vector3(1.02, 0.4, 0.5), "ao lado em x: fica")
	_pos(cena, Vector3(0.5, 0.4, 1.2), m, Vector3(0.5, 1.0125, 1.2), "a ponta em z entra: sobe")
	_pos(cena, Vector3(0.5, 0.4, -0.3), m, Vector3(0.5, 0.4, -0.3), "atrás do cubo: fica")
	_pos(cena, Vector3(0.5, 3.0, 0.5), m, Vector3(0.5, 3.0, 0.5), "acima do cubo: fica")
	_pos(cena, Vector3(1.0e6, 1.0, -1.0e6), m, Vector3(10000.0, 1.0, -10000.0), "limite do arquivo")

	var botoes := BotoesAdicionar.new()
	var avisos: Array = []
	botoes.adicionar.connect(func(t: String) -> void: avisos.append(t))
	for opcao: Array in BotoesAdicionar.OPCOES:
		var peca: Peca = ListaPecas.criar_por_tipo(opcao[0])
		_conf(peca != null, "todo botão tem um tipo que existe: " + String(opcao[0]))
		if peca != null:
			peca.free()
	var b: Button = botoes.botao("eixo")
	_conf(b != null and b.text == "Eixo" and b.focus_mode == Control.FOCUS_NONE, "botão Eixo, sem foco")
	if b != null:
		b.pressed.emit()
	_conf(avisos == ["eixo"], "o botão avisa o tipo (%s)" % str(avisos))
	_conf(botoes.botao("nada") == null, "tipo sem botão")
	botoes.free()
	return _falhas


func _pos(cena: GDScript, alvo: Vector3, meia: Vector3, esperada: Vector3, frase: String) -> void:
	var p: Vector3 = cena.posicao_de_criacao(alvo, meia)
	_conf(p.distance_to(esperada) < 1.0e-5, "%s (deu %s)" % [frase, str(p)])


func _conf(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_falhas.append(mensagem)
