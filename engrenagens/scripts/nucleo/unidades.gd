class_name Unidades
extends RefCounted
## Unidades do Brasil (parte 0.3). Dentro da simulação tudo é SI; esta classe converte só na borda
## (tela, painel, salvar e ler). Ver docs/gdd/unidades.md.
##
## - conversões: para_si(valor, "km/h") e de_si(valor_si, "km/h")
## - formato pt-BR: formatar_numero(1234.5) -> "1.234,5"; formatar(8.3333, "km/h", 1) -> "30 km/h"
## - leitura de texto: ler("1,5 kg") -> {"ok": true, "si": 1.5, "valor": 1.5, "unidade": "kg", "grandeza": "massa"}
##
## Unidade desconhecida dá NAN (a simulação já trata NaN) e `formatar` mostra "—".

# Constantes de conversão (sempre estas, em todas as contas).
const G_PADRAO: float = 9.80665 # m/s², gravidade padrão (editável por projeto)
const KGF: float = 9.80665 # N por kgf
const CV: float = 735.49875 # W por cv
const WH: float = 3600.0 # J por Wh
const BAR: float = 100000.0 # Pa por bar (1 bar = 100 kPa)
const RPM: float = TAU / 60.0 # rad/s por rpm (2π/60)
const KMH: float = 1.0 / 3.6 # m/s por km/h
const LITRO: float = 0.001 # m³ por L
const AH: float = 3600.0 # C por Ah
const G_CM3: float = 1000.0 # kg/m³ por g/cm³
const GRAU: float = PI / 180.0 # rad por grau

## Por grandeza: lista de [símbolo, fator para SI]. A primeira unidade é a padrão da tela.
## valor em SI = valor na unidade * fator (a temperatura só usa °C, que já é a interna).
const TABELA: Dictionary = {
	"comprimento": [["m", 1.0], ["cm", 0.01], ["mm", 0.001], ["km", 1000.0]],
	"massa": [["kg", 1.0], ["g", 0.001], ["t", 1000.0]],
	"velocidade": [["km/h", KMH], ["m/s", 1.0]],
	"rotacao": [["rpm", RPM], ["°/s", GRAU]],
	"angulo": [["°", GRAU]],
	"forca": [["N", 1.0], ["kgf", KGF]],
	"torque": [["N·m", 1.0], ["N·cm", 0.01], ["kgf·m", KGF]],
	"amortecimento": [["N·m·s/rad", 1.0]],
	"potencia": [["W", 1.0], ["kW", 1000.0], ["cv", CV]],
	"energia": [["J", 1.0], ["kJ", 1000.0], ["Wh", WH], ["kWh", 1000.0 * WH]],
	"temperatura": [["°C", 1.0]],
	"tempo": [["s", 1.0], ["min", 60.0], ["h", 3600.0]],
	"volume": [["L", LITRO], ["mL", 1.0e-6], ["m³", 1.0]],
	"vazao": [["L/min", LITRO / 60.0], ["L/s", LITRO]],
	"pressao": [["kPa", 1000.0], ["bar", BAR], ["Pa", 1.0]],
	"densidade": [["kg/m³", 1.0], ["g/cm³", G_CM3]],
	"tensao": [["V", 1.0]],
	"corrente": [["A", 1.0], ["mA", 0.001]],
	"resistencia": [["Ω", 1.0], ["kΩ", 1000.0]],
	"carga": [["mAh", AH / 1000.0], ["Ah", AH]],
	"custo": [["R$", 1.0]],
}

## Formas que a pessoa costuma digitar (chaves em minúsculas, já sem espaços) -> símbolo certo.
const APELIDOS: Dictionary = {
	"nm": "N·m", "n.m": "N·m", "n*m": "N·m",
	"ncm": "N·cm", "n.cm": "N·cm", "n*cm": "N·cm",
	"kgfm": "kgf·m", "kgf.m": "kgf·m", "kgf*m": "kgf·m",
	"nms/rad": "N·m·s/rad", "n.m.s/rad": "N·m·s/rad",
	"m3": "m³", "kg/m3": "kg/m³", "g/cm3": "g/cm³",
	"ohm": "Ω", "ohms": "Ω", "kohm": "kΩ", "kohms": "kΩ",
	"grau": "°", "graus": "°", "c": "°C", "kmh": "km/h",
	"real": "R$", "reais": "R$",
}

static var _por_simbolo: Dictionary = {} # símbolo -> [grandeza, fator]
static var _por_minuscula: Dictionary = {} # símbolo em minúsculas -> símbolo


# ---------------------------------------------------------------- tabela

static func _garantir_indice() -> void:
	if not _por_simbolo.is_empty():
		return
	for g: String in TABELA:
		for par: Array in TABELA[g]:
			var simb: String = par[0]
			_por_simbolo[simb] = [g, par[1]]
			_por_minuscula[simb.to_lower()] = simb


## Símbolo certo (ex.: "KM/H" -> "km/h", "ohm" -> "Ω"), ou "" se não conhece.
static func _simbolo(texto: String) -> String:
	_garantir_indice()
	var t: String = texto.strip_edges().replace(" ", "")
	t = t.replace("\u00BA", "\u00B0") # º (ordinal) -> ° (grau)
	t = t.replace("\u2126", "\u03A9") # sinal de ohm -> ômega grego
	t = t.replace("\u22C5", "\u00B7") # ⋅ -> ·
	if t.is_empty():
		return ""
	if _por_simbolo.has(t):
		return t
	var mi: String = t.to_lower()
	if _por_minuscula.has(mi):
		return _por_minuscula[mi]
	if APELIDOS.has(mi):
		return APELIDOS[mi]
	return ""


static func conhece(unidade: String) -> bool:
	return _simbolo(unidade) != ""


## Nome da grandeza da unidade (ex.: "km/h" -> "velocidade"), ou "" se não conhece.
static func grandeza_de(unidade: String) -> String:
	var simb: String = _simbolo(unidade)
	if simb == "":
		return ""
	return _por_simbolo[simb][0]


## Unidades da grandeza, a padrão primeiro (para listas no painel). Vazio se a grandeza não existe.
static func unidades_da(grandeza: String) -> Array:
	var lista: Array = []
	if TABELA.has(grandeza):
		for par: Array in TABELA[grandeza]:
			lista.append(par[0])
	return lista


## Unidade padrão da tela para a grandeza, ou "" se não existe.
static func padrao(grandeza: String) -> String:
	var lista: Array = unidades_da(grandeza)
	return lista[0] if not lista.is_empty() else ""


# ---------------------------------------------------------------- conversão

## Fator para SI (valor em SI = valor * fator), ou NAN se a unidade for desconhecida.
static func fator(unidade: String) -> float:
	var simb: String = _simbolo(unidade)
	if simb == "":
		return NAN
	return _por_simbolo[simb][1]


## Valor na unidade da tela -> SI. Ex.: para_si(36.0, "km/h") = 10.0 (m/s).
static func para_si(valor: float, unidade: String) -> float:
	return valor * fator(unidade)


## Valor em SI -> unidade da tela. Ex.: de_si(10.0, "km/h") = 36.0.
static func de_si(valor_si: float, unidade: String) -> float:
	return valor_si / fator(unidade)


# ---------------------------------------------------------------- formato pt-BR

## Número em pt-BR: ponto de milhar e vírgula decimal (1.234,5). Sem zeros sobrando no fim,
## a menos que `zeros_fixos` seja verdadeiro (12,50). NaN e infinito viram "—".
static func formatar_numero(valor: float, casas: int = 2, zeros_fixos: bool = false) -> String:
	if is_nan(valor) or is_inf(valor):
		return "—"
	var c: int = clampi(casas, 0, 12)
	var texto: String = ("%." + str(c) + "f") % absf(valor)
	var partes: PackedStringArray = texto.split(".")
	var inteira: String = partes[0]
	var frac: String = partes[1] if partes.size() > 1 else ""
	# Sem sinal de menos quando o arredondamento dá zero (-0,001 com 2 casas vira "0").
	var zero: bool = inteira.replace("0", "") == "" and frac.replace("0", "") == ""
	if not zeros_fixos:
		frac = frac.rstrip("0")
	var agrupada: String = ""
	var n: int = inteira.length()
	for i in n:
		if i > 0 and (n - i) % 3 == 0:
			agrupada += "."
		agrupada += inteira[i]
	var saida: String = agrupada
	if frac != "":
		saida += "," + frac
	if valor < 0.0 and not zero:
		saida = "-" + saida
	return saida


## Valor em SI mostrado na unidade da tela, com a unidade: formatar(8.3333, "km/h", 1) = "30 km/h".
## R$ vai na frente e sempre com 2 casas ("R$ 12,50"). Unidade desconhecida ou valor inválido: "—".
static func formatar(valor_si: float, unidade: String, casas: int = 2) -> String:
	var simb: String = _simbolo(unidade)
	if simb == "":
		return "—"
	var v: float = de_si(valor_si, simb)
	if is_nan(v) or is_inf(v):
		return "—"
	if simb == "R$":
		return "R$ " + formatar_numero(v, 2, true)
	return formatar_numero(v, casas) + " " + simb


# ---------------------------------------------------------------- leitura de texto

## Lê o que a pessoa digitou: "1,5 kg", "30 km/h", "25cm", "R$ 12,50", "1.234,5 g".
## Sem unidade digitada, usa `unidade_padrao`. Com `unidade_padrao`, a unidade digitada tem que
## ser da mesma grandeza (kg num campo de massa: ok; km/h num campo de massa: erro).
## Devolve {"ok": true, "valor": número digitado, "unidade": símbolo, "grandeza": nome, "si": valor em SI}
## ou {"ok": false, "erro": mensagem em português}. Nunca devolve NaN nem infinito.
static func ler(texto: String, unidade_padrao: String = "") -> Dictionary:
	var t: String = texto.strip_edges().replace("\u2212", "-") # − (menos tipográfico) -> -
	if t.is_empty():
		return _erro("campo vazio")
	var simb_padrao: String = ""
	if unidade_padrao != "":
		simb_padrao = _simbolo(unidade_padrao)
		if simb_padrao == "":
			return _erro("unidade padrão desconhecida: " + unidade_padrao)
	var num_txt: String = ""
	var uni_txt: String = ""
	if t.to_lower().begins_with("r$"):
		uni_txt = "R$"
		num_txt = t.substr(2).strip_edges()
	else:
		var i: int = 0
		while i < t.length() and "+-0123456789.,".contains(t[i]):
			i += 1
		num_txt = t.substr(0, i)
		uni_txt = t.substr(i).strip_edges()
	var r: Dictionary = _numero_ptbr(num_txt)
	if not r["ok"]:
		return _erro(r["erro"])
	var valor: float = r["valor"]
	var simb: String = ""
	if uni_txt.is_empty():
		if simb_padrao == "":
			return _erro("faltou a unidade")
		simb = simb_padrao
	else:
		simb = _simbolo(uni_txt)
		if simb == "":
			return _erro("unidade desconhecida: " + uni_txt)
		if simb_padrao != "" and grandeza_de(simb) != grandeza_de(simb_padrao):
			return _erro("unidade %s não serve aqui (esperado: %s)" % [simb, grandeza_de(simb_padrao)])
	var si: float = para_si(valor, simb)
	if not is_finite(si):
		return _erro("valor grande demais")
	return {"ok": true, "valor": valor, "unidade": simb, "grandeza": grandeza_de(simb), "si": si}


static func _erro(mensagem: String) -> Dictionary:
	return {"ok": false, "erro": mensagem}


## Número escrito em pt-BR. Aceita "1.234,5" e "1234,5" (vírgula decimal, ponto de milhar), "1,5",
## ".5" e também "1.5" (ponto com 1 ou 2 casas, ou 4 ou mais, ou começando em 0, é decimal).
## "1.234" é 1234 (ponto de milhar). Com os dois sinais, o último é o decimal ("1,234.5" = 1234,5).
static func _numero_ptbr(txt: String) -> Dictionary:
	var s: String = txt
	var sinal: float = 1.0
	if s.begins_with("-"):
		sinal = -1.0
		s = s.substr(1)
	elif s.begins_with("+"):
		s = s.substr(1)
	if s.is_empty():
		return _erro("faltou o número")
	for i in s.length():
		if not "0123456789.,".contains(s[i]):
			return _erro("número inválido")
	var inteira: String = ""
	var frac: String = ""
	var n_virg: int = s.count(",")
	var n_pt: int = s.count(".")
	if n_virg > 0 and n_pt > 0:
		var pos: int = maxi(s.rfind(","), s.rfind("."))
		var sep_dec: String = s[pos]
		var sep_mil: String = "." if sep_dec == "," else ","
		if s.count(sep_dec) != 1:
			return _erro("número inválido")
		inteira = s.substr(0, pos)
		frac = s.substr(pos + 1)
		if not _milhar_valido(inteira, sep_mil):
			return _erro("número inválido")
		inteira = inteira.replace(sep_mil, "")
	elif n_virg > 0:
		if n_virg > 1:
			return _erro("número inválido")
		var pv: PackedStringArray = s.split(",")
		inteira = pv[0]
		frac = pv[1]
	elif n_pt > 0:
		var pp: PackedStringArray = s.split(".")
		if n_pt == 1:
			var g0: String = pp[0]
			if pp[1].length() == 3 and g0.length() >= 1 and g0.length() <= 3 and not g0.begins_with("0"):
				inteira = g0 + pp[1] # 1.234 = mil duzentos e trinta e quatro
			else:
				inteira = g0
				frac = pp[1]
		else:
			if not _milhar_valido(s, "."):
				return _erro("número inválido")
			inteira = s.replace(".", "")
	else:
		inteira = s
	if inteira.is_empty() and frac.is_empty():
		return _erro("faltou o número")
	if inteira.is_empty():
		inteira = "0"
	if frac.is_empty():
		frac = "0"
	var v: float = (inteira + "." + frac).to_float()
	if not is_finite(v):
		return _erro("valor grande demais")
	return {"ok": true, "valor": sinal * v}


## Grupos de milhar válidos: primeiro de 1 a 3 dígitos (sem começar em 0), os demais com 3.
static func _milhar_valido(txt: String, sep: String) -> bool:
	var grupos: PackedStringArray = txt.split(sep)
	if grupos.size() < 2:
		return false
	var primeiro: String = grupos[0]
	if primeiro.length() < 1 or primeiro.length() > 3 or primeiro.begins_with("0"):
		return false
	for i in range(1, grupos.size()):
		if grupos[i].length() != 3:
			return false
	return true
