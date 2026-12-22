class_name PecaVolante
extends PecaGiratoria
## Volante (parte 2.2-1): disco de eixo em Z, com um risco vermelho de referência que mostra o giro.
## O `raio` é o do disco e o `comprimento` é a espessura. Medidas, volume, massa, seleção e dados salvos vêm de
## `PecaCilindro`. O risco é só desenho (nas duas faces e na borda, a 45° do X da peça,
## para as setas da seleção não o cobrirem): não é salvo nem conta na massa.

const TIPO_VOLANTE: String = "volante" # o nome `TIPO` já é da classe mãe
## Medidas de um volante novo, em m: 30 cm de diâmetro e 3 cm de espessura.
const RAIO_INICIAL: float = 0.15
const ESPESSURA_INICIAL: float = 0.03
const COR_RISCO: Color = Color(0.88, 0.10, 0.10)
const RISCO_INICIO: float = 0.15 # fração do raio onde o risco começa nas faces
const RISCO_LARGURA: float = 0.10 # fração do raio
const RELEVO_MIN: float = 0.0005 # m
const RELEVO_MAX: float = 0.005 # m
const ANGULO_RISCO: float = PI / 4.0 # rad, a partir do X da peça, em torno de Z

## [face +Z, face −Z, borda], filhas de um nó girado de `ANGULO_RISCO`.
var risco: Array[MeshInstance3D] = []


func _init() -> void:
	super()
	tipo = TIPO_VOLANTE
	raio = RAIO_INICIAL
	comprimento = ESPESSURA_INICIAL
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED # o risco aparece igual de qualquer lado da luz
	mat.albedo_color = COR_RISCO
	var marca := Node3D.new()
	marca.rotation.z = ANGULO_RISCO
	add_child(marca)
	for i in 3:
		var parte := MeshInstance3D.new()
		parte.mesh = BoxMesh.new()
		parte.material_override = mat
		marca.add_child(parte)
		risco.append(parte)
	_atualizar_visual()


## Quanto o risco sai da superfície, em m: 1% do raio, de 0,5 mm a 5 mm.
func relevo_do_risco() -> float:
	return clampf(raio * 0.01, RELEVO_MIN, RELEVO_MAX)


func _atualizar_visual() -> void:
	super()
	if risco.size() < 3: # a classe mãe chama isto antes de o risco existir
		return
	var h: float = relevo_do_risco()
	var largura: float = raio * RISCO_LARGURA
	for i in 2:
		var lado: float = 1.0 if i == 0 else -1.0
		(risco[i].mesh as BoxMesh).size = Vector3(raio * (1.0 - RISCO_INICIO), largura, h)
		risco[i].position = Vector3(raio * (1.0 + RISCO_INICIO) * 0.5, 0.0, lado * (comprimento + h) * 0.5)
	# A borda é facetada: a faixa começa um pouco para dentro para não deixar fresta.
	var dentro: float = raio * 0.005
	(risco[2].mesh as BoxMesh).size = Vector3(h + dentro, largura, comprimento + 2.0 * h)
	risco[2].position = Vector3(raio + (h - dentro) * 0.5, 0.0, 0.0)
