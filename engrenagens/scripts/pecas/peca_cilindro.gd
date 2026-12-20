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

## Raio em m (mudar só por `definir_raio`).
var raio: float = 0.15
## Comprimento em m, ao longo de Z (mudar só por `definir_comprimento`).
var comprimento: float = 0.10
## Cor da peça: começa com a do material e muda quando o material muda (ou por `definir_cor`).
var cor: Color = Materiais.cor(Materiais.PADRAO)

var malha: MeshInstance3D
var _material: StandardMaterial3D
var _cilindro: CylinderMesh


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


## Volume em m³ = π × raio² × comprimento.
func volume() -> float:
	return PI * raio * raio * comprimento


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
