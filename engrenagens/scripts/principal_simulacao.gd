extends "res://scripts/principal_inercia.gd"
## Parte 2.3-3: é o script da cena principal. Liga o giro da simulação (`SimRotacao`) ao relógio e às peças.
## Parte 2.4-3: põe no painel, logo abaixo do nome, a caixa “Motor ligado”, com desfazer.

var simulacao: SimRotacao
var campos_motor: CamposMotor


func _montar_pecas() -> void:
	super()
	simulacao = SimRotacao.new(pecas, relogio)
	campos_motor = CamposMotor.new(selecao)
	var corpo: VBoxContainer = painel_propriedades.corpo()
	corpo.add_child(campos_motor)
	corpo.move_child(campos_motor, 1)
	campos_motor.mudou.connect(_ao_mudar_motor)


func _ao_mudar_motor(campo: String) -> void:
	ligacao.historico.fechar_passo()
	ligacao.registrar(campo)
	ligacao.historico.fechar_passo()
