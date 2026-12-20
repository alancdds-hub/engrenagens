extends RefCounted
## Check da ligação do `CamposMaterial` no `PainelPropriedades` (correção da 1.5-4), sem janela.
## Confere: os campos de material estão no corpo do painel; o painel acompanha o material mudado por fora
## (`atualizar`); recusa de massa aparece no aviso e escolher o material limpa o aviso.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var p := PecaCilindro.new()
	lista.adicionar(p)
	sel.selecionar(p)
	var painel := PainelPropriedades.new(sel, Manipulador.new(sel))
	painel.atualizar()
	var campos: CamposMaterial = painel.campos_material()
	_confere(campos != null, "o painel deveria ter os campos de material")
	if campos != null:
		_confere(campos.get_parent() == painel.corpo(), "os campos de material deveriam estar no corpo do painel")
		p.definir_material("nylon") # por fora: o painel acompanha no atualizar
		painel.atualizar()
		_confere(_item(campos) == "nylon", "o painel deveria acompanhar o material da peça, mostrou %s" % _item(campos))
		campos.campo_massa().digitar("0 g")
		_confere(painel.texto_aviso().contains("massa"), "recusa de massa deveria aparecer no aviso")
		campos.escolher("ABS")
		_confere(p.material == "ABS" and painel.texto_aviso() == "", "escolher o material deveria limpar o aviso")
	painel.free()
	lista.free()
	return _erros


func _item(campos: CamposMaterial) -> String:
	var l: OptionButton = campos.lista_material()
	return l.get_item_text(l.selected)


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)
