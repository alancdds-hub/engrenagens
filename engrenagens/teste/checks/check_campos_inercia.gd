extends RefCounted
## Check da 2.2-3: massa e J do volante no painel. Caderno (aço 7850 kg/m³, raio 15 cm, espessura 3 cm):
## m = 16,6465 kg; J = ½·m·r² = 0,18727 kg·m². Com 10 kg manuais: 0,1125. Raio 30 cm (aço): J × 16 = 2,99637.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_casas()
	_campos()
	return _erros


func _casas() -> void:
	_confere(CamposInercia.casas_de(0.18727) == 5 and CamposInercia.casas_de(5.0e7) == 0, "casas do J")
	_confere(CamposInercia.casas_de(0.0) == 0 and CamposInercia.casas_de(NAN) == 0, "casas sem valor")


func _campos() -> void:
	var lista := ListaPecas.new()
	var v := ListaPecas.criar_por_tipo("volante") as PecaVolante
	lista.adicionar(v)
	var selecao := Selecao.new(lista)
	var c := CamposInercia.new(selecao)
	c.atualizar()
	_confere(not c.visible, "sem seleção, escondido")
	selecao.selecionar(v)
	c.atualizar()
	_confere(c.visible, "volante: aparece")
	_texto(c, "16,647 kg", "0,18727 kg·m²", "aço")
	for campo in [c.campo_massa(), c.campo_j()]:
		_confere(not campo.caixa().editable, "só leitura")
	v.definir_massa_manual(10.0)
	c.atualizar()
	_texto(c, "10 kg", "0,1125 kg·m²", "massa manual")
	v.definir_massa_automatica(true)
	v.definir_raio(0.30)
	c.atualizar()
	_confere(absf(c.campo_j().valor_si() - 2.99637) < 3.0e-3, "raio dobrado: J × 16 (%s)" % c.campo_j().texto())
	v.definir_raio(0.001)
	v.definir_massa_manual(0.0001)
	c.atualizar()
	_confere(c.campo_j().texto() == "0,00000000005 kg·m²", "J minúsculo não vira 0 (%s)" % c.campo_j().texto())
	for tipo in ["cilindro", "eixo", "mancal"]:
		var p: Peca = ListaPecas.criar_por_tipo(tipo)
		lista.adicionar(p)
		selecao.selecionar(p)
		c.atualizar()
		_confere(not c.visible, "escondido com " + tipo)
	c.free()
	lista.free()


func _texto(c: CamposInercia, massa: String, j: String, caso: String) -> void:
	_confere(c.campo_massa().texto() == massa, "massa, %s: %s" % [caso, c.campo_massa().texto()])
	_confere(c.campo_j().texto() == j, "J, %s: %s" % [caso, c.campo_j().texto()])


func _confere(ok: bool, msg: String) -> void:
	if not ok:
		_erros.append(msg)
