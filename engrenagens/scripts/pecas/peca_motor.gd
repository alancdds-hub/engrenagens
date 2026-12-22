class_name PecaMotor
extends Peca
## Motor (parte 2.4-1): carcaça cilíndrica de eixo em Z sobre um pé, com a ponta de saída na face +Z. Um eixo ou um
## volante prende na saída (`EncaixeMotor`). Medidas fixas em m; a origem do nó é o centro da carcaça.
## `velocidade_alvo`, `torque_maximo` e `ligado` são dados; quem gira a peça da saída é a `SimRotacao` (2.4-3).

const TIPO: String = "motor"
const RAIO: float = 0.06 # carcaça
const COMPRIMENTO: float = 0.16 # carcaça
const RAIO_PONTA: float = 0.0125 # ponta de 25 mm, como o eixo novo
const COMPRIMENTO_PONTA: float = 0.05
const PE: Vector3 = Vector3(0.12, 0.02, 0.12)
const CENTRO_PE: Vector3 = Vector3(0.0, -0.06, 0.0)
const Z_SAIDA: float = (COMPRIMENTO + COMPRIMENTO_PONTA) * 0.5 # meio da ponta: o ponto de encaixe
const MEIAS: Vector3 = Vector3(0.06, 0.07, COMPRIMENTO * 0.5 + COMPRIMENTO_PONTA) # para a peça nascer sobre o piso
const SEGMENTOS: int = 48
const CONTORNO: float = 0.004 # m
const COR_PONTA: Color = Color(0.82, 0.84, 0.88)

const VELOCIDADE_MIN: float = 1.0 * Unidades.RPM # rad/s (a curva da 2.4-2 divide por ω₀)
const VELOCIDADE_MAX: float = 20000.0 * Unidades.RPM
const TORQUE_LIMITE: float = 100000.0 # N·m
## Motor novo: 1.750 rpm (4 polos em 60 Hz) e 4 N·m (cerca de 1 cv nessa rotação).
const VELOCIDADE_INICIAL: float = 1750.0 * Unidades.RPM
const TORQUE_INICIAL: float = 4.0

var velocidade_alvo: float = VELOCIDADE_INICIAL # ω₀, rad/s: a rotação sem carga
var torque_maximo: float = TORQUE_INICIAL # τmáx, N·m: o torque parado
var ligado: bool = true # desligado não empurra nem freia

var malha: MeshInstance3D # a carcaça
## Só existe enquanto `destacada` é true.
var contorno: Node3D
var _material: StandardMaterial3D


func _init() -> void:
	tipo = TIPO
	_material = StandardMaterial3D.new()
	var metal := StandardMaterial3D.new()
	metal.albedo_color = COR_PONTA
	metal.roughness = 0.35
	malha = _cilindro(self, RAIO, COMPRIMENTO, 0.0, _material)
	var pe := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = PE
	pe.mesh = caixa
	pe.material_override = _material
	pe.position = CENTRO_PE
	add_child(pe)
	_cilindro(self, RAIO_PONTA, COMPRIMENTO_PONTA, Z_SAIDA, metal)
	_material_mudou()


## Volume em m³: carcaça + ponta + pé.
func volume() -> float:
	return PI * (RAIO * RAIO * COMPRIMENTO + RAIO_PONTA * RAIO_PONTA * COMPRIMENTO_PONTA) + PE.x * PE.y * PE.z


func raio_de_enquadre() -> float:
	return MEIAS.length()


## Raio × carcaça, ponta e pé: a menor distância das três.
func distancia_do_raio(origem: Vector3, direcao: Vector3) -> float:
	if not origem.is_finite() or not direcao.is_finite() or direcao.length() < 1.0e-12:
		return -1.0
	var inversa: Transform3D = transform_no_mundo().affine_inverse()
	var o: Vector3 = inversa * origem
	var d: Vector3 = inversa.basis * direcao.normalized()
	var achados: Array[float] = [
		PecaCilindro.distancia_raio_cilindro(o, d, RAIO, COMPRIMENTO),
		PecaCilindro.distancia_raio_cilindro(o - Vector3(0.0, 0.0, Z_SAIDA), d, RAIO_PONTA, COMPRIMENTO_PONTA),
	]
	var no_pe: Variant = AABB(CENTRO_PE - PE * 0.5, PE).intersects_ray(o, d)
	if no_pe != null:
		achados.append(o.distance_to(no_pe))
	var melhor: float = -1.0
	for t: float in achados:
		if t >= 0.0 and (melhor < 0.0 or t < melhor):
			melhor = t
	return melhor


static func velocidade_valida(v: float) -> bool:
	return is_finite(v) and v >= VELOCIDADE_MIN - 1.0e-6 and v <= VELOCIDADE_MAX + 1.0e-6


static func torque_valido(v: float) -> bool:
	return is_finite(v) and v >= 0.0 and v <= TORQUE_LIMITE


## Em rad/s. Devolve false (e não muda nada) fora de 1 a 20.000 rpm.
func definir_velocidade_alvo(v: float) -> bool:
	if not velocidade_valida(v):
		return false
	velocidade_alvo = v
	return true


## Em N·m. Devolve false (e não muda nada) se for NaN, infinito, negativo ou passar de `TORQUE_LIMITE`.
func definir_torque_maximo(v: float) -> bool:
	if not torque_valido(v):
		return false
	torque_maximo = v
	return true


func dados() -> Dictionary:
	var d: Dictionary = super()
	d["velocidade_alvo"] = velocidade_alvo
	d["torque_maximo"] = torque_maximo
	d["ligado"] = ligado
	return d


func validar(d: Dictionary) -> String:
	var erro: String = super(d)
	if erro != "":
		return erro
	for chave: String in ["velocidade_alvo", "torque_maximo"]:
		if not d.has(chave):
			return "falta o campo \"%s\"" % chave
	if not e_numero(d["velocidade_alvo"]) or not velocidade_valida(float(d["velocidade_alvo"])):
		return "rotação do motor fora de 1 a 20.000 rpm"
	if not e_numero(d["torque_maximo"]) or not torque_valido(float(d["torque_maximo"])):
		return "torque do motor fora de 0 a 100.000 N·m"
	# `ligado` é opcional: projeto salvo antes da 2.4-3 não tem o campo (= ligado).
	if typeof(d.get("ligado", true)) != TYPE_BOOL:
		return "\"ligado\" do motor inválido"
	return ""


func _aplicar(d: Dictionary) -> void:
	super._aplicar(d)
	velocidade_alvo = float(d["velocidade_alvo"])
	torque_maximo = float(d["torque_maximo"])
	ligado = d.get("ligado", true)
	_material_mudou()


func _material_mudou() -> void:
	_material.albedo_color = Materiais.cor(material)
	_material.roughness = 1.0 - Materiais.brilho(material)


func _destaque_mudou() -> void:
	if destacada and contorno == null:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_FRONT
		mat.albedo_color = PecaCilindro.COR_DESTAQUE
		contorno = Node3D.new()
		add_child(contorno)
		_cilindro(contorno, RAIO + CONTORNO, COMPRIMENTO + 2.0 * CONTORNO, 0.0, mat)
		_cilindro(contorno, RAIO_PONTA + CONTORNO, COMPRIMENTO_PONTA + 2.0 * CONTORNO, Z_SAIDA, mat)
		var pe := MeshInstance3D.new()
		var caixa := BoxMesh.new()
		caixa.size = PE + Vector3.ONE * CONTORNO * 2.0
		pe.mesh = caixa
		pe.material_override = mat
		pe.position = CENTRO_PE
		contorno.add_child(pe)
	elif not destacada and contorno != null:
		remove_child(contorno)
		contorno.free()
		contorno = null


## Cilindro deitado no eixo Z, com o centro em `z`.
static func _cilindro(pai: Node, raio: float, comprimento: float, z: float, mat: Material) -> MeshInstance3D:
	var forma := CylinderMesh.new()
	forma.top_radius = raio
	forma.bottom_radius = raio
	forma.height = comprimento
	forma.radial_segments = SEGMENTOS
	forma.rings = 1
	var m := MeshInstance3D.new()
	m.mesh = forma
	m.material_override = mat
	m.rotation_degrees = Vector3(90.0, 0.0, 0.0)
	m.position.z = z
	pai.add_child(m)
	return m
