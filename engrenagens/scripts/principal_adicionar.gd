extends "res://scripts/principal_autosave.gd"
## Parte 2.1-2: é o script da cena principal. Põe a linha “Adicionar:” (`BotoesAdicionar`) na coluna da direita e cria
## a peça no centro da vista (o alvo da câmera), já selecionada e desfazível. A peça não nasce enterrada no piso nem
## dentro do cubo de escala (ficaria escondida): nesses casos ela sobe.

## Público para os testes de integração.
var botoes_adicionar: BotoesAdicionar


func _montar_pecas() -> void:
	super()
	botoes_adicionar = BotoesAdicionar.new()
	botoes_adicionar.alignment = BoxContainer.ALIGNMENT_END
	botoes_adicionar.adicionar.connect(adicionar_peca)
	_coluna_direita.add_child(botoes_adicionar)
	_coluna_direita.move_child(botoes_adicionar, painel_propriedades.get_index()) # logo acima do painel


## Devolve a peça criada, ou null se o tipo não existe.
func adicionar_peca(tipo: String) -> Peca:
	var nova: Peca = ListaPecas.criar_por_tipo(tipo)
	if nova == null:
		return null
	manipulador.terminar_gesto()
	var meia: Vector3 = Vector3.ONE * nova.raio_de_enquadre()
	if nova is PecaCilindro:
		var c := nova as PecaCilindro
		meia = Vector3(c.raio, c.raio, c.comprimento * 0.5)
	elif nova is PecaMancal:
		meia = PecaMancal.TAMANHO * 0.5
	elif nova is PecaMotor:
		meia = PecaMotor.MEIAS
	nova.position = posicao_de_criacao(_camera.alvo, meia)
	if not pecas.adicionar(nova):
		nova.free()
		return null
	ligacao.registrar_criada(nova)
	selecao.selecionar(nova)
	return nova


## Onde nasce uma peça de meias medidas `meia` (m) com a câmera olhando para `alvo`: no alvo, com y ≥ meia.y (sobre o
## piso). Se a caixa da peça invadir o cubo de escala (0 a 1 m nos três eixos), vai para cima dele: y = 1 + meia.y.
static func posicao_de_criacao(alvo: Vector3, meia: Vector3) -> Vector3:
	var limite := Vector3.ONE * Peca.LIMITE_POSICAO
	var p: Vector3 = alvo.clamp(-limite, limite)
	p.y = maxf(p.y, meia.y)
	if p.x + meia.x > 0.0 and p.x - meia.x < 1.0 and p.z + meia.z > 0.0 and p.z - meia.z < 1.0 and p.y - meia.y < 1.0:
		p.y = 1.0 + meia.y
	return Vector3(Peca.arredondar(p.x), Peca.arredondar(p.y), Peca.arredondar(p.z))
