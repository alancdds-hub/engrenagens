extends SceneTree
## Teste de integração da 1.5-2: foco do `CampoUnidade` numa janela virtual (o que o check sem janela não alcança).
## Fora do `checar.sh`. Uso:
##   timeout 120 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 \
##     --resolution 800x600 --script res://teste/integracao_campo.gd
## Tudo entra por `Input.parse_input_event`. Confere: com foco, a tecla W vai para a caixa (prende o teclado); clique
## fora solta o foco, confirma a digitação e o clique ainda chega ao resto da cena; clique dentro mantém o foco;
## Esc desfaz e solta o foco; Enter confirma e solta o foco; digitação inválida volta ao valor bom. Sai com 0 ou 1.

class Espiao extends Node:
	var cliques: int = 0

	func _unhandled_input(evento: InputEvent) -> void:
		var b := evento as InputEventMouseButton
		if b != null and b.pressed:
			cliques += 1


var _falhas: Array[String] = []
var _conferidas: int = 0
var _campo: CampoUnidade = null
var _espiao: Espiao = null
var _mudancas: Array = []


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _confere(condicao: bool, texto: String) -> void:
	_conferidas += 1
	if not condicao:
		_falhas.append(texto)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _clicar(pos: Vector2) -> void:
	var ev := InputEventMouseButton.new()
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = true
	ev.position = pos
	ev.global_position = pos
	Input.parse_input_event(ev)
	await _quadros(2)
	var solta := InputEventMouseButton.new()
	solta.button_index = MOUSE_BUTTON_LEFT
	solta.pressed = false
	solta.position = pos
	solta.global_position = pos
	Input.parse_input_event(solta)
	await _quadros(2)


func _tecla(codigo: Key, caractere: int = 0) -> void:
	var ev := InputEventKey.new()
	ev.keycode = codigo
	ev.physical_keycode = codigo
	ev.unicode = caractere
	ev.pressed = true
	Input.parse_input_event(ev)
	await _quadros(2)
	var solta := InputEventKey.new()
	solta.keycode = codigo
	solta.physical_keycode = codigo
	solta.pressed = false
	Input.parse_input_event(solta)
	await _quadros(2)


func _com_foco() -> void:
	_campo.caixa().grab_focus()
	await _quadros(2)


func _rodar() -> void:
	_espiao = Espiao.new()
	root.add_child(_espiao)
	_campo = CampoUnidade.new("Massa", "kg")
	_campo.position = Vector2(100, 100)
	root.add_child(_campo)
	_campo.definir_si(2.5)
	_campo.mudou.connect(func(v: float) -> void: _mudancas.append(v))
	await _quadros(4)

	await _w_vai_para_a_caixa()
	await _clique_fora()
	await _clique_dentro()
	await _esc()
	await _enter()
	await _invalido_com_clique_fora()

	print("conferidas: ", _conferidas)
	if _falhas.is_empty():
		print("TUDO OK")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		quit(1)


func _fora() -> Vector2:
	return Vector2(600, 500)


func _dentro() -> Vector2:
	return _campo.caixa().get_global_rect().get_center()


func _w_vai_para_a_caixa() -> void:
	await _com_foco()
	_confere(_campo.caixa().has_focus(), "grab_focus deu foco à caixa")
	await _tecla(KEY_W, 119)
	_confere(_campo.texto().contains("w"), "com foco, W é digitada na caixa (veio \"%s\")" % _campo.texto())
	_campo.caixa().text = "2,5 kg" # desfaz a digitação de teste
	_campo.caixa().release_focus()
	await _quadros(2)


func _clique_fora() -> void:
	_mudancas = []
	_espiao.cliques = 0
	await _com_foco()
	_campo.caixa().text = "5 kg"
	await _clicar(_fora())
	_confere(not _campo.caixa().has_focus(), "clique fora solta o foco")
	_confere(_campo.valor_si() == 5.0, "clique fora confirma a digitação (veio %s)" % _campo.valor_si())
	_confere(_mudancas.size() == 1, "clique fora emite mudou uma vez (saiu %d)" % _mudancas.size())
	_confere(_campo.texto() == "5 kg", "texto reformatado (veio \"%s\")" % _campo.texto())
	_confere(_espiao.cliques == 1, "o clique fora ainda chega à cena (chegou %d)" % _espiao.cliques)


func _clique_dentro() -> void:
	_mudancas = []
	await _com_foco()
	await _clicar(_dentro())
	_confere(_campo.caixa().has_focus(), "clique dentro da caixa mantém o foco")
	_confere(_mudancas.is_empty(), "clique dentro não emite mudou")
	_campo.caixa().release_focus()
	await _quadros(2)


func _esc() -> void:
	_mudancas = []
	await _com_foco()
	_campo.caixa().text = "99 kg"
	await _tecla(KEY_ESCAPE)
	_confere(not _campo.caixa().has_focus(), "Esc solta o foco")
	_confere(_campo.texto() == "5 kg", "Esc desfaz a digitação (veio \"%s\")" % _campo.texto())
	_confere(_campo.valor_si() == 5.0 and _mudancas.is_empty(), "Esc não muda o valor")


func _enter() -> void:
	_mudancas = []
	await _com_foco()
	_campo.caixa().text = "6 kg"
	await _tecla(KEY_ENTER)
	_confere(not _campo.caixa().has_focus(), "Enter solta o foco")
	_confere(_campo.valor_si() == 6.0, "Enter confirma (veio %s)" % _campo.valor_si())
	_confere(_mudancas.size() == 1, "Enter emite mudou uma vez (saiu %d)" % _mudancas.size())


func _invalido_com_clique_fora() -> void:
	_mudancas = []
	await _com_foco()
	_campo.caixa().text = "abc"
	await _clicar(_fora())
	_confere(_campo.valor_si() == 6.0 and _campo.texto() == "6 kg", "texto inválido volta ao valor bom")
	_confere(_mudancas.is_empty(), "texto inválido não emite mudou")
	_confere(_campo.ultimo_erro() != "", "texto inválido deixa o erro")
