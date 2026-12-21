extends "res://scripts/principal.gd"
## Parte 1.7-4: é o script da cena principal. Estende `principal.gd` (grande demais para ampliar) só para passar as
## edições pelo histórico (`LigacaoHistorico`): arrasto, giro, campos do painel, colar e excluir.

## Público para os testes de integração.
var ligacao: LigacaoHistorico


func _montar_pecas() -> void:
	super()
	ligacao = LigacaoHistorico.new(pecas, selecao)
	ligacao.ligar_painel(painel_propriedades)


func _pegar_seta(posicao: Vector2) -> bool:
	var pegou: bool = super(posicao)
	if pegou:
		ligacao.comecar_gesto()
	return pegou


func _input(evento: InputEvent) -> void:
	var arrastando: bool = manipulador.arrastando
	var girando: bool = manipulador.girando
	super(evento)
	if arrastando or girando:
		ligacao.registrar("posicao" if arrastando else "rotacao")


func excluir_selecionada() -> void:
	var p: Peca = selecao.peca()
	if p == null:
		return
	manipulador.terminar_gesto()
	ligacao.excluir(p)


func _copiar_ou_colar(copiar: bool) -> void:
	if copiar:
		super(copiar)
		return
	var nova: Peca = area_transferencia.colar(pecas)
	if nova != null:
		ligacao.registrar_criada(nova)
		selecao.selecionar(nova)
