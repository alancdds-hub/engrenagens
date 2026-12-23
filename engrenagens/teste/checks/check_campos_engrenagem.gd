extends RefCounted
## 3.1-5: diâmetros e passo no painel. Casos de caderno: m = 5 mm, z = 20, α = 20° ->
## d = 100; da = 110; db = 100·cos 20° = 93,969; df = 87,5; p = 5π = 15,708 (mm).

var _falhas: Array = []


func rodar() -> Array:
	_falhas = []
	var lista := ListaPecas.new()
	var g := PecaEngrenagem.new()
	lista.adicionar(g)
	var cilindro := PecaCilindro.new()
	lista.adicionar(cilindro)
	var selecao := Selecao.new(lista)
	var painel := PainelPropriedades.new(selecao)
	var c: CamposEngrenagem = painel.campos_engrenagem()

	_conf(not c.visible, "sem seleção: escondido")
	selecao.selecionar(g)
	painel.atualizar()
	_conf(c.visible and c.get_parent() == painel.corpo(), "engrenagem: bloco no corpo do painel, à vista")
	_textos(c, ["100 mm", "110 mm", "93,969 mm", "87,5 mm", "15,708 mm"], "m 5, z 20")
	for campo: CampoUnidade in [c.campo_primitivo(), c.campo_externo(), c.campo_base(), c.campo_raiz(), c.campo_passo()]:
		_conf(not campo.caixa().editable, "só leitura")
		_conf(campo.caixa().get_theme_color("font_uneditable_color") == CampoUnidade.COR_DERIVADO_FIXO, "em cinza")

	# Mudança na peça já selecionada: m = 2, z = 50, α = 25° -> 100; 104; 90,631; 95; 6,283.
	g.definir_modulo(0.002)
	g.definir_dentes(50)
	g.definir_angulo_pressao(25.0 * PI / 180.0)
	painel.atualizar()
	_textos(c, ["100 mm", "104 mm", "90,631 mm", "95 mm", "6,283 mm"], "m 2, z 50, 25°")

	# Maior de todas: m = 20, z = 200 -> 4.000; 4.040; 3.758,77; 3.950; 62,832 (ponto de milhar).
	g.definir_modulo(0.02)
	g.definir_dentes(200)
	g.definir_angulo_pressao(20.0 * PI / 180.0)
	painel.atualizar()
	_textos(c, ["4.000 mm", "4.040 mm", "3.758,77 mm", "3.950 mm", "62,832 mm"], "m 20, z 200")

	selecao.selecionar(cilindro)
	painel.atualizar()
	_conf(not c.visible, "cilindro: escondido")
	selecao.selecionar(g)
	painel.atualizar()
	_conf(c.visible, "volta a aparecer")

	painel.free()
	lista.free()
	return _falhas


func _textos(c: CamposEngrenagem, esperados: Array, caso: String) -> void:
	var lidos: Array = [c.campo_primitivo().texto(), c.campo_externo().texto(), c.campo_base().texto(),
		c.campo_raiz().texto(), c.campo_passo().texto()]
	_conf(lidos == esperados, "%s: esperado %s, veio %s" % [caso, str(esperados), str(lidos)])


func _conf(ok: bool, o_que: String) -> void:
	if not ok:
		_falhas.append(o_que)
