extends RefCounted
## Check do `AvisoEngrenamento` (3.2-4).
## Caderno: m = 5 mm, z = 12 e 20 → a = 5·(12 + 20)/2 = 80 mm; folga ±0,5 mm.

var _erros: Array = []
var _lista: ListaPecas
var _sel: Selecao
var _aviso: AvisoEngrenamento


func rodar() -> Array:
	_erros = []
	_lista = ListaPecas.new()
	_sel = Selecao.new(_lista)
	_aviso = AvisoEngrenamento.new(_sel, _lista)
	_estados()
	_mais_proxima()
	_sem_aviso()
	_aviso.free()
	_lista.free()
	return _erros


func _estados() -> void:
	var a: PecaEngrenagem = _nova(12, Vector3.ZERO)
	var b: PecaEngrenagem = _nova(20, Vector3(0.08, 0.0, 0.0))
	_sel.selecionar(a)
	_ver("Engrenada com %s" % b.nome, AvisoEngrenamento.COR_ENGRENADA, "80 mm")
	_sel.selecionar(b)
	_ver("Engrenada com %s" % a.nome, AvisoEngrenamento.COR_ENGRENADA, "o outro lado")
	b.position.x = 0.09
	_ver("Longe de %s" % a.nome, AvisoEngrenamento.COR_LONGE, "90 mm")
	b.position.x = 0.07
	_ver("Sobreposta com %s" % a.nome, AvisoEngrenamento.COR_ERRO, "70 mm")
	a.definir_modulo(0.004)
	_ver("Módulos diferentes: %s" % a.nome, AvisoEngrenamento.COR_ERRO, "módulo 4")
	a.definir_modulo(0.005)
	a.nome = ""
	b.position.x = 0.08
	_ver("Engrenada com outra engrenagem", AvisoEngrenamento.COR_ENGRENADA, "sem nome")
	# As duas deitadas (eixo no X do mundo), afastadas 80 mm em Y.
	a.rotation.y = PI / 2.0
	b.rotation.y = PI / 2.0
	b.position = Vector3(0.0, 0.08, 0.0)
	_ver("Engrenada com outra engrenagem", AvisoEngrenamento.COR_ENGRENADA, "eixo em X")
	a.rotation.y = 0.0
	_ver("", Color.WHITE, "uma torta")
	_limpar()


func _mais_proxima() -> void:
	var g: PecaEngrenagem = _nova(20, Vector3.ZERO)
	var longe: PecaEngrenagem = _nova(20, Vector3(0.3, 0.0, 0.0))
	var perto: PecaEngrenagem = _nova(20, Vector3(-0.1, 0.0, 0.0))
	_conf(AvisoEngrenamento.mais_proxima(_lista, g) == perto, "a de 100 mm, não a de 300 mm nem ela mesma")
	longe.position.x = 0.1
	_conf(AvisoEngrenamento.mais_proxima(_lista, g) == longe, "empate: a primeira da lista")
	# A distância é em 3D: uma no mesmo eixo, a 1 m, não é a mais próxima.
	longe.position = Vector3(0.0, 0.0, 1.0)
	_conf(AvisoEngrenamento.mais_proxima(_lista, g) == perto, "conta o afastamento no eixo")
	_sel.selecionar(g)
	_ver("Engrenada com %s" % perto.nome, AvisoEngrenamento.COR_ENGRENADA, "fala da mais próxima")
	_lista.remover(perto.id)
	perto.free()
	_ver("Longe de %s" % longe.nome, AvisoEngrenamento.COR_LONGE, "excluída a mais próxima")
	_limpar()


func _sem_aviso() -> void:
	var g: PecaEngrenagem = _nova(20, Vector3.ZERO)
	_sel.selecionar(g)
	_ver("", Color.WHITE, "uma engrenagem só")
	var c := PecaCilindro.new()
	_lista.adicionar(c)
	_ver("", Color.WHITE, "cilindro não é par")
	_nova(20, Vector3(0.1, 0.0, 0.0))
	_sel.selecionar(c)
	_ver("", Color.WHITE, "selecionado o cilindro")
	_sel.limpar()
	_ver("", Color.WHITE, "nada selecionado")
	_conf(AvisoEngrenamento.mais_proxima(null, g) == null, "sem lista")
	_limpar()


func _nova(z: int, onde: Vector3) -> PecaEngrenagem:
	var g := PecaEngrenagem.new()
	g.definir_dentes(z)
	g.position = onde
	_lista.adicionar(g)
	return g


func _limpar() -> void:
	_sel.limpar()
	for p in _lista.todas():
		_lista.remover(p.id)
		p.free()


func _ver(texto: String, cor: Color, o_que: String) -> void:
	_aviso.atualizar()
	_conf(_aviso.text == texto and _aviso.visible == (texto != ""), "%s: “%s” em vez de “%s”" % [o_que, _aviso.text, texto])
	if texto != "":
		_conf(_aviso.get_theme_color("font_color") == cor, o_que + ": cor")


func _conf(ok: bool, o_que: String) -> void:
	if not ok:
		_erros.append(o_que)
