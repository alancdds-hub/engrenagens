extends "res://scripts/principal_projeto.gd"
## Parte 1.8-4: é o script da cena principal. Liga o `Autosave` e, ao abrir o jogo, oferece recuperar o que ele
## guardou e não foi salvo. A pergunta é modal e só os dois botões respondem: Esc ou
## um pedido de fechar não descartam nada.

## Os testes trocam antes de pôr a cena na árvore, para não mexer no autosave do usuário.
var caminho_autosave: String = Autosave.CAMINHO
## Públicos para os testes de integração.
var autosave: Autosave
var oferta: AcceptDialog
var botao_descartar: Button


func _ready() -> void:
	super()
	autosave = Autosave.new()
	autosave.caminho = caminho_autosave
	autosave.lista = pecas
	autosave.marcar()
	autosave.antes_de_fechar.connect(_antes_de_fechar)
	autosave.falhou.connect(func(frase: String) -> void: _avisar("Autosave não gravou: " + frase, true))
	add_child(autosave)
	_oferecer_recuperar.call_deferred() # depois de quem montou a cena poder trocar `caminho_projeto`


## Salvar também atualiza o autosave que já existe, para não oferecer depois um estado mais velho que o salvo.
func salvar_projeto() -> void:
	super()
	if FileAccess.file_exists(autosave.caminho):
		autosave.gravar()


func _oferecer_recuperar() -> void:
	if not autosave.ha_o_que_recuperar(caminho_projeto):
		return
	autosave.suspenso = true
	oferta = AcceptDialog.new() # não é `ConfirmationDialog`: nele, fechar conta como o segundo botão
	oferta.dialog_text = "Há um trabalho não salvo, guardado automaticamente.\nRecuperar? “Descartar” apaga essa cópia."
	oferta.ok_button_text = "Recuperar"
	botao_descartar = oferta.add_button("Descartar", false, "descartar")
	oferta.borderless = true # sem o X na moldura
	oferta.dialog_close_on_escape = false
	oferta.confirmed.connect(_responder.bind(true))
	oferta.custom_action.connect(func(_acao: StringName) -> void: _responder(false))
	oferta.canceled.connect(func() -> void: oferta.popup_centered.call_deferred()) # sem resposta: volta
	add_child(oferta)
	oferta.popup_centered()


func _responder(recuperar: bool) -> void:
	autosave.suspenso = false
	if recuperar:
		_depois_de_abrir(autosave.recuperar(), "Não recuperou: ", "Trabalho recuperado.")
	else:
		autosave.descartar()
	oferta.queue_free()
	oferta = null


func _antes_de_fechar() -> void:
	manipulador.terminar_gesto()
	get_viewport().gui_release_focus() # um nome digitado sem Enter entra no autosave
