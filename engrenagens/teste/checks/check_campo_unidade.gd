extends RefCounted
## Check da 1.5-2: `CampoUnidade`, sem janela. O foco de verdade (Enter, Esc e clique fora com a caixa em foco) é
## conferido à parte, com janela virtual (`integracao_campo.gd`).
## Confere: começa em 0 e mostra a unidade; `definir_si` mostra em pt-BR e não emite `mudou`; digitar aceita vírgula,
## unidade diferente da da tela ("2500 g" num campo de kg), milhar e sem unidade; `mudou` só sai quando o valor muda;
## entrada inválida (letras, vazio, unidade de outra grandeza, número malformado) volta ao último valor bom, avisa
## por `invalido` e não emite `mudou`; confirmar sem editar não troca o valor arredondado; NaN e infinito ignorados;
## unidade desconhecida não quebra; Esc desfaz; Enter confirma.

var _erros: Array = []
var _mudancas: Array = []
var _avisos: Array = []


func rodar() -> Array:
	_erros = []
	_comeca_em_zero()
	_definir_de_fora()
	_digitar_valido()
	_so_emite_se_mudou()
	_digitar_invalido()
	_nao_perde_casas()
	_valor_de_fora_invalido()
	_unidade_desconhecida()
	_esc_e_enter()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _novo(rotulo: String, unidade: String, casas: int = 2) -> CampoUnidade:
	var c := CampoUnidade.new(rotulo, unidade, casas)
	_mudancas = []
	_avisos = []
	c.mudou.connect(func(v: float) -> void: _mudancas.append(v))
	c.invalido.connect(func(m: String) -> void: _avisos.append(m))
	return c


func _perto(a: float, b: float) -> bool:
	return absf(a - b) <= 1e-9 * maxf(1.0, absf(b))


func _comeca_em_zero() -> void:
	var c := _novo("Massa", "kg")
	_confere(c.valor_si() == 0.0, "começa com valor 0")
	_confere(c.texto() == "0 kg", "começa mostrando \"0 kg\" (veio \"%s\")" % c.texto())
	_confere(c.unidade() == "kg", "guarda a unidade da tela")
	_confere(c.ultimo_erro() == "", "começa sem erro")
	c.free()


func _definir_de_fora() -> void:
	var c := _novo("Massa", "kg")
	_confere(c.definir_si(2.5), "definir_si(2.5) devolve true")
	_confere(c.texto() == "2,5 kg", "2,5 aparece com vírgula (veio \"%s\")" % c.texto())
	_confere(c.valor_si() == 2.5, "valor_si guarda 2,5")
	_confere(_mudancas.is_empty(), "definir_si não emite mudou")
	c.definir_si(1234.5)
	_confere(c.texto() == "1.234,5 kg", "milhar com ponto (veio \"%s\")" % c.texto())
	var m := _novo("Raio", "cm")
	m.definir_si(0.05) # 0,05 m = 5 cm
	_confere(m.texto() == "5 cm", "0,05 m aparece como 5 cm (veio \"%s\")" % m.texto())
	c.free()
	m.free()


func _digitar_valido() -> void:
	var c := _novo("Massa", "kg")
	c.definir_si(2.5)
	_confere(c.digitar("3,25 kg"), "\"3,25 kg\" é aceito")
	_confere(_perto(c.valor_si(), 3.25), "3,25 kg guardado (veio %s)" % c.valor_si())
	_confere(_mudancas.size() == 1 and _perto(_mudancas[0], 3.25), "mudou saiu uma vez com 3,25")
	_confere(c.texto() == "3,25 kg", "texto reformatado (veio \"%s\")" % c.texto())
	_confere(c.digitar("2500 g"), "\"2500 g\" num campo de kg é aceito")
	_confere(_perto(c.valor_si(), 2.5), "2500 g vira 2,5 kg (veio %s)" % c.valor_si())
	_confere(c.texto() == "2,5 kg", "volta a mostrar em kg (veio \"%s\")" % c.texto())
	_confere(c.digitar("4"), "sem unidade usa a da tela")
	_confere(_perto(c.valor_si(), 4.0) and c.texto() == "4 kg", "\"4\" vira 4 kg (veio \"%s\")" % c.texto())
	_confere(c.digitar("1.234,5 g"), "milhar e vírgula em gramas é aceito")
	_confere(_perto(c.valor_si(), 1.2345), "1.234,5 g = 1,2345 kg (veio %s)" % c.valor_si())
	var m := _novo("Raio", "cm")
	_confere(m.digitar("30 mm") and _perto(m.valor_si(), 0.03), "30 mm num campo de cm = 0,03 m")
	_confere(m.texto() == "3 cm", "30 mm aparece como 3 cm (veio \"%s\")" % m.texto())
	c.free()
	m.free()


func _so_emite_se_mudou() -> void:
	var c := _novo("Massa", "kg")
	c.definir_si(2.5)
	c.digitar("2,5 kg")
	c.digitar("2500 g") # o mesmo valor escrito de outro jeito
	c.digitar("2,5")
	_confere(_mudancas.is_empty(), "o mesmo valor, escrito de 3 jeitos, não emite mudou (saiu %d)" % _mudancas.size())
	c.digitar("2,6")
	_confere(_mudancas.size() == 1, "valor diferente emite mudou uma vez")
	c.free()


func _digitar_invalido() -> void:
	var c := _novo("Massa", "kg")
	c.definir_si(2.5)
	var ruins: Array = ["abc", "", "   ", "5 km/h", "1,2,3", "kg", "--3 kg", "5 xyz"]
	for ruim: String in ruins:
		_avisos = []
		var aceito: bool = c.digitar(ruim)
		_confere(not aceito, "\"%s\" deveria ser rejeitado" % ruim)
		_confere(c.valor_si() == 2.5, "\"%s\" não pode mudar o valor (ficou %s)" % [ruim, c.valor_si()])
		_confere(c.texto() == "2,5 kg", "\"%s\": o texto volta a \"2,5 kg\" (veio \"%s\")" % [ruim, c.texto()])
		_confere(_avisos.size() == 1, "\"%s\" emite invalido uma vez (saiu %d)" % [ruim, _avisos.size()])
		_confere(c.ultimo_erro() != "", "\"%s\" deixa o texto do erro" % ruim)
	_confere(_mudancas.is_empty(), "entrada inválida nunca emite mudou")
	c.digitar("3 kg")
	_confere(c.ultimo_erro() == "", "um valor bom limpa o erro")
	c.free()


## Entrar no campo e sair sem digitar não pode trocar o valor verdadeiro pelo texto arredondado.
func _nao_perde_casas() -> void:
	var c := _novo("Raio", "cm", 2)
	c.definir_si(0.0123456) # mostra "1,23 cm"; o valor verdadeiro tem mais casas
	_confere(c.texto() == "1,23 cm", "mostra 1,23 cm (veio \"%s\")" % c.texto())
	_confere(c.confirmar(), "confirmar sem editar devolve true")
	_confere(c.valor_si() == 0.0123456, "confirmar sem editar não muda o valor (veio %s)" % c.valor_si())
	_confere(_mudancas.is_empty(), "confirmar sem editar não emite mudou")
	c.free()


func _valor_de_fora_invalido() -> void:
	var c := _novo("Massa", "kg")
	c.definir_si(2.5)
	_confere(not c.definir_si(NAN), "NaN é recusado")
	_confere(not c.definir_si(INF), "infinito é recusado")
	_confere(not c.definir_si(-INF), "menos infinito é recusado")
	_confere(c.valor_si() == 2.5 and c.texto() == "2,5 kg", "depois de NaN e infinito nada mudou")
	c.definir_si(-1.5)
	_confere(c.texto() == "-1,5 kg", "negativo aparece com sinal (veio \"%s\")" % c.texto())
	c.free()


func _unidade_desconhecida() -> void:
	var c := _novo("Coisa", "blargs")
	_confere(c.texto() == "—", "unidade desconhecida mostra \"—\" (veio \"%s\")" % c.texto())
	_confere(not c.digitar("5"), "unidade desconhecida rejeita a digitação sem quebrar")
	_confere(c.valor_si() == 0.0, "e não mexe no valor")
	c.free()


func _esc_e_enter() -> void:
	var c := _novo("Massa", "kg")
	c.definir_si(2.5)
	c.caixa().text = "99 kg"
	var esc := InputEventKey.new()
	esc.keycode = KEY_ESCAPE
	esc.pressed = true
	c.caixa().gui_input.emit(esc)
	_confere(c.texto() == "2,5 kg", "Esc desfaz a digitação (veio \"%s\")" % c.texto())
	_confere(c.valor_si() == 2.5 and _mudancas.is_empty(), "Esc não muda o valor")
	c.caixa().text = "7 kg"
	c.caixa().text_submitted.emit("7 kg")
	_confere(_perto(c.valor_si(), 7.0), "Enter confirma (veio %s)" % c.valor_si())
	_confere(_mudancas.size() == 1, "Enter emite mudou uma vez")
	c.caixa().text = "8 kg"
	c.cancelar()
	_confere(c.texto() == "7 kg" and _perto(c.valor_si(), 7.0), "cancelar() volta ao último valor")
	c.free()
