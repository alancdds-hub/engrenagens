extends RefCounted
## Check da 1.5-5: raio e comprimento do cilindro no painel, sem janela. Respostas de caderno em aço.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	var p := PecaCilindro.new()
	var q := PecaCilindro.new()
	q.definir_raio(1.0)
	q.definir_comprimento(2.0)
	var sem_forma := Peca.new()
	sem_forma.tipo = "teste"
	for peca: Peca in [p, q, sem_forma]:
		lista.adicionar(peca)
	sel.selecionar(p)
	p.definir_destacada(true)
	var man := Manipulador.new(sel)
	var painel := PainelPropriedades.new(sel, man)
	painel.atualizar()
	var c: CamposCilindro = painel.campos_cilindro()
	var m: CamposMaterial = painel.campos_material()
	_confere(c.get_parent() == painel.corpo() and c.get_index() < m.get_index(), "medidas no corpo, antes do material")
	_confere(c.visible and c.campo_raio().texto() == "0,15 m" and c.campo_comprimento().texto() == "0,1 m",
		"começo: 0,15 m e 0,1 m (%s, %s)" % [c.campo_raio().texto(), c.campo_comprimento().texto()])

	# V = π × 0,2² × 0,25 = 0,0314159 m³ = 31,416 L
	c.campo_raio().digitar("20 cm")
	c.campo_comprimento().digitar("250 mm")
	painel.atualizar()
	man.atualizar()
	_confere(is_equal_approx(p.raio, 0.2) and is_equal_approx(p.comprimento, 0.25), "20 cm e 250 mm: %s, %s" % [p.raio, p.comprimento])
	_confere(m.campo_volume().texto() == "31,416 L", "volume %s" % m.campo_volume().texto())
	var massa: float = Materiais.massa_de_volume(p.material, PI * 0.04 * 0.25)
	_confere(massa > 200.0 and absf(m.campo_massa().valor_si() - massa) < 1.0e-6, "massa automática acompanha (%s)" % m.campo_massa().valor_si())
	var e: float = p.espessura_do_contorno()
	var cont := p.contorno.mesh as CylinderMesh
	_confere(absf(cont.top_radius - (0.2 + e)) < 1.0e-6 and absf(cont.height - (0.25 + 2.0 * e)) < 1.0e-6, "contorno acompanha")
	var seta: float = 1.6 * sqrt(0.04 + 0.125 * 0.125)
	_confere(absf(man.scale.x - seta) < 1.0e-5, "setas e anel acompanham (%s, esperado %s)" % [man.scale.x, seta])

	# limites: inclusive nas pontas; fora deles nada muda e o aviso diz qual medida é
	for par: Array in [["1 mm", 0.001], ["10 m", 10.0], ["0,1 cm", 0.001], ["1000 cm", 10.0]]:
		_confere(c.campo_raio().digitar(par[0]) and is_equal_approx(p.raio, par[1]), "raio %s deveria valer" % par[0])
		_confere(c.campo_comprimento().digitar(par[0]) and is_equal_approx(p.comprimento, par[1]), "comprimento %s deveria valer" % par[0])
	c.campo_raio().digitar("0,2 m")
	c.campo_comprimento().digitar("0,3 m")
	for t: String in ["0", "0,5 mm", "-1 m", "10,001 m", "abc", "2 kg", ""]:
		_confere(not c.campo_raio().digitar(t) and p.raio == 0.2 and painel.texto_aviso() != "", "raio \"%s\" deveria ser recusado" % t)
		_confere(not c.campo_comprimento().digitar(t) and p.comprimento == 0.3, "comprimento \"%s\" deveria ser recusado" % t)
	c.campo_raio().digitar("20 m")
	_confere(painel.texto_aviso() == CamposCilindro.TEXTO_RAIO_FORA, "aviso do raio: %s" % painel.texto_aviso())
	c.campo_comprimento().digitar("20 m")
	_confere(painel.texto_aviso() == CamposCilindro.TEXTO_COMPRIMENTO_FORA, "aviso do comprimento: %s" % painel.texto_aviso())
	c.campo_raio().digitar("0,25 m")
	_confere(painel.texto_aviso() == "", "medida aceita limpa o aviso")

	m.campo_massa().digitar("2 kg")
	c.campo_comprimento().digitar("1 m")
	_confere(p.massa() == 2.0, "massa manual não muda com as medidas")

	p.definir_raio(0.5) # por fora
	painel.atualizar()
	_confere(c.campo_raio().texto() == "0,5 m", "acompanha a peça mudada por fora (%s)" % c.campo_raio().texto())

	sel.selecionar(q)
	painel.atualizar()
	_confere(c.campo_raio().texto() == "1 m" and c.campo_comprimento().texto() == "2 m", "trocar de peça troca os números")
	c.campo_raio().digitar("3 m")
	_confere(q.raio == 3.0 and p.raio == 0.5, "só a selecionada muda")

	sel.selecionar(sem_forma)
	painel.atualizar()
	_confere(not c.visible, "peça que não é cilindro esconde as medidas")
	sel.selecionar(p)
	painel.atualizar()
	_confere(c.visible, "cilindro de novo mostra as medidas")

	painel.free()
	man.free()
	lista.free()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)
