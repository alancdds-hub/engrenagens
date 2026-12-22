class_name PecaEixo
extends PecaGiratoria
## Eixo (parte 2.1-1): cilindro fino ao longo de Z, onde entram mancais e volante nas próximas partes.
## Medidas, volume, massa, desenho, seleção e dados salvos vêm de `PecaCilindro`; mudam o tipo e as medidas iniciais.

const TIPO_EIXO: String = "eixo" # o nome `TIPO` já é da classe mãe
## Medidas de um eixo novo, em m: 25 mm de diâmetro e 50 cm de comprimento.
const RAIO_INICIAL: float = 0.0125
const COMPRIMENTO_INICIAL: float = 0.50


func _init() -> void:
	super()
	tipo = TIPO_EIXO
	raio = RAIO_INICIAL
	comprimento = COMPRIMENTO_INICIAL
	_atualizar_visual()
