extends "res://scripts/principal.gd"
## Parte 1.7-4: é o script da cena principal. Estende `principal.gd` (grande demais para ampliar) só para passar as
## edições pelo histórico (`LigacaoHistorico`): arrasto, giro, campos do painel, colar e excluir.
## Parte 1.7-5: Ctrl+Z e Ctrl+Y (no campo de texto, não) e os botões Desfazer e Refazer (`BotoesHistorico`).

## Público para os testes de integração.
var ligacao: LigacaoHistorico
## Público para os testes de integração.
var botoes_historico: BotoesHistorico
## “Desfeito: …” ou “Refeito: …”, abaixo do texto do canto (não segura o clique).
var texto_historico: Label


func _montar_pecas() -> void:
	super()
	ligacao = LigacaoHistorico.new(pecas, selecao)
	ligacao.ligar_painel(painel_propriedades)
	botoes_historico = BotoesHistorico.new()
	botoes_historico.desfazer.connect(desfazer)
	botoes_historico.refazer.connect(refazer)
	botoes_historico.alignment = BoxContainer.ALIGNMENT_END
	_coluna_direita.add_child(botoes_historico)
	_coluna_direita.move_child(botoes_historico, painel_propriedades.get_index()) # acima do painel
	texto_historico = _novo_texto()
	_info.get_parent().add_child(texto_historico)
	ligacao.historico.mudou.connect(_ao_mudar_historico)
	_ao_mudar_historico()


## O texto do histórico fica logo abaixo do texto do canto.
func _atualizar_info() -> void:
	super()
	if texto_historico != null:
		texto_historico.position = Vector2(_info.position.x, _info.position.y + _info.get_combined_minimum_size().y + 4.0)


func desfazer() -> void:
	_andar_no_historico(true)


func refazer() -> void:
	_andar_no_historico(false)


## Um arrasto ou giro em andamento termina antes (e é ele o passo desfeito).
func _andar_no_historico(voltar: bool) -> void:
	manipulador.terminar_gesto()
	var comando: Comando = ligacao.historico.desfazer() if voltar else ligacao.historico.refazer()
	if comando == null:
		return
	texto_historico.text = ("Desfeito: " if voltar else "Refeito: ") + comando.nome
	_atualizar_info() # o nome da selecionada pode ter voltado


## Toda mudança no histórico apaga o texto; desfazer e refazer o escrevem logo depois.
func _ao_mudar_historico() -> void:
	botoes_historico.definir_pode(ligacao.historico.pode_desfazer(), ligacao.historico.pode_refazer())
	texto_historico.text = ""


## Ctrl+Z e Ctrl+Y. Com o foco num campo de texto (ou na caixa de só leitura), o atalho não mexe nas peças.
func _unhandled_input(evento: InputEvent) -> void:
	var tecla := evento as InputEventKey
	if tecla != null and tecla.pressed and tecla.is_command_or_control_pressed() and not (tecla.alt_pressed or tecla.shift_pressed) and (tecla.keycode == KEY_Z or tecla.keycode == KEY_Y):
		if not tecla.echo and not get_viewport().gui_get_focus_owner() is LineEdit:
			_andar_no_historico(tecla.keycode == KEY_Z)
			get_viewport().set_input_as_handled()
		return
	super(evento)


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
