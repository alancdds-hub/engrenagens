extends RefCounted
## Check da 1.8-1, sem janela: `FormatoProjeto` (texto JSON do projeto).
## Confere: ida e volta (campos, ordem, próximo id que nunca desce, lista vazia, lista alvo cheia é trocada e as
## peças velhas são liberadas), o texto traz `formato` e `versao`, campo extra é ignorado, e 18 arquivos ruins (vazio,
## JSON quebrado com a linha, raiz errada, formato, versão ausente/0/fracionária/texto/futura, sem projeto, sem lista,
## tipo desconhecido, raio fora do limite, id repetido, peça ruim depois de peça boa, nome grande) são recusados com
## frase clara e a lista alvo fica idêntica, com as mesmas peças.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_ida_e_volta()
	_lista_vazia_e_troca()
	_texto_e_versao()
	_campo_extra()
	_recusas()
	return _erros


func _lista_com(n: int) -> ListaPecas:
	var lista := ListaPecas.new()
	for i in n:
		var c := PecaCilindro.new()
		c.position = Vector3(float(i) * 0.5 - 0.7, 0.15, 1.0 + float(i) * 0.25)
		c.rotation.z = 0.3 * float(i)
		c.definir_raio(0.05 + 0.01 * float(i))
		c.definir_comprimento(0.2 + 0.1 * float(i))
		c.definir_material("aço" if i % 2 == 0 else "madeira pinus")
		if i == 1:
			c.definir_massa_manual(2.5)
		c.definir_cor(Color.html("#3366cc"))
		c.nome = "Peça de teste %d" % i
		lista.adicionar(c)
	return lista


func _ida_e_volta() -> void:
	var origem := _lista_com(3)
	origem.remover(3).free() # o id 3 não volta: o próximo id continua 4
	var texto: String = FormatoProjeto.para_texto(origem)
	var destino := ListaPecas.new()
	var erro: String = FormatoProjeto.carregar(texto, destino)
	_confere(erro == "", "ida e volta: erro inesperado (%s)" % erro)
	_confere(destino.quantidade() == 2, "ida e volta: quantidade (%d)" % destino.quantidade())
	_confere(destino.proximo_id() == 4, "ida e volta: próximo id (%d)" % destino.proximo_id())
	_confere(_igual(origem.dados(), destino.dados()), "ida e volta: dados diferentes")
	var ids: Array = []
	for p in destino.todas():
		ids.append(p.id)
	_confere(ids == [1, 2], "ida e volta: ordem dos ids (%s)" % str(ids))
	var segunda: Peca = destino.por_id(2)
	_confere(segunda != null and not segunda.massa_automatica and is_equal_approx(segunda.massa_manual, 2.5), "ida e volta: massa manual")
	_confere(segunda != null and segunda.material == "madeira pinus", "ida e volta: material")
	origem.free()
	destino.free()


func _lista_vazia_e_troca() -> void:
	var vazia := ListaPecas.new()
	var texto: String = FormatoProjeto.para_texto(vazia)
	var alvo := _lista_com(3)
	var velhas: Array = alvo.todas()
	var erro: String = FormatoProjeto.carregar(texto, alvo)
	_confere(erro == "", "lista vazia: erro (%s)" % erro)
	_confere(alvo.quantidade() == 0, "lista vazia: a lista alvo devia ficar vazia (%d)" % alvo.quantidade())
	for v in velhas:
		_confere(not is_instance_valid(v), "lista vazia: peça velha não foi liberada")
	# Troca por um projeto de 2 peças: ids vêm do arquivo.
	var cheia := _lista_com(2)
	var erro2: String = FormatoProjeto.carregar(FormatoProjeto.para_texto(cheia), alvo)
	_confere(erro2 == "" and alvo.quantidade() == 2 and alvo.proximo_id() == 3, "troca: %s, %d peças, próximo %d" % [erro2, alvo.quantidade(), alvo.proximo_id()])
	vazia.free()
	alvo.free()
	cheia.free()


func _texto_e_versao() -> void:
	var lista := _lista_com(1)
	var d: Variant = JSON.parse_string(FormatoProjeto.para_texto(lista))
	_confere(typeof(d) == TYPE_DICTIONARY, "texto: não é um objeto JSON")
	if typeof(d) == TYPE_DICTIONARY:
		_confere(String(d.get("formato", "")) == "engrenagens", "texto: falta o formato")
		_confere(d.has("versao") and int(d["versao"]) == FormatoProjeto.VERSAO and FormatoProjeto.VERSAO == 1, "texto: versão gravada")
		_confere(d.has("projeto") and typeof(d["projeto"]) == TYPE_DICTIONARY, "texto: falta o projeto")
	var r: Dictionary = FormatoProjeto.ler(FormatoProjeto.para_texto(lista))
	_confere(String(r["erro"]) == "" and int(r["versao"]) == 1, "ler: versão devolvida (%s)" % str(r["versao"]))
	lista.free()


func _campo_extra() -> void:
	var lista := _lista_com(1)
	var d: Dictionary = JSON.parse_string(FormatoProjeto.para_texto(lista))
	d["anotacao"] = "campo de uma versão futura do formato 1"
	var alvo := ListaPecas.new()
	var erro: String = FormatoProjeto.carregar(JSON.stringify(d), alvo)
	_confere(erro == "" and alvo.quantidade() == 1, "campo extra na raiz devia ser ignorado (%s)" % erro)
	lista.free()
	alvo.free()


## Arquivo ruim: `mudar` altera um projeto bom (já em dicionário) e o texto resultante tem que ser recusado.
func _recusas() -> void:
	var lista := _lista_com(2)
	var bom: Dictionary = JSON.parse_string(FormatoProjeto.para_texto(lista))
	lista.free()
	_recusa("", "vazio", "vazio")
	_recusa("   \n", "vazio", "só espaços")
	_recusa("{\n\t\"formato\": \"engrenagens\",\n\t\"versao\": 1,,\n}", "linha 3", "JSON quebrado")
	_recusa("[1, 2, 3]", "objeto", "raiz é lista")
	_recusa(_variar(bom, func(d): d["formato"] = "outro"), "formato", "formato errado")
	_recusa(_variar(bom, func(d): d.erase("formato")), "formato", "sem formato")
	_recusa(_variar(bom, func(d): d.erase("versao")), "versão", "sem versão")
	_recusa(_variar(bom, func(d): d["versao"] = 0), "versão", "versão 0")
	_recusa(_variar(bom, func(d): d["versao"] = 1.5), "versão", "versão fracionária")
	_recusa(_variar(bom, func(d): d["versao"] = "1"), "versão", "versão em texto")
	_recusa(_variar(bom, func(d): d["versao"] = 2), "mais nova", "versão futura")
	_recusa(_variar(bom, func(d): d.erase("projeto")), "projeto", "sem projeto")
	_recusa(_variar(bom, func(d): d["projeto"].erase("pecas")), "lista de peças", "sem lista de peças")
	_recusa(_variar(bom, func(d): d["projeto"]["pecas"][1]["tipo"] = "engrenagem"), "peça 2: tipo desconhecido", "tipo desconhecido")
	_recusa(_variar(bom, func(d): d["projeto"]["pecas"][1]["raio"] = -1.0), "peça 2: raio", "raio fora do limite")
	_recusa(_variar(bom, func(d): d["projeto"]["pecas"][1]["id"] = 1), "repetido", "id repetido")
	_recusa(_variar(bom, func(d): d["projeto"]["pecas"][0]["nome"] = "x".repeat(81)), "peça 1: nome", "nome grande")
	_recusa(_variar(bom, func(d): d["projeto"]["pecas"][1]["material"] = "Aço"), "peça 2: material", "peça boa e depois ruim")


func _variar(bom: Dictionary, mudar: Callable) -> String:
	var d: Dictionary = bom.duplicate(true)
	mudar.call(d)
	return JSON.stringify(d)


## O texto tem que ser recusado com a frase contendo `trecho`, e a lista alvo (com 2 peças) fica idêntica.
func _recusa(texto: String, trecho: String, rotulo: String) -> void:
	var alvo := _lista_com(2)
	var antes: Dictionary = alvo.dados().duplicate(true)
	var nos: Array = alvo.todas()
	var erro: String = FormatoProjeto.carregar(texto, alvo)
	_confere(erro != "", "%s: devia ser recusado" % rotulo)
	_confere(trecho == "" or erro.contains(trecho), "%s: a frase devia citar \"%s\" (veio: %s)" % [rotulo, trecho, erro])
	_confere(_igual(antes, alvo.dados()), "%s: a lista alvo mudou" % rotulo)
	var mesmas: bool = alvo.todas() == nos
	_confere(mesmas, "%s: as peças da lista alvo foram trocadas" % rotulo)
	var r: Dictionary = FormatoProjeto.ler(texto)
	_confere(String(r["erro"]) == erro or erro == "", "%s: `ler` e `carregar` discordam" % rotulo)
	alvo.free()


## Igualdade de dados com folga de 1e-6 nos números (o JSON devolve inteiros como decimais).
func _igual(a: Variant, b: Variant) -> bool:
	var ta: int = typeof(a)
	var tb: int = typeof(b)
	if (ta == TYPE_INT or ta == TYPE_FLOAT) and (tb == TYPE_INT or tb == TYPE_FLOAT):
		return absf(float(a) - float(b)) <= 1e-6
	if ta != tb:
		return false
	if ta == TYPE_DICTIONARY:
		var da: Dictionary = a
		var db: Dictionary = b
		if da.size() != db.size():
			return false
		for k in da:
			if not db.has(k) or not _igual(da[k], db[k]):
				return false
		return true
	if ta == TYPE_ARRAY:
		var xa: Array = a
		var xb: Array = b
		if xa.size() != xb.size():
			return false
		for i in xa.size():
			if not _igual(xa[i], xb[i]):
				return false
		return true
	return a == b


func _confere(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_erros.append(mensagem)
