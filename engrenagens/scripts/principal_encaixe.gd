extends "res://scripts/principal_adicionar.gd"
## Parte 2.1-4: é o script da cena principal. Ao soltar o arrasto de um eixo, encaixa-o no mancal perto
## (`EncaixeMancal`) ou o solta. Depois de um arrasto ou de um campo de posição ou comprimento, todo eixo que ficou
## desalinhado do mancal é solto, no mesmo passo de desfazer. Valor digitado não encaixa sozinho.
## Parte 2.2-4: o mesmo para o volante no eixo (`EncaixeVolante`). Levar o volante junto com o eixo é do
## `ComandoMoverEixo`.

var _partida: Vector3 = Vector3.ZERO # posição da peça no começo do arrasto


## Ligados depois do histórico (no `super`): quando chegam aqui, o passo do campo já existe.
func _montar_pecas() -> void:
	super()
	for i in 3:
		painel_propriedades.campos_posicao().campo_eixo(i).mudou.connect(_ao_editar_medida)
	painel_propriedades.campos_cilindro().campo_comprimento().mudou.connect(_ao_editar_medida)


func _pegar_seta(posicao: Vector2) -> bool:
	var pegou: bool = super(posicao)
	if pegou and selecao.peca() != null:
		_partida = selecao.peca().position
	return pegou


func _input(evento: InputEvent) -> void:
	var arrastando: bool = manipulador.arrastando
	super(evento)
	if arrastando and not manipulador.arrastando:
		_concluir_arrasto()


func _concluir_arrasto() -> void:
	var p: Peca = selecao.peca()
	if p == null or p.position == _partida:
		return
	if p is PecaEixo:
		EncaixeMancal.encaixar(pecas, p as PecaEixo)
		ligacao.registrar("posicao") # junta no passo do arrasto (leva `preso_a` junto)
		_atualizar_info()
	elif p is PecaVolante:
		EncaixeVolante.encaixar(pecas, p as PecaVolante)
		ligacao.registrar("posicao")
		_atualizar_info()
	_soltar_desalinhados()


func _ao_editar_medida(_valor: Variant) -> void:
	_soltar_desalinhados()


func _soltar_desalinhados() -> void:
	for eixo in EncaixeMancal.desalinhados(pecas):
		ligacao.historico.anexar(ComandoLigarPeca.new(pecas, eixo, 0))
	for volante in EncaixeVolante.desalinhados(pecas):
		ligacao.historico.anexar(ComandoLigarPeca.new(pecas, volante, 0))
