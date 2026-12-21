class_name PecaMancal
extends Peca
## Mancal (parte 2.1-4): suporte fixo, um bloco quadrado com um furo ao longo de Z onde entra o eixo (`EncaixeMancal`).
## Medidas fixas em m; a origem do nó é o centro do furo. Cor, brilho e massa vêm do material.

const TIPO: String = "mancal"
const TAMANHO: Vector3 = Vector3(0.08, 0.08, 0.04) # largura, altura, espessura (Z)
const RAIO_FURO: float = 0.0125 # furo de 25 mm, o do eixo novo
const SEGMENTOS: int = 48 # múltiplo de 8: os cantos do quadrado caem num vértice
const CONTORNO: float = 0.004 # m
const ATRITO_MAX: float = 1000.0 # N·m·s/rad e N·m (só para recusar lixo)

## Atrito do mancal (parte 2.1-5): só dado, ainda sem efeito (a simulação é da 2.3). 0 = mancal ideal.
## Torque contrário previsto: viscoso × ω (rad/s) + seco.
var atrito_viscoso: float = 0.0 # N·m·s/rad
var atrito_seco: float = 0.0 # N·m

var malha: MeshInstance3D
## Só existe enquanto `destacada` é true.
var contorno: MeshInstance3D
var _material: StandardMaterial3D


func _init() -> void:
	tipo = TIPO
	_material = StandardMaterial3D.new()
	malha = MeshInstance3D.new()
	malha.mesh = _criar_malha()
	malha.material_override = _material
	add_child(malha)
	_material_mudou()


## Volume em m³ = (largura × altura − π × raio do furo²) × espessura.
func volume() -> float:
	return (TAMANHO.x * TAMANHO.y - PI * RAIO_FURO * RAIO_FURO) * TAMANHO.z


func raio_de_enquadre() -> float:
	return TAMANHO.length() * 0.5


## Raio × caixa do mancal (o furo conta como parte da peça, para o clique): método das três faixas.
func distancia_do_raio(origem: Vector3, direcao: Vector3) -> float:
	if not origem.is_finite() or not direcao.is_finite() or direcao.length() < 1.0e-12:
		return -1.0
	var inversa: Transform3D = transform_no_mundo().affine_inverse()
	var o: Vector3 = inversa * origem
	var d: Vector3 = inversa.basis * direcao.normalized()
	var entra: float = -INF
	var sai: float = INF
	for i in 3:
		var meio: float = TAMANHO[i] * 0.5
		if absf(d[i]) < 1.0e-12:
			if absf(o[i]) > meio:
				return -1.0
			continue
		var a: float = (-meio - o[i]) / d[i]
		var b: float = (meio - o[i]) / d[i]
		entra = maxf(entra, minf(a, b))
		sai = minf(sai, maxf(a, b))
	if entra > sai or sai < 0.0:
		return -1.0
	return entra if entra >= 0.0 else sai


static func atrito_valido(v: float) -> bool:
	return is_finite(v) and v >= 0.0 and v <= ATRITO_MAX


## Devolve false (e não muda nada) se for NaN, infinito, negativo ou passar de `ATRITO_MAX`.
func definir_atrito_viscoso(v: float) -> bool:
	if not atrito_valido(v):
		return false
	atrito_viscoso = v
	return true


func definir_atrito_seco(v: float) -> bool:
	if not atrito_valido(v):
		return false
	atrito_seco = v
	return true


func dados() -> Dictionary:
	var d: Dictionary = super()
	d["atrito_viscoso"] = atrito_viscoso
	d["atrito_seco"] = atrito_seco
	return d


func validar(d: Dictionary) -> String:
	var erro: String = super(d)
	if erro != "":
		return erro
	# Opcionais: projeto salvo antes da 2.1-5 não tem os campos (= 0).
	for chave: String in ["atrito_viscoso", "atrito_seco"]:
		var v: Variant = d.get(chave, 0.0)
		if not e_numero(v) or not atrito_valido(float(v)):
			return "%s fora de 0 a 1.000" % chave.replace("_", " ")
	return ""


func _material_mudou() -> void:
	_material.albedo_color = Materiais.cor(material)
	_material.roughness = 1.0 - Materiais.brilho(material)


func _aplicar(d: Dictionary) -> void:
	super._aplicar(d)
	atrito_viscoso = float(d.get("atrito_viscoso", 0.0))
	atrito_seco = float(d.get("atrito_seco", 0.0))
	_material_mudou()


func _destaque_mudou() -> void:
	if destacada and contorno == null:
		var caixa := BoxMesh.new()
		caixa.size = TAMANHO + Vector3.ONE * CONTORNO * 2.0
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_FRONT
		mat.albedo_color = PecaCilindro.COR_DESTAQUE
		contorno = MeshInstance3D.new()
		contorno.mesh = caixa
		contorno.material_override = mat
		contorno.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(contorno)
	elif not destacada and contorno != null:
		remove_child(contorno)
		contorno.free()
		contorno = null


## Frente, fundo, parede do furo e lados de fora.
static func _criar_malha() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := Vector3(0.0, 0.0, TAMANHO.z * 0.5)
	for i in SEGMENTOS:
		var a0: float = TAU * i / SEGMENTOS
		var a1: float = TAU * (i + 1) / SEGMENTOS
		var d0 := Vector3(cos(a0), sin(a0), 0.0)
		var d1 := Vector3(cos(a1), sin(a1), 0.0)
		var i0: Vector3 = d0 * RAIO_FURO
		var i1: Vector3 = d1 * RAIO_FURO
		var f0: Vector3 = _na_borda(d0)
		var f1: Vector3 = _na_borda(d1)
		_quadra(st, [i0 + z, f0 + z, f1 + z, i1 + z], [Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
		_quadra(st, [i0 - z, f0 - z, f1 - z, i1 - z], [Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD, Vector3.FORWARD])
		_quadra(st, [i0 - z, i0 + z, i1 + z, i1 - z], [-d0, -d0, -d1, -d1])
		# O lado do quadrado em que este trecho está: o eixo maior do meio do trecho.
		var m: Vector3 = d0 + d1
		var n := Vector3(signf(m.x), 0.0, 0.0) if absf(m.x) > absf(m.y) else Vector3(0.0, signf(m.y), 0.0)
		_quadra(st, [f0 - z, f0 + z, f1 + z, f1 - z], [n, n, n, n])
	return st.commit()


## Ponto da borda do quadrado na direção `d` (no plano XY).
static func _na_borda(d: Vector3) -> Vector3:
	return d / maxf(absf(d.x) / (TAMANHO.x * 0.5), absf(d.y) / (TAMANHO.y * 0.5))


## Dois triângulos. No Godot a frente é a face em ordem horária: o produto vetorial aponta contra a normal.
static func _quadra(st: SurfaceTool, v: Array, n: Array) -> void:
	for tri: Array in [[0, 1, 2], [0, 2, 3]]:
		var a: Vector3 = v[tri[0]]
		var b: Vector3 = v[tri[1]]
		var c: Vector3 = v[tri[2]]
		var soma: Vector3 = n[tri[0]] + n[tri[1]] + n[tri[2]]
		var ordem: Array = tri if (b - a).cross(c - a).dot(soma) < 0.0 else [tri[0], tri[2], tri[1]]
		for k: int in ordem:
			st.set_normal(n[k])
			st.add_vertex(v[k])
