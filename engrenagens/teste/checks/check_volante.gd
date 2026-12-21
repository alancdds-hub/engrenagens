extends RefCounted
## Check da 2.2-1: a peça volante. Caderno: aço (7850 kg/m³), raio 15 cm, espessura 3 cm:
## volume = π × 0,15² × 0,03 = 2,120575e-3 m³; massa = 16,6465 kg; em alumínio (2700), 5,72555 kg.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_peca_nova()
	_risco()
	_salvar_copiar()
	_tela()
	return _erros


func _peca_nova() -> void:
	var p: Peca = ListaPecas.criar_por_tipo("volante")
	_confere(p is PecaVolante and p is PecaCilindro and p.tipo == "volante" and p.id == 0, "criar_por_tipo(volante)")
	if not p is PecaVolante:
		return
	var v := p as PecaVolante
	_confere(ListaPecas.tipos().has("volante"), "tipos() com volante")
	_confere(v.raio == 0.15 and v.comprimento == 0.03 and v.material == "aço", "medidas iniciais")
	_perto(v.volume(), 2.120575e-3, "volume")
	_perto(v.massa(), 16.6465, "massa de aço")
	v.definir_material("alumínio")
	_perto(v.massa(), 5.72555, "massa de alumínio")
	_confere(not v.definir_raio(0.0009) and not v.definir_comprimento(10.001), "recusa fora dos limites")
	_confere(Manipulacao.pode_girar("volante", Manipulacao.EIXO_Z) and not Manipulacao.pode_girar("volante", Manipulacao.EIXO_X), "gira só em Z")
	var lista := ListaPecas.new()
	lista.adicionar(v)
	_confere(v.nome == "Volante 1", "nome padrão: %s" % v.nome)
	lista.free()


func _risco() -> void:
	var v := PecaVolante.new()
	_confere(v.risco.size() == 3 and v.get_child_count() == 2, "disco e a marca com três partes")
	_perto((v.risco[0].get_parent() as Node3D).rotation.z, PI / 4.0, "risco a 45°")
	# raio 15 cm: relevo 1,5 mm; faces de 2,25 cm a 15 cm; borda até 15,15 cm
	_medidas_do_risco(v, 0.0015, 0.15, 0.03)
	v.definir_raio(0.3)
	v.definir_comprimento(0.1)
	_medidas_do_risco(v, 0.003, 0.3, 0.1)
	v.definir_raio(2.0)
	_medidas_do_risco(v, 0.005, 2.0, 0.1)
	var cor: Color = (v.risco[0].material_override as StandardMaterial3D).albedo_color
	v.definir_material("cobre")
	v.definir_destacada(true)
	_confere((v.risco[0].material_override as StandardMaterial3D).albedo_color == cor and cor != v.cor, "risco não muda de cor")
	_confere(cor != PecaCilindro.COR_DESTAQUE, "risco diferente do destaque")
	v.definir_destacada(false)
	_confere(v.get_child_count() == 2, "sem contorno, o risco fica")
	v.free()


func _medidas_do_risco(v: PecaVolante, h: float, raio: float, c: float) -> void:
	for i in 2:
		var lado: float = 1.0 if i == 0 else -1.0
		var tam: Vector3 = (v.risco[i].mesh as BoxMesh).size
		var pos: Vector3 = v.risco[i].position
		_perto(tam.z, h, "relevo da face, raio %s" % raio)
		_perto(pos.x - tam.x * 0.5, 0.15 * raio, "começo do risco")
		_perto(pos.x + tam.x * 0.5, raio, "risco vai até a borda")
		_perto(pos.z - lado * tam.z * 0.5, lado * c * 0.5, "encosta na face %d, raio %s" % [i, raio])
	var borda: Vector3 = (v.risco[2].mesh as BoxMesh).size
	_perto(v.risco[2].position.x + borda.x * 0.5, raio + h, "borda sai o relevo")
	_confere(v.risco[2].position.x - borda.x * 0.5 < raio * 0.9999, "borda sem fresta")
	_perto(borda.z, c + 2.0 * h, "borda cobre a espessura")


func _salvar_copiar() -> void:
	var lista := ListaPecas.new()
	var v := PecaVolante.new()
	v.definir_raio(0.25)
	v.definir_comprimento(0.05)
	v.rotation.z = 0.7
	lista.adicionar(v)
	var texto: String = FormatoProjeto.para_texto(lista)
	var outra := ListaPecas.new()
	_confere(FormatoProjeto.carregar(texto, outra) == "", "abre o que salvou")
	var lido := outra.por_id(1) as PecaVolante
	_confere(lido != null and lido.dados() == v.dados(), "volta como volante, igual")
	if lido != null:
		_perto((lido.risco[0].mesh as BoxMesh).size.x, 0.85 * 0.25, "risco segue a medida aberta")
	_confere(FormatoProjeto.para_texto(outra) == texto, "salvar de novo dá o mesmo texto")
	var area := AreaTransferencia.new()
	area.copiar(v)
	_confere(area.colar(lista) is PecaVolante, "colar dá volante")
	lista.free()
	outra.free()


func _tela() -> void:
	var botoes := BotoesAdicionar.new()
	var b: Button = botoes.botao("volante")
	_confere(b != null and b.text == "Volante", "botão Volante")
	botoes.free()
	var lista := ListaPecas.new()
	var v := PecaVolante.new()
	var c := PecaCilindro.new()
	lista.adicionar(v)
	lista.adicionar(c)
	var selecao := Selecao.new(lista)
	var campos := CamposCilindro.new(selecao)
	var avisos: Array = []
	campos.invalido.connect(func(m: String) -> void: avisos.append(m))
	var rotulo := campos.campo_comprimento().get_child(0) as Label
	selecao.selecionar(v)
	campos.atualizar()
	_confere(rotulo.text == "Espessura", "rótulo no volante: %s" % rotulo.text)
	campos.campo_comprimento().digitar("11 m")
	_confere(avisos == [CamposCilindro.TEXTO_ESPESSURA_FORA] and v.comprimento == 0.03, "aviso de espessura: %s" % str(avisos))
	selecao.selecionar(c)
	campos.atualizar()
	_confere(rotulo.text == "Comprimento", "rótulo no cilindro")
	avisos.clear()
	campos.campo_comprimento().digitar("11 m")
	_confere(avisos == [CamposCilindro.TEXTO_COMPRIMENTO_FORA], "aviso de comprimento: %s" % str(avisos))
	campos.free()
	lista.free()


func _perto(a: float, b: float, frase: String) -> void:
	_confere(absf(a - b) <= maxf(absf(b) * 1.0e-4, 1.0e-6), "%s: %f, esperado %f" % [frase, a, b])


func _confere(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_erros.append(mensagem)
