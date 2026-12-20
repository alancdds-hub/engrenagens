extends RefCounted
## Check da 1.2: catálogo de materiais e massa (automática pelo volume ou manual).
## Confere a tabela do GDD, a consulta, respostas de caderno (massa = densidade × volume), troca de material,
## modo manual, recusas sem mudar nada, cor e brilho no desenho, dados em ida e volta (direta e por JSON).

# Tabela do GDD (docs/gdd/jogo.md): nome -> densidade em kg/m³.
const DENSIDADES: Dictionary = {
	"aço": 7850.0, "alumínio": 2700.0, "latão": 8500.0, "cobre": 8960.0, "ferro fundido": 7200.0, "ABS": 1050.0,
	"PLA": 1240.0, "nylon": 1140.0, "acrílico": 1190.0, "madeira pinus": 500.0, "MDF": 750.0, "borracha": 1100.0,
}

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_catalogo_conteudo()
	_catalogo_consulta()
	_massa_caderno()
	_peca_troca_de_material()
	_peca_massa_manual()
	_peca_recusas()
	_visual()
	_dados_ida_e_volta()
	_dados_invalidos()
	_lista_ida_e_volta()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float, tol: float = 1.0e-9) -> bool:
	return absf(a - b) <= tol


## Erro relativo de até 0,1% (resposta de caderno).
func _perto_rel(a: float, esperado: float) -> bool:
	return absf(a - esperado) <= 0.001 * absf(esperado)


# ---------- catálogo ----------

func _catalogo_conteudo() -> void:
	var nomes: Array[String] = Materiais.nomes()
	_confere(nomes.size() == DENSIDADES.size(), "o catálogo tem %d materiais, esperado %d" % [nomes.size(), DENSIDADES.size()])
	_confere(Materiais.existe(Materiais.PADRAO), "o material padrão não está no catálogo")
	_confere(nomes.size() > 0 and nomes[0] == "aço", "o primeiro material deve ser aço")
	var vistos: Dictionary = {}
	for nome in nomes:
		_confere(not vistos.has(nome), "nome repetido no catálogo: %s" % nome)
		vistos[nome] = true
		_confere(nome != "", "nome vazio no catálogo")
		_confere(DENSIDADES.has(nome), "material fora da tabela do GDD: %s" % nome)
		var m: Dictionary = Materiais.obter(nome)
		for chave in ["nome", "densidade", "atrito", "cor", "brilho"]:
			_confere(m.has(chave), "%s sem o campo %s" % [nome, chave])
		if DENSIDADES.has(nome):
			_confere(Materiais.densidade(nome) == float(DENSIDADES[nome]), "densidade de %s: %s" % [nome, Materiais.densidade(nome)])
		var dens: float = Materiais.densidade(nome)
		_confere(dens >= Materiais.DENSIDADE_MIN and dens <= Materiais.DENSIDADE_MAX, "densidade fora do limite em %s" % nome)
		var atr: float = Materiais.atrito(nome)
		_confere(atr > 0.0 and atr <= Materiais.ATRITO_MAX, "atrito fora do limite em %s: %s" % [nome, atr])
		var bri: float = Materiais.brilho(nome)
		_confere(bri >= 0.0 and bri <= 1.0, "brilho fora de 0 a 1 em %s: %s" % [nome, bri])
		_confere(typeof(m.get("cor")) == TYPE_STRING and Color.html_is_valid(String(m.get("cor", ""))), "cor inválida em %s" % nome)
	for nome in DENSIDADES:
		_confere(Materiais.existe(nome), "falta no catálogo: %s" % nome)
	# Aço é cinza-azulado; latão é amarelo (mais vermelho e verde que azul).
	var aco: Color = Materiais.cor("aço")
	_confere(aco.b > aco.r and aco.b > aco.g, "aço deve ser cinza-azulado")
	var latao: Color = Materiais.cor("latão")
	_confere(latao.r > latao.b and latao.g > latao.b, "latão deve ser amarelado")
	# Metais mais brilhantes que madeira e borracha.
	_confere(Materiais.brilho("aço") > Materiais.brilho("MDF") and Materiais.brilho("aço") > Materiais.brilho("borracha"), "aço deve brilhar mais que MDF e borracha")
	_confere(Materiais.atrito("borracha") > Materiais.atrito("aço"), "borracha deve ter mais atrito que aço")


func _catalogo_consulta() -> void:
	var m: Dictionary = Materiais.obter("aço")
	m["densidade"] = 1.0
	m["nome"] = "outro"
	_confere(Materiais.densidade("aço") == 7850.0 and Materiais.existe("aço"), "mexer na cópia de obter() mudou o catálogo")
	for ruim in ["", "xyz", "Aço", "ACO", "aco", " aço"]:
		_confere(not Materiais.existe(ruim), "'%s' não devia existir" % ruim)
		_confere(Materiais.obter(ruim).is_empty(), "obter('%s') devia vir vazio" % ruim)
		_confere(is_nan(Materiais.densidade(ruim)) and is_nan(Materiais.atrito(ruim)) and is_nan(Materiais.brilho(ruim)), "'%s' devia dar NaN" % ruim)
		_confere(is_nan(Materiais.massa_de_volume(ruim, 1.0)), "massa de '%s' devia ser NaN" % ruim)
		_confere(Materiais.cor(ruim) == Color(1.0, 0.0, 1.0), "cor de '%s' devia ser magenta" % ruim)


# ---------- massa: respostas de caderno ----------

func _massa_caderno() -> void:
	# 1 m³ de pinus = 500 kg; cubo de 10 cm de cobre = 0,001 m³ × 8.960 = 8,96 kg.
	_confere(_perto(Materiais.massa_de_volume("madeira pinus", 1.0), 500.0), "1 m³ de pinus")
	_confere(_perto(Materiais.massa_de_volume("cobre", 0.1 * 0.1 * 0.1), 8.96), "cubo de 10 cm de cobre")
	_confere(Materiais.massa_de_volume("aço", 0.0) == 0.0, "volume zero tem massa zero")
	# Cilindro de aço, raio 15 cm, comprimento 10 cm: V = π × 0,15² × 0,10 = 0,0070686 m³; m = 7.850 × V = 55,488 kg.
	var c := PecaCilindro.new()
	_confere(_perto_rel(c.volume(), 0.0070686), "volume do cilindro padrão %s, esperado 0,0070686" % c.volume())
	_confere(c.massa_automatica and c.material == "aço", "padrão: aço e massa automática")
	_confere(_perto_rel(c.massa(), 55.488), "massa do cilindro de aço %s kg, esperado 55,488" % c.massa())
	# Cilindro de alumínio, raio 5 cm, comprimento 20 cm: V = π × 0,05² × 0,20 = 0,0015708 m³; m = 2.700 × V = 4,2412 kg.
	c.definir_raio(0.05)
	c.definir_comprimento(0.20)
	c.definir_material("alumínio")
	_confere(_perto_rel(c.massa(), 4.2412), "massa do cilindro de alumínio %s kg, esperado 4,2412" % c.massa())
	c.free()


func _peca_troca_de_material() -> void:
	var c := PecaCilindro.new()
	var aco: float = c.massa()
	_confere(c.definir_material("alumínio"), "trocar para alumínio")
	_confere(c.material == "alumínio", "material depois da troca: %s" % c.material)
	_confere(_perto_rel(c.massa() / aco, 2700.0 / 7850.0), "massa deve acompanhar a densidade")
	_confere(_perto(c.atrito(), Materiais.atrito("alumínio")), "atrito da peça é o do material")
	# Dobrar o raio quadruplica o volume e a massa; dobrar o comprimento dobra.
	var antes: float = c.massa()
	c.definir_raio(c.raio * 2.0)
	_confere(_perto_rel(c.massa() / antes, 4.0), "dobrar o raio deve quadruplicar a massa")
	antes = c.massa()
	c.definir_comprimento(c.comprimento * 2.0)
	_confere(_perto_rel(c.massa() / antes, 2.0), "dobrar o comprimento deve dobrar a massa")
	c.free()


func _peca_massa_manual() -> void:
	var c := PecaCilindro.new()
	_confere(c.definir_massa_manual(3.0), "definir massa manual válida")
	_confere(not c.massa_automatica and _perto(c.massa(), 3.0), "massa manual deve valer 3 kg")
	c.definir_raio(0.30)
	c.definir_material("cobre")
	_confere(_perto(c.massa(), 3.0), "massa manual não muda com raio nem material")
	# Voltar ao automático: densidade × volume do cobre.
	c.definir_massa_automatica(true)
	_confere(c.massa_automatica and _perto(c.massa(), 8960.0 * c.volume()), "massa automática de volta")
	# Desligar o automático: a manual começa igual à massa de agora (sem salto).
	var agora: float = c.massa()
	c.definir_massa_automatica(false)
	_confere(not c.massa_automatica and _perto(c.massa(), agora) and _perto(c.massa_manual, agora), "desligar o automático não pode dar salto")
	c.definir_raio(0.05)
	_confere(_perto(c.massa(), agora), "depois de desligar, a massa não acompanha o raio")
	# Limites (0,1 g e 1.000 t valem).
	_confere(c.definir_massa_manual(0.0001) and c.definir_massa_manual(1.0e6), "limites da massa manual devem valer")
	c.free()
	# Peça sem forma (volume 0): desligar o automático fica no mínimo, nunca em 0.
	var base := Peca.new()
	_confere(base.massa() == 0.0, "peça sem forma tem massa automática 0")
	base.definir_massa_automatica(false)
	_confere(_perto(base.massa(), Peca.MASSA_MIN), "massa manual da peça sem forma deve ficar no mínimo")
	base.free()


func _peca_recusas() -> void:
	var c := PecaCilindro.new()
	c.definir_massa_manual(2.5)
	c.definir_material("PLA")
	var antes: String = JSON.stringify(c.dados())
	var cor_antes: Color = c.cor
	for ruim in [NAN, INF, -INF, 0.0, -1.0, 0.00009, 1.000001e6, 1.0e30]:
		_confere(not c.definir_massa_manual(ruim), "massa %s devia ser recusada" % ruim)
	for ruim in ["", "xyz", "pla", "Aço", "ferro  fundido"]:
		_confere(not c.definir_material(ruim), "material '%s' devia ser recusado" % ruim)
	_confere(JSON.stringify(c.dados()) == antes, "recusa mudou a peça")
	_confere(c.cor == cor_antes, "recusa mudou a cor")
	c.free()


# ---------- desenho ----------

func _visual() -> void:
	var c := PecaCilindro.new()
	_confere(c.cor == Materiais.cor("aço"), "cor inicial deve ser a do aço")
	var mat: StandardMaterial3D = c.malha.material_override as StandardMaterial3D
	_confere(mat != null and _perto(mat.roughness, 1.0 - Materiais.brilho("aço"), 1.0e-6), "rugosidade do aço = 1 − brilho")
	c.definir_material("latão")
	_confere(c.cor == Materiais.cor("latão") and mat.albedo_color == Materiais.cor("latão"), "cor e desenho devem acompanhar o latão")
	_confere(_perto(mat.roughness, 1.0 - Materiais.brilho("latão"), 1.0e-6), "rugosidade do latão")
	c.definir_material("MDF")
	var fosco: float = mat.roughness
	c.definir_material("acrílico")
	_confere(mat.roughness < fosco, "acrílico deve ser mais brilhante que MDF")
	# Cor própria vale até trocar o material (a troca pinta com a cor do novo material).
	c.definir_cor(Color.html("#ff8000"))
	_confere(mat.albedo_color == Color.html("#ff8000"), "cor própria no desenho")
	c.definir_material("PLA")
	_confere(c.cor == Materiais.cor("PLA"), "trocar o material pinta com a cor do material")
	c.free()


# ---------- dados ----------

func _dados_ida_e_volta() -> void:
	for automatica in [false, true]:
		var a := PecaCilindro.new()
		a.id = 7
		a.definir_material("latão")
		a.definir_raio(0.0375)
		a.definir_massa_manual(0.0075)
		a.definir_massa_automatica(automatica)
		var d: Dictionary = a.dados()
		_confere(d.get("material") == "latão" and d.get("massa_automatica") == automatica, "dados sem material ou modo de massa")
		_confere(d.has("massa_manual") and _perto(float(d["massa_manual"]), 0.0075), "massa manual salva %s" % d.get("massa_manual"))
		# Direto.
		var b := PecaCilindro.new()
		var erro: String = b.carregar(d)
		_confere(erro == "", "carregar direto: %s" % erro)
		_confere(JSON.stringify(b.dados()) == JSON.stringify(d), "dados mudaram na ida e volta direta (automática=%s)" % automatica)
		# Pelo JSON.
		var lido: Variant = JSON.parse_string(JSON.stringify(d))
		var c := PecaCilindro.new()
		erro = c.carregar(lido as Dictionary)
		_confere(erro == "", "carregar via JSON: %s" % erro)
		_confere(JSON.stringify(c.dados()) == JSON.stringify(d), "dados mudaram na ida e volta por JSON (automática=%s)" % automatica)
		_confere(c.material == "latão" and c.massa_automatica == automatica, "material e modo depois de carregar")
		_confere(_perto(c.massa(), a.massa()), "massa depois de carregar %s, esperado %s" % [c.massa(), a.massa()])
		a.free()
		b.free()
		c.free()


func _dados_invalidos() -> void:
	var base := PecaCilindro.new()
	base.id = 3
	var bom: Dictionary = base.dados()
	var c := PecaCilindro.new()
	c.carregar(bom)
	var antes: String = JSON.stringify(c.dados())
	var casos: Array = []
	var f := func(chave: String, valor: Variant) -> Dictionary:
		var x: Dictionary = bom.duplicate(true)
		x[chave] = valor
		return x
	for ruim in ["", "xyz", "Aço", 5, null, true, ["aço"]]:
		casos.append(["material %s" % [ruim], f.call("material", ruim)])
	for ruim in [1, 0, "true", "sim", null, 1.0]:
		casos.append(["massa_automatica %s" % [ruim], f.call("massa_automatica", ruim)])
	for ruim in [0.0, -1.0, 0.00005, 1.0e30, 1.000001e6, NAN, INF, "3", null, true, [3.0]]:
		casos.append(["massa_manual %s" % [ruim], f.call("massa_manual", ruim)])
	for chave in ["material", "massa_automatica", "massa_manual"]:
		var x: Dictionary = bom.duplicate(true)
		x.erase(chave)
		casos.append(["sem %s" % chave, x])
	for caso in casos:
		var d: Dictionary = caso[1]
		_confere(c.validar(d) != "", "dados inválidos aceitos: %s" % caso[0])
		_confere(c.carregar(d) != "", "carregar aceitou: %s" % caso[0])
		_confere(JSON.stringify(c.dados()) == antes, "dados inválidos mudaram a peça: %s" % caso[0])
	# Limites exatos valem.
	var lim: Dictionary = bom.duplicate(true)
	lim["massa_manual"] = 0.0001
	_confere(c.validar(lim) == "", "massa de 0,1 g devia valer")
	lim["massa_manual"] = 1.0e6
	_confere(c.validar(lim) == "", "massa de 1.000 t devia valer")
	base.free()
	c.free()


func _lista_ida_e_volta() -> void:
	var lista := ListaPecas.new()
	var a: Peca = ListaPecas.criar_por_tipo("cilindro")
	lista.adicionar(a)
	var b: Peca = ListaPecas.criar_por_tipo("cilindro")
	lista.adicionar(b)
	_confere(a.material == "aço" and a.massa_automatica, "peça criada pela lista começa em aço e automática")
	b.definir_material("borracha")
	b.definir_massa_manual(12.5)
	var d: Dictionary = lista.dados()
	var outra := ListaPecas.new()
	var erro: String = outra.carregar(JSON.parse_string(JSON.stringify(d)) as Dictionary)
	_confere(erro == "", "carregar lista por JSON: %s" % erro)
	_confere(JSON.stringify(outra.dados()) == JSON.stringify(d), "lista mudou na ida e volta por JSON")
	var b2: Peca = outra.por_id(2)
	_confere(b2 != null and b2.material == "borracha" and not b2.massa_automatica and _perto(b2.massa(), 12.5), "material e massa manual depois de carregar a lista")
	_confere(outra.por_id(1) != null and _perto_rel(outra.por_id(1).massa(), 55.488), "massa automática depois de carregar a lista")
	lista.free()
	outra.free()
