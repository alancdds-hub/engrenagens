class_name PecaEngrenagem
extends Peca
## Engrenagem reta externa (parte 3.1-4): disco dentado maciço (sem furo), eixo em Z, centrado na origem.
## Módulo e largura em m, ângulo de pressão em rad. Limites de módulo, dentes e ângulo: `GeometriaEngrenagem`.
## Volume = área do contorno (fórmula do cadarço: A = ½·Σ pᵢ × pᵢ₊₁) × largura.

const TIPO: String = "engrenagem"
const LARGURA_MIN: float = 0.001 # 1 mm (valor adotado)
const LARGURA_MAX: float = 0.2 # 200 mm (valor adotado)
const CONTORNO_FRACAO: float = 0.25 # espessura do destaque, em módulos
## Folga para o arredondamento da conversão de mm para m nos limites.
const _FOLGA: float = 1e-9

## Mudar só pelos `definir_*`, que refazem a malha.
var modulo: float = 0.005
var dentes: int = 20
var largura: float = 0.02
var angulo_pressao: float = GeometriaEngrenagem.ANGULO_PADRAO

var malha: MeshInstance3D
## Só existe enquanto `destacada` é true.
var contorno: MeshInstance3D
var _material: StandardMaterial3D
var _pontos: PackedVector2Array
var _area: float = 0.0 # m²


func _init() -> void:
	tipo = TIPO
	_material = StandardMaterial3D.new()
	malha = MeshInstance3D.new()
	malha.material_override = _material
	add_child(malha)
	_material_mudou()
	_refazer()


func volume() -> float:
	return _area * largura


## Raio da cabeça dos dentes, em m.
func raio_externo() -> float:
	return GeometriaEngrenagem.diametro_externo(modulo, dentes) / 2.0


func raio_de_enquadre() -> float:
	return Vector2(raio_externo(), largura * 0.5).length()


static func largura_valida(v: float) -> bool:
	return is_finite(v) and v >= LARGURA_MIN - _FOLGA and v <= LARGURA_MAX + _FOLGA


## Os `definir_*` devolvem false (e não mudam nada) se o valor for inválido.
func definir_modulo(v: float) -> bool:
	if not GeometriaEngrenagem.modulo_valido(v):
		return false
	modulo = v
	_refazer()
	return true


func definir_dentes(v: int) -> bool:
	if not GeometriaEngrenagem.dentes_validos(v):
		return false
	dentes = v
	_refazer()
	return true


func definir_largura(v: float) -> bool:
	if not largura_valida(v):
		return false
	largura = v
	_refazer()
	return true


func definir_angulo_pressao(v: float) -> bool:
	if not GeometriaEngrenagem.angulo_valido(v):
		return false
	angulo_pressao = v
	_refazer()
	return true


## Raio × prisma do contorno dentado: o vão entre dois dentes não é clicável. Conta nas coordenadas da peça,
## já desfeito o giro da simulação. Faces: planos z = ±largura/2. Flancos: o + t·d = a + s·e, com 0 ≤ s ≤ 1,
## t = (w × e)/(d × e) e s = (w × d)/(d × e), onde e = b − a e w = a − o.
func distancia_do_raio(origem: Vector3, direcao: Vector3) -> float:
	if not origem.is_finite() or not direcao.is_finite() or direcao.length() < 1.0e-12:
		return -1.0
	var inversa: Transform3D = transform_no_mundo().affine_inverse()
	var giro := Basis(Vector3.BACK, -angulo_sim)
	var o: Vector3 = giro * (inversa * origem)
	var d: Vector3 = giro * (inversa.basis * direcao.normalized())
	# Descarte rápido pelo cilindro que envolve os dentes.
	if PecaCilindro.distancia_raio_cilindro(o, d, raio_externo(), largura) < 0.0:
		return -1.0
	var meio: float = largura * 0.5
	var o2 := Vector2(o.x, o.y)
	var d2 := Vector2(d.x, d.y)
	var melhor: float = INF
	if absf(d.z) > 1.0e-12:
		for face: float in [-meio, meio]:
			var t: float = (face - o.z) / d.z
			if t >= 0.0 and t < melhor and _dentro(o2 + d2 * t):
				melhor = t
	for i in _pontos.size():
		var a: Vector2 = _pontos[i]
		var e: Vector2 = _pontos[(i + 1) % _pontos.size()] - a
		var den: float = d2.cross(e)
		if absf(den) < 1.0e-12:
			continue
		var w: Vector2 = a - o2
		var t: float = w.cross(e) / den
		var s: float = w.cross(d2) / den
		if t >= 0.0 and t < melhor and s >= 0.0 and s <= 1.0 and absf(o.z + t * d.z) <= meio:
			melhor = t
	return melhor if melhor < INF else -1.0


## Regra par-ímpar (a `is_point_in_polygon` do Godot erra em contorno de milímetros).
func _dentro(q: Vector2) -> bool:
	var dentro := false
	for i in _pontos.size():
		var a: Vector2 = _pontos[i]
		var b: Vector2 = _pontos[(i + 1) % _pontos.size()]
		if (a.y > q.y) != (b.y > q.y) and q.x < a.x + (q.y - a.y) * (b.x - a.x) / (b.y - a.y):
			dentro = not dentro
	return dentro


func _refazer() -> void:
	_pontos = PerfilEngrenagem.pontos(modulo, dentes, angulo_pressao)
	_area = 0.0
	for i in _pontos.size():
		_area += _pontos[i].cross(_pontos[(i + 1) % _pontos.size()]) * 0.5
	malha.mesh = MalhaEngrenagem.extrudar(_pontos, largura)
	if contorno != null:
		contorno.mesh = _malha_contorno()


## Casco do destaque: o contorno afastado para fora (pela bissetriz das normais) e extrudado.
func _malha_contorno() -> ArrayMesh:
	var esp: float = CONTORNO_FRACAO * modulo
	var n: int = _pontos.size()
	var fora := PackedVector2Array()
	for i in n:
		var antes: Vector2 = (_pontos[i] - _pontos[(i + n - 1) % n]).normalized()
		var depois: Vector2 = (_pontos[(i + 1) % n] - _pontos[i]).normalized()
		var normal := Vector2(depois.y, -depois.x)
		var bissetriz: Vector2 = (Vector2(antes.y, -antes.x) + normal).normalized()
		fora.append(_pontos[i] + bissetriz * (esp / maxf(bissetriz.dot(normal), 0.5)))
	return MalhaEngrenagem.extrudar(fora, largura + 2.0 * esp)


func _destaque_mudou() -> void:
	if destacada and contorno == null:
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_FRONT
		mat.albedo_color = PecaCilindro.COR_DESTAQUE
		contorno = MeshInstance3D.new()
		contorno.mesh = _malha_contorno()
		contorno.material_override = mat
		contorno.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Criado com a peça já girada pela simulação: nasce no mesmo ângulo dos dentes.
		contorno.set_meta(META_BASE_SIM, Transform3D.IDENTITY)
		contorno.transform = Transform3D(Basis(Vector3.BACK, angulo_sim), Vector3.ZERO)
		add_child(contorno)
	elif not destacada and contorno != null:
		remove_child(contorno)
		contorno.free()
		contorno = null


func _material_mudou() -> void:
	_material.albedo_color = Materiais.cor(material)
	_material.roughness = 1.0 - Materiais.brilho(material)


func dados() -> Dictionary:
	var d: Dictionary = super()
	d["modulo"] = modulo
	d["dentes"] = dentes
	d["largura"] = largura
	d["angulo_pressao"] = angulo_pressao
	return d


func validar(d: Dictionary) -> String:
	var erro: String = super(d)
	if erro != "":
		return erro
	for chave: String in ["modulo", "dentes", "largura", "angulo_pressao"]:
		if not d.has(chave):
			return "falta o campo \"%s\"" % chave
	if not e_numero(d["modulo"]) or not GeometriaEngrenagem.modulo_valido(float(d["modulo"])):
		return "módulo fora de 0,5 a 20 mm"
	if not e_inteiro(d["dentes"]) or not GeometriaEngrenagem.dentes_validos(int(d["dentes"])):
		return "número de dentes fora de 6 a 200"
	if not e_numero(d["largura"]) or not largura_valida(float(d["largura"])):
		return "largura fora de 1 a 200 mm"
	if not e_numero(d["angulo_pressao"]) or not GeometriaEngrenagem.angulo_valido(float(d["angulo_pressao"])):
		return "ângulo de pressão fora de 14,5° a 25°"
	return ""


func _aplicar(d: Dictionary) -> void:
	super._aplicar(d)
	modulo = float(d["modulo"])
	dentes = int(d["dentes"])
	largura = float(d["largura"])
	angulo_pressao = float(d["angulo_pressao"])
	_material_mudou()
	_refazer()
