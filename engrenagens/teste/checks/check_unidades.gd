extends RefCounted
## Check da parte 0.3: unidades (conversões, formato pt-BR, leitura de texto).
## Respostas de caderno. Conversões são exatas: tolerância 1e-9 (bem abaixo dos 0,1% exigidos).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_tabela()
	_para_si()
	_ida_e_volta()
	_formato()
	_formatar_com_unidade()
	_leitura_valida()
	_leitura_invalida()
	return _erros


# ---------------------------------------------------------------- ajudantes

func _perto(nome: String, valor: float, esperado: float, tol: float = 1.0e-9) -> void:
	var folga: float = tol * absf(esperado) if esperado != 0.0 else tol
	# NaN nunca passa: a comparação com NaN é falsa.
	if not (absf(valor - esperado) <= folga):
		_erros.append("%s: veio %s, esperado %s" % [nome, valor, esperado])


func _igual(nome: String, valor: String, esperado: String) -> void:
	if valor != esperado:
		_erros.append("%s: veio '%s', esperado '%s'" % [nome, valor, esperado])


func _verdade(nome: String, condicao: bool) -> void:
	if not condicao:
		_erros.append(nome)


func _si(texto: String, padrao: String = "") -> float:
	var r: Dictionary = Unidades.ler(texto, padrao)
	if not r["ok"]:
		_erros.append("leitura de '%s' falhou: %s" % [texto, r["erro"]])
		return NAN
	return r["si"]


# ---------------------------------------------------------------- testes

func _tabela() -> void:
	# Constantes do docs/gdd/unidades.md.
	_perto("KGF", Unidades.KGF, 9.80665)
	_perto("CV", Unidades.CV, 735.49875)
	_perto("WH", Unidades.WH, 3600.0)
	_perto("BAR", Unidades.BAR, 100000.0)
	_perto("RPM = 2π/60", Unidades.RPM, 2.0 * PI / 60.0)
	_perto("KMH = 1/3,6", Unidades.KMH, 1.0 / 3.6)
	_perto("LITRO", Unidades.LITRO, 0.001)
	_perto("AH", Unidades.AH, 3600.0)
	_perto("G_CM3", Unidades.G_CM3, 1000.0)
	_perto("gravidade padrão", Unidades.G_PADRAO, 9.80665)

	# Unidade padrão (a primeira) de cada grandeza.
	var padroes: Dictionary = {
		"comprimento": "m", "massa": "kg", "velocidade": "km/h", "rotacao": "rpm", "angulo": "°",
		"forca": "N", "torque": "N·m", "amortecimento": "N·m·s/rad", "potencia": "W", "energia": "J", "temperatura": "°C",
		"tempo": "s", "volume": "L", "vazao": "L/min", "pressao": "kPa", "densidade": "kg/m³",
		"tensao": "V", "corrente": "A", "resistencia": "Ω", "carga": "mAh", "custo": "R$",
	}
	for g: String in padroes:
		_igual("padrão de " + g, Unidades.padrao(g), padroes[g])
	_verdade("toda grandeza da tabela tem padrão testado", padroes.size() == Unidades.TABELA.size())

	# Nenhum símbolo repetido (nem entre grandezas, nem igual quando em minúsculas).
	var vistos: Dictionary = {}
	var vistos_min: Dictionary = {}
	for g: String in Unidades.TABELA:
		for par: Array in Unidades.TABELA[g]:
			var simb: String = par[0]
			_verdade("símbolo repetido: " + simb, not vistos.has(simb))
			_verdade("símbolo repetido ao ignorar maiúsculas: " + simb, not vistos_min.has(simb.to_lower()))
			vistos[simb] = true
			vistos_min[simb.to_lower()] = true
			_igual("grandeza_de " + simb, Unidades.grandeza_de(simb), g)

	# Os caracteres especiais são os certos: ômega grego, ponto médio e grau (e as variantes digitadas).
	_verdade("Ω (ômega grego) conhecido", Unidades.conhece(char(0x03A9)))
	_verdade("sinal de ohm (U+2126) conhecido", Unidades.conhece(char(0x2126)))
	_verdade("kΩ com sinal de ohm conhecido", Unidades.conhece("k" + char(0x2126)))
	_verdade("N·m com ponto médio conhecido", Unidades.conhece("N" + char(0xB7) + "m"))
	_verdade("° (grau) conhecido", Unidades.conhece(char(0xB0)))
	_verdade("º (ordinal) + C conhecido", Unidades.conhece(char(0xBA) + "C"))
	_verdade("km/h minúsculo e maiúsculo", Unidades.conhece("KM/H") and Unidades.conhece("km/h"))

	# Unidade desconhecida: NaN, sem travar.
	_verdade("unidade desconhecida dá NaN", is_nan(Unidades.para_si(1.0, "xyz")))
	_verdade("unidade vazia dá NaN", is_nan(Unidades.de_si(1.0, "")))
	_igual("grandeza de unidade desconhecida", Unidades.grandeza_de("xyz"), "")
	_igual("padrão de grandeza desconhecida", Unidades.padrao("xyz"), "")


func _para_si() -> void:
	# Respostas de caderno: valor na unidade da tela -> SI.
	_perto("1,5 kg", Unidades.para_si(1.5, "kg"), 1.5)
	_perto("1500 g", Unidades.para_si(1500.0, "g"), 1.5)
	_perto("2 t", Unidades.para_si(2.0, "t"), 2000.0)
	_perto("36 km/h = 10 m/s", Unidades.para_si(36.0, "km/h"), 10.0)
	_perto("30 km/h", Unidades.para_si(30.0, "km/h"), 8.333333333333334)
	_perto("5 m/s", Unidades.para_si(5.0, "m/s"), 5.0)
	_perto("25 cm", Unidades.para_si(25.0, "cm"), 0.25)
	_perto("120 mm", Unidades.para_si(120.0, "mm"), 0.12)
	_perto("1,5 km", Unidades.para_si(1.5, "km"), 1500.0)
	_perto("60 rpm = 2π rad/s", Unidades.para_si(60.0, "rpm"), TAU)
	_perto("90 °/s = π/2 rad/s", Unidades.para_si(90.0, "°/s"), PI / 2.0)
	_perto("180 ° = π rad", Unidades.para_si(180.0, "°"), PI)
	_perto("2 kgf", Unidades.para_si(2.0, "kgf"), 19.6133)
	_perto("10 N·cm", Unidades.para_si(10.0, "N·cm"), 0.1)
	_perto("1 kgf·m", Unidades.para_si(1.0, "kgf·m"), 9.80665)
	_perto("1 cv", Unidades.para_si(1.0, "cv"), 735.49875)
	_perto("2 kW", Unidades.para_si(2.0, "kW"), 2000.0)
	_perto("1 Wh", Unidades.para_si(1.0, "Wh"), 3600.0)
	_perto("1 kWh", Unidades.para_si(1.0, "kWh"), 3600000.0)
	_perto("2 kJ", Unidades.para_si(2.0, "kJ"), 2000.0)
	_perto("25 °C (interna também é °C)", Unidades.para_si(25.0, "°C"), 25.0)
	_perto("-10 °C", Unidades.para_si(-10.0, "°C"), -10.0)
	_perto("90 min", Unidades.para_si(90.0, "min"), 5400.0)
	_perto("2 h", Unidades.para_si(2.0, "h"), 7200.0)
	_perto("1 L", Unidades.para_si(1.0, "L"), 0.001)
	_perto("500 mL", Unidades.para_si(500.0, "mL"), 0.0005)
	_perto("60 L/min", Unidades.para_si(60.0, "L/min"), 0.001)
	_perto("1 L/s", Unidades.para_si(1.0, "L/s"), 0.001)
	_perto("1 bar", Unidades.para_si(1.0, "bar"), 100000.0)
	_perto("101,325 kPa", Unidades.para_si(101.325, "kPa"), 101325.0)
	_perto("1 g/cm³ (água)", Unidades.para_si(1.0, "g/cm³"), 1000.0)
	_perto("500 mA", Unidades.para_si(500.0, "mA"), 0.5)
	_perto("2,2 kΩ", Unidades.para_si(2.2, "kΩ"), 2200.0)
	_perto("12 V", Unidades.para_si(12.0, "V"), 12.0)
	_perto("2000 mAh = 7200 C", Unidades.para_si(2000.0, "mAh"), 7200.0)
	_perto("1 Ah = 3600 C", Unidades.para_si(1.0, "Ah"), 3600.0)
	_perto("R$ 12,50", Unidades.para_si(12.5, "R$"), 12.5)
	# De SI para a tela (inverso).
	_perto("10 m/s em km/h", Unidades.de_si(10.0, "km/h"), 36.0)
	_perto("TAU rad/s em rpm", Unidades.de_si(TAU, "rpm"), 60.0)
	_perto("19,6133 N em kgf", Unidades.de_si(19.6133, "kgf"), 2.0)


func _ida_e_volta() -> void:
	# Qualquer unidade: de_si(para_si(x)) volta ao mesmo x.
	for g: String in Unidades.TABELA:
		for par: Array in Unidades.TABELA[g]:
			var simb: String = par[0]
			var volta: float = Unidades.de_si(Unidades.para_si(123.456, simb), simb)
			_perto("ida e volta " + simb, volta, 123.456, 1.0e-12)
			_verdade("fator positivo de " + simb, Unidades.fator(simb) > 0.0)


func _formato() -> void:
	_igual("1234,5", Unidades.formatar_numero(1234.5), "1.234,5")
	_igual("1234,56", Unidades.formatar_numero(1234.56), "1.234,56")
	_igual("1234,567 com 2 casas", Unidades.formatar_numero(1234.567), "1.234,57")
	_igual("0,5", Unidades.formatar_numero(0.5), "0,5")
	_igual("2 sem zeros sobrando", Unidades.formatar_numero(2.0), "2")
	_igual("0", Unidades.formatar_numero(0.0), "0")
	_igual("999", Unidades.formatar_numero(999.0), "999")
	_igual("1000", Unidades.formatar_numero(1000.0), "1.000")
	_igual("milhão", Unidades.formatar_numero(1234567.891), "1.234.567,89")
	_igual("negativo", Unidades.formatar_numero(-1234567.891), "-1.234.567,89")
	_igual("negativo pequeno", Unidades.formatar_numero(-0.25), "-0,25")
	_igual("-0,001 com 2 casas vira 0", Unidades.formatar_numero(-0.001), "0")
	_igual("0 casas", Unidades.formatar_numero(2.6, 0), "3")
	_igual("3 casas", Unidades.formatar_numero(3.14159, 3), "3,142")
	_igual("zeros fixos", Unidades.formatar_numero(12.5, 2, true), "12,50")
	_igual("zeros fixos inteiro", Unidades.formatar_numero(1234.0, 2, true), "1.234,00")
	_igual("NaN", Unidades.formatar_numero(NAN), "—")
	_igual("infinito", Unidades.formatar_numero(INF), "—")


func _formatar_com_unidade() -> void:
	_igual("30 km/h", Unidades.formatar(10.0 / 1.2, "km/h", 1), "30 km/h")
	_igual("1,5 kg", Unidades.formatar(1.5, "kg"), "1,5 kg")
	_igual("m/s", Unidades.formatar(10.0, "m/s"), "10 m/s")
	_igual("25 cm", Unidades.formatar(0.25, "cm"), "25 cm")
	_igual("60 rpm", Unidades.formatar(TAU, "rpm"), "60 rpm")
	_igual("25 °C", Unidades.formatar(25.0, "°C"), "25 °C")
	_igual("1.500 g", Unidades.formatar(1.5, "g"), "1.500 g")
	_igual("R$ na frente com 2 casas", Unidades.formatar(1234.5, "R$"), "R$ 1.234,50")
	_igual("unidade desconhecida", Unidades.formatar(1.0, "xyz"), "—")
	_igual("valor NaN", Unidades.formatar(NAN, "kg"), "—")


func _leitura_valida() -> void:
	_perto("'1,5 kg'", _si("1,5 kg"), 1.5)
	_perto("'1,5kg' (sem espaço)", _si("1,5kg"), 1.5)
	_perto("'  1,5   KG ' (espaços e maiúsculas)", _si("  1,5   KG "), 1.5)
	_perto("'30 km/h'", _si("30 km/h"), 8.333333333333334)
	_perto("'30km/h'", _si("30km/h"), 8.333333333333334)
	_perto("'25 cm'", _si("25 cm"), 0.25)
	_perto("'1.234,5 g'", _si("1.234,5 g"), 1.2345)
	_perto("'1234,5 g'", _si("1234,5 g"), 1.2345)
	_perto("'1.234 g' (ponto de milhar)", _si("1.234 g"), 1.234)
	_perto("'1.5 m' (ponto decimal)", _si("1.5 m"), 1.5)
	_perto("'0.001 kg'", _si("0.001 kg"), 0.001)
	_perto("'1,234.5 m' (estilo inglês)", _si("1,234.5 m"), 1234.5)
	_perto("'.5 kg'", _si(".5 kg"), 0.5)
	_perto("'-5 °C'", _si("-5 °C"), -5.0)
	_perto("'25ºC' (º ordinal)", _si("25" + char(0xBA) + "C"), 25.0)
	_perto("'-5 °C' com menos tipográfico", _si(char(0x2212) + "5 °C"), -5.0)
	_perto("'R$ 12,50'", _si("R$ 12,50"), 12.5)
	_perto("'r$12,50'", _si("r$12,50"), 12.5)
	_perto("'12,50 R$'", _si("12,50 R$"), 12.5)
	_perto("'3 cv'", _si("3 cv"), 2206.49625)
	_perto("'120 rpm'", _si("120 rpm"), 12.566370614359172)
	_perto("'2 N.m'", _si("2 N.m"), 2.0)
	_perto("'2 Nm'", _si("2 Nm"), 2.0)
	_perto("'3 kohm'", _si("3 kohm"), 3000.0)
	_perto("'1 l'", _si("1 l"), 0.001)
	_perto("'1 m3'", _si("1 m3"), 1.0)
	_perto("'90°'", _si("90°"), PI / 2.0)

	# Sem unidade digitada: usa a padrão do campo.
	_perto("'0,5' no campo kg", _si("0,5", "kg"), 0.5)
	_perto("'20' no campo km/h", _si("20", "km/h"), 20.0 / 3.6)
	_perto("'2 g' no campo kg (unidade digitada vence)", _si("2 g", "kg"), 0.002)

	# Campos devolvidos.
	var r: Dictionary = Unidades.ler("1,5 kg")
	_verdade("ler: ok", r["ok"])
	_perto("ler: valor", r["valor"], 1.5)
	_igual("ler: unidade", r["unidade"], "kg")
	_igual("ler: grandeza", r["grandeza"], "massa")
	r = Unidades.ler("KM/H".insert(0, "30 "))
	_igual("ler: símbolo corrigido", r["unidade"], "km/h")


func _leitura_invalida() -> void:
	var casos: Array = [
		["", ""],
		["   ", ""],
		["abc", ""],
		["kg", ""],
		["1,5", ""], # sem unidade e sem padrão
		["1,5 xyz", ""],
		["1,2,3 kg", ""],
		["1.2.3 kg", ""],
		["--5 kg", ""],
		["1 2 kg", ""],
		["1,5 m", "kg"], # comprimento num campo de massa
		["30 km/h", "kg"],
		["1e400 kg", ""],
		[",", "kg"],
		["R$", ""],
	]
	for c: Array in casos:
		var r: Dictionary = Unidades.ler(c[0], c[1])
		_verdade("deveria dar erro: '%s' (padrão '%s')" % [c[0], c[1]], not r["ok"])
		if not r["ok"]:
			_verdade("erro sem mensagem: '%s'" % c[0], str(r["erro"]) != "")
	# Número gigante: erro, nunca infinito.
	var g: Dictionary = Unidades.ler("9".repeat(400) + " kg")
	_verdade("número gigante dá erro", not g["ok"])
	# Unidade padrão inválida.
	var p: Dictionary = Unidades.ler("1", "xyz")
	_verdade("unidade padrão desconhecida dá erro", not p["ok"])
