class_name Peca
extends Node3D
## Peça base (parte 1.1): tudo o que toda peça tem em comum.
## id (inteiro único na lista, dado por `ListaPecas`), tipo (nome em texto, nunca índice), nome,
## transformação (posição em m e rotação em rad, SI), material e massa (1.2), ligação (2.1-3) e dados salváveis
## (`dados`, `validar`, `carregar`).
## Peça nova (cilindro, engrenagem...) herda desta, define `tipo` no `_init` e sobrescreve
## `dados`, `validar` e `_aplicar` chamando `super` primeiro. Unidades da tela ficam fora daqui.

const LIMITE_POSICAO: float = 10000.0 # m (só para recusar lixo, como 1e30)
const LIMITE_ROTACAO: float = 1000.0 # rad
const TAMANHO_MAX_NOME: int = 80
const MASSA_MIN: float = 0.0001 # kg (0,1 g)
const MASSA_MAX: float = 1.0e6 # kg (1.000 t)
## Casas decimais de posição (m) e rotação (rad) no que `dados` grava: 0,1 µm. O Godot guarda esses números em 32 bits
## (1,8 vira 1,79999995…); arredondar aqui deixa o arquivo legível e o texto igual ao salvar de novo (ver `arredondar`).
const CASAS_GRAVADAS: int = 7
const META_BASE_SIM: StringName = &"base_sim" # transformação original de cada filho (guardada ao girar pela 1ª vez)

## Número único na lista (0 = ainda não está numa `ListaPecas`).
var id: int = 0
## Nome do tipo, igual ao que vai no arquivo salvo (ex.: "cilindro"). Definido pela classe filha.
var tipo: String = ""
## Nome que o usuário vê e edita. Vazio = a lista põe um padrão ao receber a peça.
var nome: String = ""
## Nome do material no catálogo `Materiais` (parte 1.2). Mudar só por `definir_material`.
var material: String = Materiais.PADRAO
## true: a massa é densidade × volume; false: vale `massa_manual`.
var massa_automatica: bool = true
## Massa digitada, em kg (vale quando `massa_automatica` é false).
var massa_manual: float = 1.0
## true: a peça mostra o contorno de destaque (1.3b). Não é salvo. Mudar só por `definir_destacada`.
var destacada: bool = false
## id da peça em que esta está presa (2.1-3); 0 = solta. Mudar por `LigacaoPecas.ligar`, que recusa destino
## inexistente e ciclo.
var preso_a: int = 0
## Ângulo de giro da simulação (2.3-3), rad, em torno do Z da peça. Só desenho: não é salvo nem entra no desfazer ou
## no autosave. Mudar só por `definir_angulo_sim`.
var angulo_sim: float = 0.0


## Volume em m³. A peça filha sobrescreve; a base não tem forma (0).
func volume() -> float:
	return 0.0


## Massa em kg: automática = densidade do material × volume (kg = kg/m³ × m³); manual = valor digitado.
func massa() -> float:
	if massa_automatica:
		return Materiais.massa_de_volume(material, volume())
	return massa_manual


## Coeficiente de atrito do material (sem unidade).
func atrito() -> float:
	return Materiais.atrito(material)


## Troca o material. Devolve false (e não muda nada) se o nome não está no catálogo.
func definir_material(nome_do_material: String) -> bool:
	if not Materiais.existe(nome_do_material):
		return false
	material = nome_do_material
	_material_mudou()
	return true


## Digitar uma massa liga o modo manual. Devolve false (e não muda nada) se for NaN, infinito ou fora de 0,1 g a 1.000 t.
func definir_massa_manual(kg: float) -> bool:
	if not is_finite(kg) or kg < MASSA_MIN or kg > MASSA_MAX:
		return false
	massa_manual = kg
	massa_automatica = false
	return true


## Liga ou desliga a massa automática. Ao desligar, a massa manual começa igual à massa de agora (sem salto).
func definir_massa_automatica(ligada: bool) -> void:
	if ligada == massa_automatica:
		return
	if not ligada:
		massa_manual = clampf(massa(), MASSA_MIN, MASSA_MAX)
	massa_automatica = ligada


## Gancho: a peça filha atualiza o que depende do material (cor, brilho).
func _material_mudou() -> void:
	pass


## Contorno de destaque (1.3b): liga ou desliga. Não vai para o arquivo salvo e não muda cor nem material da peça.
## Quem manda é a seleção (`principal.gd`, na 1.3b parte 2); a peça só desenha.
func definir_destacada(ligada: bool) -> void:
	if ligada == destacada:
		return
	destacada = ligada
	_destaque_mudou()


## Gancho: a peça filha cria ou remove o desenho do contorno conforme `destacada`.
func _destaque_mudou() -> void:
	pass


## Gira o desenho (os filhos: malha, risco, contorno) de `rad` em torno do Z da peça: filho = R(rad) · posição original.
## Não mexe em `rotation` (que é o giro salvo e editável), em `dados` nem no desfazer. NaN e infinito são recusados.
func definir_angulo_sim(rad: float) -> void:
	if not is_finite(rad) or rad == angulo_sim:
		return
	angulo_sim = rad
	var giro := Basis(Vector3.BACK, rad)
	for filho in get_children():
		var n := filho as Node3D
		if n == null:
			continue
		if not n.has_meta(META_BASE_SIM):
			n.set_meta(META_BASE_SIM, n.transform)
		var base: Transform3D = n.get_meta(META_BASE_SIM)
		n.transform = Transform3D(giro * base.basis, giro * base.origin)


## Transformação da peça no mundo (1.3a). Dentro da cena é `global_transform`; fora dela (nos testes) acumula
## a transformação dos pais Node3D.
func transform_no_mundo() -> Transform3D:
	if is_inside_tree():
		return global_transform
	var t: Transform3D = transform
	var pai: Node = get_parent()
	while pai is Node3D:
		t = (pai as Node3D).transform * t
		pai = pai.get_parent()
	return t


## Centro da peça no mundo, em m (a origem do nó).
func centro_no_mundo() -> Vector3:
	return transform_no_mundo().origin


## Raio, em m, da menor esfera centrada em `centro_no_mundo` que contém a peça: serve para enquadrar (F).
## A peça filha sobrescreve; a base, sem forma, usa 5 cm.
func raio_de_enquadre() -> float:
	return 0.05


## Seleção por raio (1.3a). Distância em m da `origem` do raio até o primeiro ponto da peça que ele toca, andando
## na `direcao` (os dois no mundo; a direção não precisa ter módulo 1). Menos que 0 = não toca. Origem dentro da
## peça: devolve a distância até a saída. A peça filha sobrescreve com a conta da própria forma; a base não tem
## forma e nunca é tocada.
func distancia_do_raio(_origem: Vector3, _direcao: Vector3) -> float:
	return -1.0


func nome_padrao() -> String:
	return tipo.capitalize()


## Dados salváveis (só texto, números e listas: servem direto para JSON). Posição em m, rotação em rad.
func dados() -> Dictionary:
	return {
		"tipo": tipo,
		"id": id,
		"nome": nome,
		"posicao": [arredondar(position.x), arredondar(position.y), arredondar(position.z)],
		"rotacao": [arredondar(rotation.x), arredondar(rotation.y), arredondar(rotation.z)],
		"material": material,
		"massa_automatica": massa_automatica,
		"massa_manual": massa_manual,
		"preso_a": preso_a,
	}


## Confere os dados sem mudar nada. Devolve "" se estão certos, ou a frase do problema.
func validar(d: Dictionary) -> String:
	for chave in ["tipo", "id", "nome", "posicao", "rotacao", "material", "massa_automatica", "massa_manual"]:
		if not d.has(chave):
			return "falta o campo \"%s\"" % chave
	if typeof(d["tipo"]) != TYPE_STRING or String(d["tipo"]) != tipo:
		return "tipo diferente do esperado (\"%s\")" % tipo
	if not e_inteiro(d["id"]) or int(d["id"]) < 1:
		return "id inválido"
	if get_parent() != null and int(d["id"]) != id:
		return "não dá para trocar o id de uma peça que já está na lista"
	if typeof(d["nome"]) != TYPE_STRING or String(d["nome"]).length() > TAMANHO_MAX_NOME:
		return "nome inválido"
	if not e_vetor3(d["posicao"], LIMITE_POSICAO):
		return "posição inválida"
	if not e_vetor3(d["rotacao"], LIMITE_ROTACAO):
		return "rotação inválida"
	if typeof(d["material"]) != TYPE_STRING or not Materiais.existe(String(d["material"])):
		return "material desconhecido"
	if typeof(d["massa_automatica"]) != TYPE_BOOL:
		return "massa_automatica deve ser verdadeiro ou falso"
	if not e_numero(d["massa_manual"]) or float(d["massa_manual"]) < MASSA_MIN or float(d["massa_manual"]) > MASSA_MAX:
		return "massa manual fora de 0,1 g a 1.000 t"
	# `preso_a` é opcional: projeto salvo antes da 2.1-3 não tem o campo (= solta).
	var alvo: Variant = d.get("preso_a", 0)
	if not e_inteiro(alvo) or int(alvo) < 0:
		return "preso_a inválido"
	# Numa lista dá para conferir destino e ciclo; solta (arquivo sendo lido), quem confere é `ListaPecas.carregar`.
	if get_parent() is ListaPecas:
		return LigacaoPecas.problema(get_parent() as ListaPecas, id, int(alvo))
	return ""


## Valida e só então aplica: com dados ruins a peça fica exatamente como estava.
## Devolve "" se deu certo, ou a frase do problema.
func carregar(d: Dictionary) -> String:
	var erro: String = validar(d)
	if erro != "":
		return erro
	_aplicar(d)
	return ""


## Aplica dados já validados (a classe filha sobrescreve, chamando `super` primeiro).
func _aplicar(d: Dictionary) -> void:
	id = int(d["id"])
	nome = String(d["nome"])
	position = vetor3(d["posicao"])
	rotation = vetor3(d["rotacao"])
	material = String(d["material"])
	massa_automatica = bool(d["massa_automatica"])
	massa_manual = float(d["massa_manual"])
	preso_a = int(d.get("preso_a", 0))
	if get_parent() == null:
		name = "peca_%d" % id


## Arredonda para `CASAS_GRAVADAS` casas decimais (a conta é pelo texto, que dá o decimal mais próximo). NaN e infinito
## passam como estão (o erro não pode sumir). Ao reler, o 32 bits do Godot volta ao mesmo número (ou a menos de 0,1 µm),
## e arredondar de novo dá o mesmo valor: salvar, abrir e salvar dá texto idêntico.
static func arredondar(v: float) -> float:
	if not is_finite(v):
		return v
	return float("%.7f" % v) # texto -0.0000000 já volta como 0.0 (sem sinal)


## Número comum (inteiro ou decimal) e finito. Texto, booleano, NaN e infinito não valem.
static func e_numero(v: Variant) -> bool:
	var t: int = typeof(v)
	return (t == TYPE_INT or t == TYPE_FLOAT) and is_finite(float(v))


## Número sem parte decimal (o JSON devolve inteiros como decimais: 3 volta como 3.0).
static func e_inteiro(v: Variant) -> bool:
	return e_numero(v) and float(v) == floorf(float(v)) and absf(float(v)) < 9.0e15


## Lista com 3 números finitos, cada um com módulo até `limite`.
static func e_vetor3(v: Variant, limite: float) -> bool:
	if typeof(v) != TYPE_ARRAY or (v as Array).size() != 3:
		return false
	for item in (v as Array):
		if not e_numero(item) or absf(float(item)) > limite:
			return false
	return true


## Converte uma lista de 3 números (já validada) em Vector3.
static func vetor3(v: Array) -> Vector3:
	return Vector3(float(v[0]), float(v[1]), float(v[2]))
