extends RefCounted
## Check da 1.8-5, sem janela: números gravados arredondados (`Peca.arredondar`, 7 casas em posição e rotação).
## Confere: contas de caderno (1,8 sai 1.8, não 1.79999995…; negativo; limite de 10.000 m; NaN e infinito passam),
## arredondar duas vezes dá o mesmo valor, o texto de uma peça não traz cauda de 32 bits, e a ida e volta de 300 peças
## (salvar, abrir, salvar, abrir, salvar) dá texto idêntico nos três, com posição e giro a menos de 1e-6 do original.

const N_PECAS: int = 300

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_contas()
	_texto_de_uma_peca()
	_ida_e_volta_muitas()
	return _erros


func _confere(ok: bool, frase: String) -> void:
	if not ok:
		_erros.append(frase)


func _contas() -> void:
	_confere(Peca.arredondar(Vector3(1.8, 0.0, 0.0).x) == 1.8, "1,8 (32 bits) não virou 1.8")
	_confere(Peca.arredondar(0.1 + 0.2) == 0.3, "0,1 + 0,2 não virou 0.3")
	_confere(Peca.arredondar(1.23456789) == 1.2345679, "1.23456789 não virou 1.2345679 (7 casas)")
	_confere(Peca.arredondar(-2.5000000123) == -2.5, "negativo não arredondou")
	_confere(Peca.arredondar(9999.99999999) == 10000.0, "perto de 10.000 m não arredondou")
	_confere(str(Peca.arredondar(-1.0e-9)) == "0.0", "-1e-9 deveria virar 0.0 sem sinal, veio %s" % str(Peca.arredondar(-1.0e-9)))
	_confere(is_nan(Peca.arredondar(NAN)), "NaN sumiu (virou número)")
	_confere(is_inf(Peca.arredondar(INF)) and Peca.arredondar(INF) > 0.0, "infinito sumiu")
	var pior: float = 0.0
	for i in 60:
		var x: float = Vector3(sin(float(i) * 1.7) * 900.0, 0.0, 0.0).x
		var r: float = Peca.arredondar(x)
		if Peca.arredondar(r) != r:
			_erros.append("arredondar duas vezes mudou o valor (x = %s)" % str(x))
			break
		pior = maxf(pior, absf(r - x))
	_confere(pior <= 5.0e-8, "arredondar errou por mais de 5e-8 (%s)" % str(pior))


func _texto_de_uma_peca() -> void:
	var lista := ListaPecas.new()
	var c := PecaCilindro.new()
	c.position = Vector3(1.8, -0.1, 3.3)
	c.rotation.z = 0.7
	c.definir_raio(0.05)
	c.definir_comprimento(0.2)
	lista.adicionar(c)
	var texto: String = FormatoProjeto.para_texto(lista)
	var cauda := RegEx.create_from_string("\\d\\.\\d{8,}")
	_confere(cauda.search(texto) == null, "o texto ainda traz número com 8 casas ou mais: %s" % (cauda.search(texto).get_string() if cauda.search(texto) != null else ""))
	var d: Dictionary = c.dados()
	_confere(d["posicao"] == [1.8, -0.1, 3.3], "dados() da posição não saiu 1.8, -0.1, 3.3: %s" % str(d["posicao"]))
	_confere(d["rotacao"] == [0.0, 0.0, 0.7], "dados() da rotação não saiu 0, 0, 0.7: %s" % str(d["rotacao"]))
	_confere(not texto.contains("-0.0,") and not texto.contains("-0.0\n"), "o texto traz -0.0")
	lista.free()


func _lista_com(n: int) -> ListaPecas:
	var lista := ListaPecas.new()
	for i in n:
		var c := PecaCilindro.new()
		var k: float = float(i)
		c.position = Vector3(sin(k * 1.37) * 80.0 + k * 0.1, cos(k * 0.71) * 5.0, fmod(k * 0.37, 50.0) - 1.0e-9 * k)
		c.rotation = Vector3(0.0, 0.0, fmod(k * 0.123456789, 6.28))
		c.definir_raio(0.05 + 0.001 * float(i % 50))
		c.definir_comprimento(0.2 + 0.01 * float(i % 40))
		c.definir_material("aço" if i % 2 == 0 else "madeira pinus")
		if i % 7 == 1:
			c.definir_massa_manual(2.5)
		c.nome = "Peça %d" % i
		lista.adicionar(c)
	return lista


func _ida_e_volta_muitas() -> void:
	var origem: ListaPecas = _lista_com(N_PECAS)
	var texto1: String = FormatoProjeto.para_texto(origem)
	var b := ListaPecas.new()
	var erro: String = FormatoProjeto.carregar(texto1, b)
	_confere(erro == "", "abrir o texto 1 falhou: %s" % erro)
	_confere(b.quantidade() == N_PECAS, "voltaram %d peças em vez de %d" % [b.quantidade(), N_PECAS])
	var texto2: String = FormatoProjeto.para_texto(b)
	_confere(texto1 == texto2, "salvar, abrir e salvar de novo mudou o texto (1 e 2)")
	var c := ListaPecas.new()
	erro = FormatoProjeto.carregar(texto2, c)
	_confere(erro == "", "abrir o texto 2 falhou: %s" % erro)
	_confere(texto2 == FormatoProjeto.para_texto(c), "o terceiro ciclo mudou o texto (2 e 3)")
	var maior: float = 0.0
	for p in origem.todas():
		var q: Peca = b.por_id(p.id)
		if q == null:
			_erros.append("peça %d sumiu na volta" % p.id)
			break
		maior = maxf(maior, p.position.distance_to(q.position))
		maior = maxf(maior, absf(p.rotation.z - q.rotation.z))
		if q.nome != p.nome or q.massa_manual != p.massa_manual or q.material != p.material:
			_erros.append("peça %d voltou com nome, massa ou material diferente" % p.id)
			break
	_confere(maior <= 1.0e-6, "posição ou giro andou %s (limite 1e-6) na ida e volta" % str(maior))
	origem.free()
	b.free()
	c.free()
