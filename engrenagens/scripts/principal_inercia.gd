extends "res://scripts/principal_encaixe.gd"
## Parte 2.2-3: é o script da cena principal. Põe no painel, logo abaixo das medidas, a massa e o J do volante.

var campos_inercia: CamposInercia


func _montar_pecas() -> void:
	super()
	campos_inercia = CamposInercia.new(selecao)
	var corpo: VBoxContainer = painel_propriedades.corpo()
	corpo.add_child(campos_inercia)
	corpo.move_child(campos_inercia, painel_propriedades.campos_cilindro().get_index() + 1)
