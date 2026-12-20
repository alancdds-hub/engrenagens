class_name PecaCilindro
extends Peca
## Peça de teste da parte 1.1: cilindro com o eixo ao longo de Z (o eixo das peças de transmissão da fase A).
## Raio e comprimento em m. Só serve para provar a peça base e a lista; some ou vira outra coisa depois.

const TIPO: String = "cilindro"
const RAIO_MIN: float = 0.001 # 1 mm
const RAIO_MAX: float = 10.0 # 10 m
const COMPRIMENTO_MIN: float = 0.001
const COMPRIMENTO_MAX: float = 10.0
const SEGMENTOS: int = 48
## Contorno de destaque (1.3b): casco invertido um pouco maior que a peça, só a face de trás, sem luz.
const COR_DESTAQUE: Color = Color(1.0, 0.85, 0.1)
const CONTORNO_FRACAO: float = 0.10 # da menor medida (raio ou meio comprimento)
const CONTORNO_MIN: float = 0.002 # m
const CONTORNO_MAX: float = 0.02 # m

## Raio em m (mudar só por `definir_raio`).
var raio: float = 0.15
## Comprimento em m, ao longo de Z (mudar só por `definir_comprimento`).
var comprimento: float = 0.10
## Cor da peça: começa com a do material e muda quando o material muda (ou por `definir_cor`).
var cor: Color = Materiais.cor(Materiais.PADRAO)

var malha: MeshInstance3D
## Malha do contorno: só existe enquanto `destacada` é true (null nas outras horas).
var contorno: MeshInstance3D
var _material: StandardMaterial3D
var _cilindro: CylinderMesh
var _cilindro_contorno: CylinderMesh


func _init() -> void:
	tipo = TIPO
	_cilindro = CylinderMesh.new()
	_cilindro.radial_segments = SEGMENTOS
	_cilindro.rings = 1
	_material = StandardMaterial3D.new()
	malha = MeshInstance3D.new()
	malha.mesh = _cilindro
	malha.material_override = _material
	malha.rotation_degrees = Vector3(90.0, 0.0, 0.0) # o cilindro do Godot fica em Y: deita para o eixo ser Z
	add_child(malha)
	_atualizar_visual()


## Espessura do contorno em m: 10% da menor medida (raio ou meio comprimento), de 2 mm a 2 cm.
func espessura_do_contorno() -> float:
	return clampf(CONTORNO_FRACAO * minf(raio, comprimento * 0.5), CONTORNO_MIN, CONTORNO_MAX)


## Volume em m³ = π × raio² × comprimento.
func volume() -> float:
	return PI * raio * raio * comprimento


## Raio da esfera que envolve o cilindro = √(raio² + (comprimento / 2)²).
func raio_de_enquadre() -> float:
	var meio: float = comprimento * 0.5
	return sqrt(raio * raio + meio * meio)


## Raio × cilindro da peça (conta em `distancia_raio_cilindro`, feita nas coordenadas da própria peça).
func distancia_do_raio(origem: Vector3, direcao: Vector3) -> float:
	if not origem.is_finite() or not direcao.is_finite() or direcao.length() < 1.0e-12:
		return -1.0
	var inversa: Transform3D = transform_no_mundo().affine_inverse()
	return distancia_raio_cilindro(inversa * origem, inversa.basis * direcao.normalized(), raio, comprimento)


## Raio × cilindro de eixo em Z, centrado na origem, de raio `r` e comprimento `c`: o menor t >= 0 tal que
## `o + t * d` está na superfície (lateral ou tampas); -1 se não toca. `d` não precisa ter módulo 1 (t anda na
## mesma escala de d). Origem dentro: devolve a saída.
## Lateral: (ox + t dx)² + (oy + t dy)² = r², isto é, a t² + b t + k = 0 com a = dx² + dy², b = 2 (ox dx + oy dy),
## k = ox² + oy² − r²; vale se |oz + t dz| <= c/2. Tampas: planos z = ±c/2, t = (±c/2 − oz) / dz, com x² + y² <= r².
static func distancia_raio_cilindro(o: Vector3, d: Vector3, r: float, c: float) -> float:
	var meio: float = c * 0.5
	var melhor: float = INF
	var a: float = d.x * d.x + d.y * d.y
	if a > 1.0e-12:
		var b: float = 2.0 * (o.x * d.x + o.y * d.y)
		var k: float = o.x * o.x + o.y * o.y - r * r
		var delta: float = b * b - 4.0 * a * k
		if delta >= 0.0:
			var raiz: float = sqrt(delta)
			for t_lateral: float in [(-b - raiz) / (2.0 * a), (-b + raiz) / (2.0 * a)]:
				if t_lateral >= 0.0 and t_lateral < melhor and absf(o.z + t_lateral * d.z) <= meio:
					melhor = t_lateral
	if absf(d.z) > 1.0e-12:
		for z_tampa: float in [-meio, meio]:
			var t_tampa: float = (z_tampa - o.z) / d.z
			if t_tampa >= 0.0 and t_tampa < melhor:
				var x: float = o.x + t_tampa * d.x
				var y: float = o.y + t_tampa * d.y
				if x * x + y * y <= r * r:
					melhor = t_tampa
	return melhor if melhor < INF else -1.0


## Devolve false (e não muda nada) se o valor for inválido ou fora de 1 mm a 10 m.
func definir_raio(valor_m: float) -> bool:
	if not is_finite(valor_m) or valor_m < RAIO_MIN or valor_m > RAIO_MAX:
		return false
	raio = valor_m
	_atualizar_visual()
	return true


func definir_comprimento(valor_m: float) -> bool:
	if not is_finite(valor_m) or valor_m < COMPRIMENTO_MIN or valor_m > COMPRIMENTO_MAX:
		return false
	comprimento = valor_m
	_atualizar_visual()
	return true


func definir_cor(nova: Color) -> void:
	cor = nova
	_atualizar_visual()


func _destaque_mudou() -> void:
	if destacada and contorno == null:
		_cilindro_contorno = CylinderMesh.new()
		_cilindro_contorno.radial_segments = SEGMENTOS
		_cilindro_contorno.rings = 1
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED # sem luz: a cor do contorno não muda com a cena
		mat.cull_mode = BaseMaterial3D.CULL_FRONT # só a face de trás: o miolo é coberto pela própria peça
		mat.albedo_color = COR_DESTAQUE
		contorno = MeshInstance3D.new()
		contorno.mesh = _cilindro_contorno
		contorno.material_override = mat
		contorno.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		contorno.rotation_degrees = Vector3(90.0, 0.0, 0.0) # igual à malha: eixo em Z
		add_child(contorno)
	elif not destacada and contorno != null:
		remove_child(contorno)
		contorno.free()
		contorno = null
		_cilindro_contorno = null
	_atualizar_visual()


func _material_mudou() -> void:
	cor = Materiais.cor(material)
	_atualizar_visual()


func dados() -> Dictionary:
	var d: Dictionary = super.dados()
	d["raio"] = raio
	d["comprimento"] = comprimento
	d["cor"] = cor.to_html(false)
	return d


func validar(d: Dictionary) -> String:
	var erro: String = super.validar(d)
	if erro != "":
		return erro
	for chave in ["raio", "comprimento", "cor"]:
		if not d.has(chave):
			return "falta o campo \"%s\"" % chave
	if not Peca.e_numero(d["raio"]) or float(d["raio"]) < RAIO_MIN or float(d["raio"]) > RAIO_MAX:
		return "raio fora de 1 mm a 10 m"
	if not Peca.e_numero(d["comprimento"]) or float(d["comprimento"]) < COMPRIMENTO_MIN or float(d["comprimento"]) > COMPRIMENTO_MAX:
		return "comprimento fora de 1 mm a 10 m"
	if typeof(d["cor"]) != TYPE_STRING or not Color.html_is_valid(String(d["cor"])):
		return "cor inválida"
	return ""


func _aplicar(d: Dictionary) -> void:
	super._aplicar(d)
	raio = float(d["raio"])
	comprimento = float(d["comprimento"])
	cor = Color.html(String(d["cor"]))
	_atualizar_visual()


func _atualizar_visual() -> void:
	_cilindro.top_radius = raio
	_cilindro.bottom_radius = raio
	_cilindro.height = comprimento
	_material.albedo_color = cor
	_material.roughness = 1.0 - Materiais.brilho(material) # brilho 0 a 1 do material
	if contorno != null: # o contorno segue as medidas da peça
		var e: float = espessura_do_contorno()
		_cilindro_contorno.top_radius = raio + e
		_cilindro_contorno.bottom_radius = raio + e
		_cilindro_contorno.height = comprimento + 2.0 * e
