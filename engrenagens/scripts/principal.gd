extends Node3D
## Cena principal mínima (parte 0.1): só confirma que o projeto abre e desenha em 3D.
## Câmera orbital, grade, relógio e play/pausa vêm nas partes 0.4 e 0.5.


func _ready() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(2.0, 1.5, 3.0)
	add_child(camera)
	camera.look_at(Vector3.ZERO)

	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-50.0, 30.0, 0.0)
	add_child(luz)

	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.85, 0.6, 0.2)
	var caixa := MeshInstance3D.new()
	caixa.mesh = BoxMesh.new()
	caixa.material_override = material
	add_child(caixa)

	var camada := CanvasLayer.new()
	add_child(camada)
	var texto := Label.new()
	texto.text = "Engrenagens: projeto aberto (parte 0.1)"
	texto.position = Vector2(16.0, 16.0)
	camada.add_child(texto)
