extends Node3D
## Cena base (parte 0.4): câmera orbital, piso com grade de 1 m, luz com sombras leves e um cubo de 1 m
## como escala. Tudo montado por código. O relógio de simulação e o play/pausa vêm na parte 0.5.

const COR_FUNDO: Color = Color(0.82, 0.85, 0.89)
const COR_TEXTO: Color = Color(0.10, 0.12, 0.16)
const TAMANHO_FONTE: int = 20

var _camera: CameraOrbital
var _info: Label


func _ready() -> void:
	_montar_ambiente()
	_montar_luz()
	add_child(PisoGrade.new())
	_montar_cubo_de_escala()
	_montar_camera()
	_montar_interface()
	_atualizar_info()


func _montar_ambiente() -> void:
	var amb := Environment.new()
	amb.background_mode = Environment.BG_COLOR
	amb.background_color = COR_FUNDO
	amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	amb.ambient_light_color = Color(0.85, 0.88, 0.95)
	amb.ambient_light_energy = 0.55
	var no := WorldEnvironment.new()
	no.environment = amb
	add_child(no)


func _montar_luz() -> void:
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-55.0, -60.0, 0.0) # a sombra cai para a direita da vista inicial
	luz.light_energy = 0.55
	luz.shadow_enabled = true
	luz.shadow_blur = 1.0
	luz.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	luz.directional_shadow_max_distance = 40.0 # sombra mais nítida perto da câmera
	add_child(luz)


## Cubo de 1 m de lado ocupando uma célula da grade: dá a noção de escala.
func _montar_cubo_de_escala() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.85, 0.6, 0.2)
	material.roughness = 0.7
	var cubo := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(1.0, 1.0, 1.0)
	cubo.mesh = caixa
	cubo.material_override = material
	cubo.position = Vector3(0.5, 0.5, 0.5)
	add_child(cubo)


func _montar_camera() -> void:
	_camera = CameraOrbital.new()
	_camera.foco_centro = Vector3(0.5, 0.5, 0.5)
	_camera.foco_raio = 0.87 # metade da diagonal do cubo de 1 m
	add_child(_camera)
	_camera.mudou.connect(_atualizar_info)


func _montar_interface() -> void:
	var camada := CanvasLayer.new()
	add_child(camada)
	_info = _novo_texto()
	_info.position = Vector2(16.0, 12.0)
	camada.add_child(_info)

	var ajuda := _novo_texto()
	ajuda.text = "Botão direito + arrastar: girar   |   Botão do meio + arrastar: deslocar   |   Roda: zoom   |   F: enquadrar   |   1: frente   3: lado   7: topo"
	ajuda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ajuda.anchor_left = 0.0
	ajuda.anchor_right = 1.0
	ajuda.anchor_top = 1.0
	ajuda.anchor_bottom = 1.0
	ajuda.offset_left = 16.0
	ajuda.offset_right = -16.0
	ajuda.offset_top = -12.0
	ajuda.offset_bottom = -12.0
	ajuda.grow_vertical = Control.GROW_DIRECTION_BEGIN
	camada.add_child(ajuda)


func _novo_texto() -> Label:
	var t := Label.new()
	t.add_theme_font_size_override("font_size", TAMANHO_FONTE)
	t.add_theme_color_override("font_color", COR_TEXTO)
	t.add_theme_color_override("font_outline_color", Color(1.0, 1.0, 1.0, 0.9))
	t.add_theme_constant_override("outline_size", 4)
	return t


func _atualizar_info() -> void:
	var d: float = _camera.distancia
	var dist_txt: String = Unidades.formatar(d, "cm", 0) if d < 1.0 else Unidades.formatar(d, "m", 1)
	_info.text = "Engrenagens (parte 0.4)\nVista: %s\nDistância até o alvo: %s\nGrade: 1 m" % [CameraOrbital.nome_da_vista(_camera.vista), dist_txt]
