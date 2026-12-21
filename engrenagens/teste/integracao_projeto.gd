extends "res://teste/integracao_historico.gd"
## Teste de integração da 1.8-2: botões Salvar e Abrir na cena principal, por entrada de verdade. Grava num arquivo de
## teste. Fotos `proj_0.png` (aberto) e `proj_1.png` (erro). Reusa os ajudantes de `integracao_historico.gd`.

const ARQ: String = "user://teste_integracao_projeto.json"


func _rodar() -> void:
	_apagar()
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	root.add_child(_principal)
	_principal.caminho_projeto = ARQ
	await _quadros(4)
	var camera: CameraOrbital = null
	for f in _principal.get_children():
		if f is CameraOrbital:
			camera = f
	var lista: ListaPecas = _principal.pecas
	var peca: Peca = lista.todas()[0]
	var id: int = peca.id
	var h: HistoricoComandos = _principal.ligacao.historico
	var painel: PainelPropriedades = _principal.painel_propriedades
	var bp: BotoesProjeto = _principal.botoes_projeto
	var texto: Label = _principal.texto_historico
	camera.definir_vista(CameraOrbital.Vista.LIVRE)
	camera.alvo = peca.centro_no_mundo()
	camera.distancia = 2.2
	camera.zoom(0.0)
	camera.alvo += camera.global_transform.basis.x * 0.6
	camera.zoom(0.0)
	await _quadros(4)

	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	_conf(_principal.selecao.peca() == peca, "(preparo) o clique seleciona")
	await _apertar(bp.botao_abrir())
	_conf(texto.text == "Não abriu: ainda não há projeto salvo", "abrir sem salvo: “%s”" % texto.text)
	_conf(lista.por_id(id) == peca and _principal.selecao.peca() == peca, "nada muda e segue selecionada")

	# Nome digitado sem Enter entra no salvo.
	var nome: LineEdit = painel.campo_nome().caixa()
	await _clicar(nome.get_global_rect().get_center())
	nome.text = "Rolo"
	await _apertar(bp.botao_salvar())
	_conf(texto.text == "Projeto salvo.", "salvar: “%s”" % texto.text)
	_conf(FileAccess.get_file_as_string(ARQ).contains("\"Rolo\""), "o nome sem Enter foi salvo")
	_conf(peca.nome == "Rolo" and h.quantos_para_desfazer() == 1, "e entrou no histórico")
	var salvo: Dictionary = lista.dados()

	await _tecla(KEY_DELETE)
	_conf(lista.quantidade() == 0, "(preparo) excluiu")
	await _apertar(bp.botao_abrir())
	_conf(lista.dados() == salvo, "abrir traz a peça de volta")
	_conf(texto.text == "Projeto aberto.", "abrir: “%s”" % texto.text)
	_conf(not h.pode_desfazer() and not h.pode_refazer() and _principal.botoes_historico.botao_desfazer().disabled, "histórico vazio")
	_conf(_principal._info.text.contains("Peças: 1"), "o texto do canto conta a peça")

	# Abrir com a peça selecionada: a seleção e o painel saem.
	peca = lista.por_id(id)
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	_conf(_principal.selecao.peca() == peca, "(preparo) seleciona a aberta")
	await _apertar(bp.botao_abrir())
	await _quadros(2)
	_conf(_principal.selecao.peca() == null and not painel.visible, "abrir limpa a seleção e esconde o painel")
	await _foto("proj_0.png")

	# Arquivo estragado: nada se perde.
	peca = lista.por_id(id)
	await _clicar(camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05)))
	await _tecla(KEY_DELETE)
	var f := FileAccess.open(ARQ, FileAccess.WRITE)
	f.store_string("{ \"formato\": \"engrenagens\",\n oi")
	f.close()
	await _apertar(bp.botao_abrir())
	_conf(texto.text.begins_with("Não abriu: o arquivo não é um JSON válido"), "estragado: “%s”" % texto.text)
	_conf(texto.get_theme_color("font_color") == _principal.COR_AVISO, "erro em vermelho")
	_conf(lista.quantidade() == 0 and h.pode_desfazer(), "a lista e o histórico ficam")
	await _foto("proj_1.png")
	await _apertar(_principal.botoes_historico.botao_desfazer())
	_conf(lista.quantidade() == 1 and texto.text == "Desfeito: excluir Rolo", "desfazer segue valendo")
	_conf(texto.get_theme_color("font_color") == _principal.COR_TEXTO, "a cor volta ao normal")
	_apagar()
	_fim()


func _apagar() -> void:
	if FileAccess.file_exists(ARQ):
		DirAccess.remove_absolute(ARQ)
