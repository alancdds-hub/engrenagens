extends RefCounted
## Check da 2.1-5, sem janela: atrito do mancal como dado (guardar, validar, salvar, copiar, painel e desfazer).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_unidade()
	_dados()
	_painel()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


func _unidade() -> void:
	for t: String in ["0,5", "0,5 N·m·s/rad", "0,5 nms/rad", "0,5 N.m.s/rad"]:
		var r: Dictionary = Unidades.ler(t, "N·m·s/rad")
		_confere(r["ok"] and r["si"] == 0.5, "ler " + t)
	_confere(not Unidades.ler("1 N·m", "N·m·s/rad")["ok"], "torque não serve no viscoso")


func _dados() -> void:
	var l := ListaPecas.new()
	var m := PecaMancal.new()
	l.adicionar(m)
	_confere(m.atrito_viscoso == 0.0 and m.atrito_seco == 0.0, "novo é ideal")
	_confere(m.definir_atrito_viscoso(0.000012) and m.definir_atrito_seco(1000.0), "aceita")
	for ruim: float in [-0.001, 1000.1, NAN, INF]:
		_confere(not m.definir_atrito_viscoso(ruim) and not m.definir_atrito_seco(ruim), "recusa %s" % ruim)
	_confere(m.atrito_viscoso == 0.000012 and m.atrito_seco == 1000.0, "recusa não muda")
	for chave: String in ["atrito_viscoso", "atrito_seco"]:
		for ruim: Variant in [-1.0, 2000.0, "1", true]:
			var d: Dictionary = m.dados()
			d[chave] = ruim
			_confere(m.carregar(d) != "", "carregar recusa %s %s" % [chave, ruim])
	# Salvar e abrir.
	m.definir_atrito_seco(0.25)
	var outra := ListaPecas.new()
	var erro: String = FormatoProjeto.carregar(FormatoProjeto.para_texto(l), outra)
	var n := outra.por_id(m.id) as PecaMancal
	_confere(erro == "" and n != null and is_equal_approx(n.atrito_viscoso, 0.000012) and n.atrito_seco == 0.25, "salvar e abrir " + erro)
	# Arquivo antigo, sem os campos.
	var velho: Dictionary = m.dados()
	velho.erase("atrito_viscoso")
	velho.erase("atrito_seco")
	_confere(m.carregar(velho) == "" and m.atrito_viscoso == 0.0 and m.atrito_seco == 0.0, "arquivo antigo")
	# Copiar e colar.
	m.definir_atrito_viscoso(0.5)
	m.definir_atrito_seco(0.1)
	var area := AreaTransferencia.new()
	area.copiar(m)
	var c := area.colar(l) as PecaMancal
	_confere(c != null and c.atrito_viscoso == 0.5 and c.atrito_seco == 0.1, "colar leva o atrito")
	l.free()
	outra.free()


func _painel() -> void:
	var l := ListaPecas.new()
	var m := PecaMancal.new()
	l.adicionar(m)
	var e := PecaEixo.new()
	l.adicionar(e)
	var s := Selecao.new(l)
	var lig := LigacaoHistorico.new(l, s)
	var p := PainelPropriedades.new(s)
	lig.ligar_painel(p)
	var campos: CamposMancal = p.campos_mancal()
	s.selecionar(e)
	p.atualizar()
	_confere(not campos.visible, "eixo não mostra atrito")
	s.selecionar(m)
	p.atualizar()
	_confere(campos.visible, "mancal mostra atrito")
	campos.campo_viscoso().digitar("0,002")
	campos.campo_seco().digitar("5 N·cm")
	_confere(m.atrito_viscoso == 0.002 and is_equal_approx(m.atrito_seco, 0.05), "digitar muda a peça")
	_confere(not campos.campo_seco().digitar("-1") and p.texto_aviso() == CamposMancal.TEXTO_SECO_FORA, "aviso")
	lig.historico.desfazer()
	_confere(m.atrito_seco == 0.0 and m.atrito_viscoso == 0.002, "desfaz só o seco")
	lig.historico.desfazer()
	_confere(m.atrito_viscoso == 0.0, "desfaz o viscoso")
	lig.historico.refazer()
	p.atualizar()
	_confere(m.atrito_viscoso == 0.002 and campos.campo_viscoso().texto() == "0,002 N·m·s/rad" and campos.campo_seco().texto() == "0 N·m", "refazer e mostrar")
	p.free()
	l.free()
