extends "res://scripts/principal_inercia.gd"
## Parte 2.3-3: é o script da cena principal. Liga o giro da simulação (`SimRotacao`) ao relógio e às peças.
## Parte 2.4-3: põe no painel, logo abaixo do nome, a caixa “Motor ligado”, com desfazer.
## Parte 2.6-2: setas de torque (`SetasTorque`).
## Parte 2.7-1: tacômetro no painel, logo abaixo do nome.
## Parte 2.7-2: torquímetro e potência logo abaixo do tacômetro.
## Parte 2.7-3: gráfico da rpm no tempo, abaixo do torquímetro.
## Parte 2.7-4: caixa “Fixar medidores”; os medidores leem `Medicao` (a peça fixada ou a selecionada).
## Parte 2.5-3: depois da massa e do J, os campos de carga e o freio (`CamposCarga`).
## Parte 3.2-4: aviso do engrenamento (`AvisoEngrenamento`), fixo acima da rolagem do painel.

var simulacao: SimRotacao
var campos_motor: CamposMotor
var campos_carga: CamposCarga
var setas: SetasTorque
var tacometro: Tacometro
var torquimetro: Torquimetro
var grafico: GraficoTempo
var medicao: Medicao
var campos_medicao: CamposMedicao
var aviso_engrenamento: AvisoEngrenamento


func _montar_pecas() -> void:
	super()
	simulacao = SimRotacao.new(pecas, relogio)
	setas = SetasTorque.new(pecas, simulacao, relogio) # depois da simulação: desenha o sub-passo já feito
	add_child(setas)
	campos_motor = CamposMotor.new(selecao)
	var corpo: VBoxContainer = painel_propriedades.corpo()
	corpo.add_child(campos_motor)
	corpo.move_child(campos_motor, 1)
	campos_motor.mudou.connect(_ao_mudar_motor)
	medicao = Medicao.new(pecas, selecao)
	tacometro = Tacometro.new(medicao, simulacao)
	corpo.add_child(tacometro)
	corpo.move_child(tacometro, 1)
	torquimetro = Torquimetro.new(medicao, simulacao)
	corpo.add_child(torquimetro)
	corpo.move_child(torquimetro, 2)
	grafico = GraficoTempo.new(medicao, simulacao)
	corpo.add_child(grafico)
	corpo.move_child(grafico, 3)
	campos_medicao = CamposMedicao.new(selecao, medicao, simulacao)
	corpo.add_child(campos_medicao)
	corpo.move_child(campos_medicao, 4)
	campos_carga = CamposCarga.new(selecao)
	corpo.add_child(campos_carga)
	corpo.move_child(campos_carga, campos_inercia.get_index() + 1)
	campos_carga.mudou.connect(_ao_mudar_carga)
	campos_carga.passo_fechado.connect(_fechar_passo)
	campos_carga.invalido.connect(painel_propriedades._mostrar_aviso)
	aviso_engrenamento = AvisoEngrenamento.new(selecao, pecas)
	var rolagem: ScrollContainer = painel_propriedades.rolagem()
	rolagem.get_parent().add_child(aviso_engrenamento)
	rolagem.get_parent().move_child(aviso_engrenamento, rolagem.get_index())


func _ao_mudar_motor(campo: String) -> void:
	ligacao.historico.fechar_passo()
	ligacao.registrar(campo)
	ligacao.historico.fechar_passo()


func _ao_mudar_carga(campo: String) -> void:
	painel_propriedades._mostrar_aviso("")
	ligacao.registrar(campo)


func _fechar_passo() -> void:
	ligacao.historico.fechar_passo()
