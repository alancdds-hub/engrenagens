extends "res://teste/integracao_historico.gd"
## Teste de integração da 1.8-4: várias aberturas da cena principal, com fechar, oferta de recuperar (botões por
## clique de verdade) e o relógio. Usa arquivos de teste. Fotos `auto_0.png` (oferta) e `auto_1.png` (recuperado).

const ARQ: String = "user://teste_integracao_autosave.json"
const SALVO: String = "user://teste_integracao_autosave_salvo.json"


func _rodar() -> void:
	_apagar()

	# 1ª abertura: mexe e fecha.
	await _abrir()
	_conf(_principal.oferta == null, "sem autosave não há oferta")
	var relogio: Timer = _principal.autosave.relogio
	_conf(is_equal_approx(relogio.wait_time, 120.0) and not relogio.is_stopped() and not relogio.one_shot, "relógio de 2 min ligado")
	_fechar()
	_conf(not FileAccess.file_exists(ARQ), "fechar sem mexer não grava")
	var peca: Peca = _principal.pecas.todas()[0]
	await _clicar(_na_tela(peca))
	_conf(_principal.selecao.peca() == peca, "(preparo) o clique seleciona")
	peca.position.x = 1.2
	var nome: LineEdit = _principal.painel_propriedades.campo_nome().caixa()
	await _clicar(nome.get_global_rect().get_center())
	nome.text = "Rolo"
	_fechar()
	_conf(peca.nome == "Rolo", "fechar confirma o nome sem Enter")
	_conf(FileAccess.get_file_as_string(ARQ).contains("\"Rolo\""), "e grava")
	_conf(not FileAccess.file_exists(SALVO), "o salvo do usuário não é tocado")
	var trabalho: Dictionary = _principal.pecas.dados()
	await _encerrar()

	# 2ª: oferta; nada mexe por baixo dela, Esc não responde, fechar não apaga; recuperar.
	await _abrir()
	var d: AcceptDialog = _principal.oferta
	_conf(d != null and d.visible, "oferece recuperar")
	if d == null:
		_fim()
		return
	var antes: String = FileAccess.get_file_as_string(ARQ)
	peca = _principal.pecas.todas()[0]
	await _clicar(_na_tela(peca))
	_conf(_principal.selecao.peca() == null, "a pergunta segura o clique na cena")
	await _tecla(KEY_ESCAPE)
	_conf(_principal.oferta == d and d.visible, "Esc não fecha")
	_fechar()
	_conf(FileAccess.get_file_as_string(ARQ) == antes, "fechar sem responder mantém o autosave")
	await _foto("auto_0.png")
	await _responder_com(d, d.get_ok_button())
	_conf(_principal.oferta == null, "a pergunta sai")
	_conf(_principal.pecas.dados() == trabalho, "recupera o trabalho")
	_conf(_principal.texto_historico.text == "Trabalho recuperado.", "aviso: “%s”" % _principal.texto_historico.text)
	_conf(not _principal.ligacao.historico.pode_desfazer(), "histórico vazio")
	peca = _principal.pecas.todas()[0]
	await _clicar(_na_tela(peca))
	_conf(_principal.selecao.peca() == peca, "a cena volta a receber clique")
	await _foto("auto_1.png")
	await _encerrar()

	# 3ª: ainda não salvo, oferece de novo; descartar apaga.
	await _abrir()
	d = _principal.oferta
	_conf(d != null, "ainda não salvo: oferece de novo")
	if d != null:
		await _responder_com(d, _principal.botao_descartar)
	_conf(_principal.oferta == null and not FileAccess.file_exists(ARQ), "descartar apaga o autosave")
	_conf(_principal.pecas.dados() != trabalho, "e fica a cena de sempre")

	# O relógio grava sozinho (intervalo encurtado só no teste).
	(_principal.pecas.todas()[0] as Peca).position.x = 0.7
	_principal.autosave.relogio.start(0.2)
	await create_timer(0.5).timeout
	_conf(FileAccess.file_exists(ARQ), "o relógio grava")
	_principal.autosave.relogio.start(120.0) # senão o relógio curto esconde o que vem a seguir
	# Salvar atualiza o autosave: depois não há o que oferecer.
	(_principal.pecas.todas()[0] as Peca).position.x = 0.9
	await _apertar(_principal.botoes_projeto.botao_salvar())
	_conf(FileAccess.get_file_as_string(ARQ) == FileAccess.get_file_as_string(SALVO), "salvar atualiza o autosave")
	await _encerrar()

	# 4ª: tudo salvo.
	await _abrir()
	_conf(_principal.oferta == null, "igual ao salvo: não pergunta")
	(_principal.pecas.todas()[0] as Peca).position.x = 0.4
	DirAccess.remove_absolute(ARQ)
	await _apertar(_principal.botoes_projeto.botao_salvar())
	_conf(not FileAccess.file_exists(ARQ), "salvar não cria autosave")
	await _encerrar()
	_apagar()
	_fim()


func _abrir() -> void:
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	_principal.caminho_autosave = ARQ
	root.add_child(_principal)
	_principal.caminho_projeto = SALVO
	await _quadros(4)
	for f in _principal.get_children():
		if f is CameraOrbital:
			var camera: CameraOrbital = f
			camera.definir_vista(CameraOrbital.Vista.LIVRE)
			camera.alvo = (_principal.pecas.todas()[0] as Peca).centro_no_mundo()
			camera.distancia = 2.2
			camera.zoom(0.0)
			camera.alvo += camera.global_transform.basis.x * 0.6
			camera.zoom(0.0)
	await _quadros(4)


func _encerrar() -> void:
	_principal.queue_free()
	await _quadros(3)


## O mesmo aviso que a janela manda ao ser fechada (sem encerrar o teste).
func _fechar() -> void:
	root.propagate_notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)


func _na_tela(p: Peca) -> Vector2:
	return root.get_camera_3d().unproject_position(p.centro_no_mundo() + Vector3(0.0, 0.05, 0.05))


func _responder_com(d: Window, b: Button) -> void:
	await _clicar(Vector2(d.position) + b.get_global_rect().get_center())
	await _quadros(3)


func _apagar() -> void:
	for c in [ARQ, SALVO]:
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)
