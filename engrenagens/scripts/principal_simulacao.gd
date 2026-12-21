extends "res://scripts/principal_inercia.gd"
## Parte 2.3-3: é o script da cena principal. Liga o giro da simulação (`SimRotacao`) ao relógio e às peças.

var simulacao: SimRotacao


func _montar_pecas() -> void:
	super()
	simulacao = SimRotacao.new(pecas, relogio)
