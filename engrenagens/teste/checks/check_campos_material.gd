extends RefCounted
## Check da 1.5-4: `CamposMaterial` e a ligação no `PainelPropriedades`, sem janela. A cena principal e o foco de
## verdade ficam em `integracao_campos.gd`.
## Respostas de caderno (cilindro de raio 5 cm e comprimento 20 cm: V = π·0,05²·0,2 = 1,5708 L): aço 7850 kg/m³ dá
## 12,331 kg, alumínio 2700 dá 4,241 kg, cobre 8960 dá 14,074 kg, ABS 1050 dá 1,649 kg.
## Confere: a lista tem os 12 materiais e mostra o da peça; volume em L cinza e sem digitação; massa automática em cinza
## que acompanha material e forma (mudados por fora também); digitar "2,5 kg" ou "500 g" passa para a manual (cor
## normal) e o material não mexe nela; caixa "Massa automática" liga e desliga sem salto de massa; recusas (0 g,
## 2.000 t, texto, negativo, material desconhecido) não mudam a peça e avisam; só a peça selecionada muda; sem seleção
## nada quebra; `atualizar` não emite nada; painel: aviso de recusa e limpeza do aviso.

const FOLGA_REL: float = 0.001 # 0,1%

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_mostra_a_peca()
	_troca_de_material()
	_massa_digitada()
	_automatica_ligada_e_desligada()
	_recusas()
	_so_a_selecionada_e_sem_selecao()
	_painel()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float) -> bool:
	return absf(a - b) <= FOLGA_REL * maxf(absf(b), 1.0e-9)


## Lista com `n` cilindros (o primeiro de raio 5 cm e comprimento 20 cm, de aço) e o primeiro selecionado.
func _montar(n: int = 1) -> Array:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	for i in n:
		lista.adicionar(PecaCilindro.new())
	var p: PecaCilindro = lista.todas()[0]
	p.definir_raio(0.05)
	p.definir_comprimento(0.2)
	sel.selecionar(p)
	return [lista, sel, p]


func _derivado(c: CampoUnidade) -> bool:
	return c.caixa().has_theme_color_override("font_color")


func _mostra_a_peca() -> void:
	var m: Array = _montar()
	var p: PecaCilindro = m[2]
	var c := CamposMaterial.new(m[1])
	c.atualizar()
	var lista: OptionButton = c.lista_material()
	_confere(lista.item_count == 12, "a lista deveria ter os 12 materiais, tem %d" % lista.item_count)
	_confere(lista.selected >= 0 and lista.get_item_text(lista.selected) == "aço", "a lista deveria mostrar aço")
	_confere(c.campo_volume().unidade() == "L", "o volume deveria ser em L")
	_confere(_perto(c.campo_volume().valor_si(), 1.5707963e-3), "volume deveria ser 1,5708 L, veio %s m³" % c.campo_volume().valor_si())
	_confere(c.campo_volume().texto() == "1,571 L", "volume deveria aparecer como \"1,571 L\", apareceu \"%s\"" % c.campo_volume().texto())
	_confere(not c.campo_volume().caixa().editable and _derivado(c.campo_volume()), "o volume deveria ser cinza e sem digitação")
	_confere(_perto(c.campo_massa().valor_si(), 12.3308), "massa do aço deveria ser 12,331 kg, veio %s" % c.campo_massa().valor_si())
	_confere(c.campo_massa().texto() == "12,331 kg", "massa deveria aparecer como \"12,331 kg\", apareceu \"%s\"" % c.campo_massa().texto())
	_confere(_derivado(c.campo_massa()) and c.campo_massa().caixa().editable, "massa automática deveria ser cinza mas digitável")
	_confere(c.caixa_automatica().button_pressed, "a caixa \"Massa automática\" deveria estar marcada")
	p.definir_raio(0.1) # a peça muda por fora (como o painel de outra parte faria)
	c.atualizar()
	_confere(_perto(c.campo_volume().valor_si(), 6.2831853e-3), "volume deveria acompanhar a forma")
	_confere(_perto(c.campo_massa().valor_si(), 49.3230), "massa automática deveria acompanhar a forma (49,32 kg)")
	c.free()
	m[0].free()


func _troca_de_material() -> void:
	var m: Array = _montar()
	var p: PecaCilindro = m[2]
	var c := CamposMaterial.new(m[1])
	c.atualizar()
	var avisos: Array = []
	var mudancas: Array = []
	c.invalido.connect(func(t: String) -> void: avisos.append(t))
	c.mudou.connect(func() -> void: mudancas.append(1))
	_confere(c.escolher("alumínio"), "escolher alumínio deveria dar certo")
	_confere(p.material == "alumínio", "a peça deveria ficar de alumínio, ficou %s" % p.material)
	_confere(_perto(c.campo_massa().valor_si(), 4.2412), "massa do alumínio deveria ser 4,241 kg, veio %s" % c.campo_massa().valor_si())
	_confere(p.cor == Materiais.cor("alumínio"), "a cor da peça deveria acompanhar o material")
	_confere(mudancas.size() == 1 and avisos.is_empty(), "escolher deveria emitir mudou uma vez e nenhum aviso")
	c.atualizar()
	_confere(c.lista_material().get_item_text(c.lista_material().selected) == "alumínio", "atualizar não deveria desfazer a escolha")
	p.definir_material("cobre") # por fora
	c.atualizar()
	_confere(c.lista_material().get_item_text(c.lista_material().selected) == "cobre", "atualizar deveria copiar o material mudado por fora")
	_confere(_perto(c.campo_massa().valor_si(), 14.0743), "massa do cobre deveria ser 14,074 kg")
	_confere(mudancas.size() == 1 and avisos.is_empty(), "atualizar não deveria emitir nada")
	c.free()
	m[0].free()


func _massa_digitada() -> void:
	var m: Array = _montar()
	var p: PecaCilindro = m[2]
	var c := CamposMaterial.new(m[1])
	c.atualizar()
	_confere(c.campo_massa().digitar("2,5 kg"), "digitar 2,5 kg deveria ser aceito")
	_confere(not p.massa_automatica and p.massa_manual == 2.5 and p.massa() == 2.5, "digitar deveria passar para a massa manual de 2,5 kg")
	_confere(not c.caixa_automatica().button_pressed, "a caixa \"Massa automática\" deveria desmarcar")
	_confere(not _derivado(c.campo_massa()) and c.campo_massa().caixa().editable, "massa manual deveria ter a cor normal")
	_confere(c.campo_massa().digitar("500 g") and _perto(p.massa_manual, 0.5), "500 g deveria virar 0,5 kg")
	c.escolher("ABS")
	_confere(p.material == "ABS" and p.massa_manual == 0.5 and not p.massa_automatica, "trocar o material não deveria mexer na massa manual")
	_confere(_perto(c.campo_massa().valor_si(), 0.5), "o campo deveria continuar mostrando 0,5 kg")
	c.atualizar()
	_confere(_perto(c.campo_massa().valor_si(), 0.5) and not p.massa_automatica, "atualizar não deveria voltar ao automático")
	c.free()
	m[0].free()


func _automatica_ligada_e_desligada() -> void:
	var m: Array = _montar()
	var p: PecaCilindro = m[2]
	var c := CamposMaterial.new(m[1])
	c.atualizar()
	c.escolher("ABS")
	c.campo_massa().digitar("0,5 kg")
	c.caixa_automatica().button_pressed = true
	_confere(p.massa_automatica and _perto(p.massa(), 1.6493), "ligar o automático deveria dar 1,649 kg (ABS), deu %s" % p.massa())
	_confere(_perto(c.campo_massa().valor_si(), 1.6493) and _derivado(c.campo_massa()), "o campo deveria voltar ao cinza com 1,649 kg")
	var antes: float = p.massa()
	c.caixa_automatica().button_pressed = false
	_confere(not p.massa_automatica and _perto(p.massa_manual, antes) and _perto(p.massa(), antes), "ao desligar, a manual deveria começar igual à massa de agora (sem salto)")
	_confere(not _derivado(c.campo_massa()), "desligado, o campo deveria ficar com a cor normal")
	c.free()
	m[0].free()


func _recusas() -> void:
	var m: Array = _montar()
	var p: PecaCilindro = m[2]
	var c := CamposMaterial.new(m[1])
	c.atualizar()
	var avisos: Array = []
	var mudancas: Array = []
	c.invalido.connect(func(t: String) -> void: avisos.append(t))
	c.mudou.connect(func() -> void: mudancas.append(1))
	for texto in ["0 g", "2000 t", "abc", "-5 kg"]:
		var ok: bool = c.campo_massa().digitar(texto)
		_confere(not ok, "\"%s\" deveria ser recusado" % texto)
		_confere(p.massa_automatica, "depois de \"%s\" a massa deveria continuar automática" % texto)
		c.campo_massa().cancelar()
	_confere(avisos.size() >= 4 and mudancas.is_empty(), "cada recusa deveria avisar e nenhuma deveria emitir mudou (avisos %d, mudou %d)" % [avisos.size(), mudancas.size()])
	_confere(_perto(c.campo_massa().valor_si(), 12.3308), "depois das recusas o campo deveria mostrar o valor bom")
	var antes: int = avisos.size()
	_confere(not c.escolher("unobtainium") and p.material == "aço", "material desconhecido deveria ser recusado sem mudar a peça")
	_confere(avisos.size() == antes + 1, "material desconhecido deveria avisar")
	c.free()
	m[0].free()


func _so_a_selecionada_e_sem_selecao() -> void:
	var m: Array = _montar(2)
	var c := CamposMaterial.new(m[1])
	c.atualizar()
	c.escolher("cobre")
	c.campo_massa().digitar("3 kg")
	var outra: Peca = m[0].todas()[1]
	_confere(m[2].material == "cobre" and m[2].massa_manual == 3.0, "a peça selecionada deveria mudar")
	_confere(outra.material == "aço" and outra.massa_automatica, "a outra peça não deveria mudar")
	m[1].limpar()
	c.atualizar()
	_confere(not c.escolher("ABS") and outra.material == "aço" and m[2].material == "cobre", "sem seleção, escolher não deveria mudar nada")
	c.campo_massa().digitar("9 kg")
	c.caixa_automatica().button_pressed = true
	_confere(outra.massa_automatica and m[2].massa_manual == 3.0, "sem seleção, a massa não deveria mudar")
	var vazio := CamposMaterial.new(null)
	vazio.atualizar()
	_confere(not vazio.escolher("ABS"), "sem seleção nenhuma, escolher deveria devolver false")
	vazio.free()
	c.free()
	m[0].free()


func _painel() -> void:
	var m: Array = _montar()
	var p: PecaCilindro = m[2]
	var man := Manipulador.new(m[1])
	var painel := PainelPropriedades.new(m[1], man)
	painel.atualizar()
	var campos: CamposMaterial = painel.campos_material()
	_confere(campos != null, "o painel deveria ter os campos de material")
	if campos == null:
		painel.free()
		man.free()
		m[0].free()
		return
	_confere(campos.lista_material().get_item_text(campos.lista_material().selected) == "aço", "o painel deveria mostrar o material da peça")
	campos.campo_massa().digitar("0 g")
	_confere(painel.texto_aviso().contains("massa"), "recusa de massa deveria aparecer no aviso, apareceu \"%s\"" % painel.texto_aviso())
	campos.escolher("nylon")
	_confere(p.material == "nylon" and painel.texto_aviso() == "", "escolher o material deveria limpar o aviso")
	campos.campo_massa().digitar("2 kg")
	_confere(p.massa() == 2.0 and painel.texto_aviso() == "", "massa digitada pelo painel deveria chegar à peça")
	m[1].limpar()
	_confere(not painel.visible, "sem seleção o painel deveria sumir")
	painel.free()
	man.free()
	m[0].free()
