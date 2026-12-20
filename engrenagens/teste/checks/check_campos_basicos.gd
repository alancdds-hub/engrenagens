extends RefCounted
## Check da 1.5-3 (parte A): limites e modo derivado do `CampoUnidade`, e `CampoTexto`. Sem janela.
## Confere: limite recusa abaixo e acima (e aceita o limite exato) sem emitir `mudou`; derivado sem edição não
## aceita digitação (caixa não editável), derivado editável aceita; sair do derivado devolve a cor; texto: aceita,
## apara espaços, recusa vazio e nome longo, `definir` de fora não emite `mudou`, repetir o mesmo texto não emite.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_limites()
	_derivado()
	_texto()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _limites() -> void:
	var c := CampoUnidade.new("X", "m", 3)
	var mud: Array = []
	var avi: Array = []
	c.mudou.connect(func(v: float) -> void: mud.append(v))
	c.invalido.connect(func(m: String) -> void: avi.append(m))
	c.definir_limites(-10.0, 10.0)
	_confere(c.digitar("5"), "5 m dentro do limite deveria passar")
	_confere(not c.digitar("10,01"), "10,01 m deveria ser recusado (máximo 10)")
	_confere(not c.digitar("-11 m"), "-11 m deveria ser recusado (mínimo -10)")
	_confere(c.digitar("10"), "o limite exato (10 m) deveria passar")
	_confere(c.digitar("-1000 cm"), "-1000 cm = -10 m (limite exato) deveria passar")
	_confere(mud == [5.0, 10.0, -10.0], "mudou deveria sair só nos aceitos, saiu: " + str(mud))
	_confere(avi.size() == 2, "deveria avisar 2 recusas, avisou %d" % avi.size())
	_confere(c.valor_si() == -10.0, "depois da recusa o valor bom deveria ficar")
	_confere(avi.size() == 2 and avi[0].contains("limite"), "o aviso deveria falar do limite")
	c.free()


func _derivado() -> void:
	var c := CampoUnidade.new("Volume", "L", 3)
	c.definir_derivado(true)
	_confere(not c.caixa().editable, "derivado sem edição: a caixa não deveria ser editável")
	c.definir_derivado(true, true)
	_confere(c.caixa().editable, "derivado editável: a caixa deveria aceitar digitação")
	_confere(c.caixa().has_theme_color_override("font_color"), "derivado deveria pintar o texto de cinza")
	c.definir_derivado(false)
	_confere(c.caixa().editable, "fora do derivado a caixa volta a ser editável")
	_confere(not c.caixa().has_theme_color_override("font_color"), "fora do derivado a cor volta ao normal")
	c.free()


func _texto() -> void:
	var c := CampoTexto.new("Nome", 10)
	var mud: Array = []
	var avi: Array = []
	c.mudou.connect(func(t: String) -> void: mud.append(t))
	c.invalido.connect(func(m: String) -> void: avi.append(m))
	c.definir("Cilindro")
	_confere(mud.is_empty() and c.texto() == "Cilindro", "definir de fora não deveria emitir mudou")
	_confere(c.digitar("  Eixo 1  "), "nome com espaços nas pontas deveria passar")
	_confere(c.texto() == "Eixo 1", "os espaços das pontas deveriam ser aparados, ficou \"%s\"" % c.texto())
	_confere(not c.digitar("   "), "nome só de espaços deveria ser recusado")
	_confere(c.texto() == "Eixo 1" and c.caixa().text == "Eixo 1", "depois de recusar, o último nome bom deveria voltar")
	_confere(not c.digitar("12345678901"), "11 letras com máximo 10 deveria ser recusado")
	_confere(c.digitar("1234567890"), "10 letras (o máximo) deveria passar")
	_confere(c.digitar("1234567890"), "repetir o mesmo texto deveria passar sem efeito")
	_confere(mud == ["Eixo 1", "1234567890"], "mudou deveria sair só nas trocas, saiu: " + str(mud))
	_confere(avi.size() == 2, "deveria avisar 2 recusas, avisou %d" % avi.size())
	c.digitar("Acentuação çãé")
	_confere(not avi.is_empty() and c.ultimo_erro() != "", "nome com 14 letras (máximo 10) deveria deixar o erro registrado")
	c.free()
