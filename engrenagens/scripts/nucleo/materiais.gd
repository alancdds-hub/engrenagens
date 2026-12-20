class_name Materiais
extends RefCounted
## Catálogo de materiais (parte 1.2). Dados e regras sem Node, tudo em SI.
## A peça guarda só o NOME do material (nunca um índice); o resto vem daqui:
##   densidade: kg/m³ (massa automática = densidade × volume)
##   atrito: coeficiente de atrito seco de deslizamento, sem unidade (valor didático aproximado, contra superfície lisa)
##   cor: texto HTML "rrggbb" (cor-base da peça)
##   brilho: 0 (fosco) a 1 (espelho); o desenho usa rugosidade = 1 − brilho
## Densidades: tabela de `docs/gdd/jogo.md`. A edição pelo usuário virá com o painel (1.5): por ora a lista é o catálogo.

const PADRAO: String = "aço"
const DENSIDADE_MIN: float = 10.0
const DENSIDADE_MAX: float = 25000.0
const ATRITO_MAX: float = 2.0

const LISTA: Array = [
	{"nome": "aço", "densidade": 7850.0, "atrito": 0.50, "cor": "8d99a8", "brilho": 0.80},
	{"nome": "alumínio", "densidade": 2700.0, "atrito": 0.45, "cor": "c4c9cf", "brilho": 0.75},
	{"nome": "latão", "densidade": 8500.0, "atrito": 0.35, "cor": "d4a93c", "brilho": 0.80},
	{"nome": "cobre", "densidade": 8960.0, "atrito": 0.45, "cor": "c26b3a", "brilho": 0.80},
	{"nome": "ferro fundido", "densidade": 7200.0, "atrito": 0.40, "cor": "4f5358", "brilho": 0.35},
	{"nome": "ABS", "densidade": 1050.0, "atrito": 0.40, "cor": "e0ddd2", "brilho": 0.55},
	{"nome": "PLA", "densidade": 1240.0, "atrito": 0.30, "cor": "3fae6a", "brilho": 0.50},
	{"nome": "nylon", "densidade": 1140.0, "atrito": 0.30, "cor": "efe9d8", "brilho": 0.45},
	{"nome": "acrílico", "densidade": 1190.0, "atrito": 0.40, "cor": "9fd3e6", "brilho": 0.90},
	{"nome": "madeira pinus", "densidade": 500.0, "atrito": 0.40, "cor": "d9b47a", "brilho": 0.20},
	{"nome": "MDF", "densidade": 750.0, "atrito": 0.35, "cor": "b98f5e", "brilho": 0.15},
	{"nome": "borracha", "densidade": 1100.0, "atrito": 0.90, "cor": "2f2f33", "brilho": 0.10},
]


## Nomes na ordem do catálogo.
static func nomes() -> Array[String]:
	var r: Array[String] = []
	for m in LISTA:
		r.append(String((m as Dictionary)["nome"]))
	return r


## Nome exato (maiúsculas e acentos contam).
static func existe(nome: String) -> bool:
	return _achar(nome) >= 0


## Cópia dos dados do material (mexer nela não muda o catálogo). Nome desconhecido: dicionário vazio.
static func obter(nome: String) -> Dictionary:
	var i: int = _achar(nome)
	if i < 0:
		return {}
	return (LISTA[i] as Dictionary).duplicate()


## Densidade em kg/m³. Nome desconhecido: NAN (a simulação acusa NaN em vez de calar).
static func densidade(nome: String) -> float:
	return _campo(nome, "densidade")


## Coeficiente de atrito (sem unidade). Nome desconhecido: NAN.
static func atrito(nome: String) -> float:
	return _campo(nome, "atrito")


## Brilho de 0 a 1. Nome desconhecido: NAN.
static func brilho(nome: String) -> float:
	return _campo(nome, "brilho")


## Cor do material. Nome desconhecido: magenta (aparece na hora, não passa despercebido).
static func cor(nome: String) -> Color:
	var i: int = _achar(nome)
	if i < 0:
		return Color(1.0, 0.0, 1.0)
	return Color.html(String((LISTA[i] as Dictionary)["cor"]))


## Massa em kg = densidade (kg/m³) × volume (m³). Nome desconhecido: NAN.
static func massa_de_volume(nome: String, volume_m3: float) -> float:
	return densidade(nome) * volume_m3


static func _achar(nome: String) -> int:
	for i in LISTA.size():
		if String((LISTA[i] as Dictionary)["nome"]) == nome:
			return i
	return -1


static func _campo(nome: String, campo: String) -> float:
	var i: int = _achar(nome)
	if i < 0:
		return NAN
	return float((LISTA[i] as Dictionary)[campo])
