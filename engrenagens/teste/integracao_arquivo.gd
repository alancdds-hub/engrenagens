extends "res://teste/integracao_historico.gd"
## Teste de integração da 1.8-3: Exportar e Importar na cena principal, com o diálogo do Godot (o do sistema não
## aceita entrada simulada). Grava em `user://`. Fotos `arq_0.png` (diálogo) e `arq_1.png` (importado). Reusa os
## ajudantes de `integracao_historico.gd`.

const PASTA: String = "user://teste_integracao_arquivo"


func _rodar() -> void:
	DirAccess.make_dir_recursive_absolute(PASTA)
	_limpar()
	var pasta: String = ProjectSettings.globalize_path(PASTA)
	_principal = (load("res://cenas/principal.tscn") as PackedScene).instantiate()
	root.add_child(_principal)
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
	var ba: BotoesArquivo = _principal.botoes_arquivo
	var troca: TrocaArquivo = _principal.troca_arquivo
	var texto: Label = _principal.texto_historico
	camera.definir_vista(CameraOrbital.Vista.LIVRE)
	camera.alvo = peca.centro_no_mundo()
	camera.distancia = 2.2
	camera.zoom(0.0)
	camera.alvo += camera.global_transform.basis.x * 0.6
	camera.zoom(0.0)
	await _quadros(4)

	var clique_na_peca: Vector2 = camera.unproject_position(peca.centro_no_mundo() + Vector3(0.0, 0.05, 0.05))
	await _clicar(clique_na_peca)
	_conf(_principal.selecao.peca() == peca, "(preparo) o clique seleciona")
	var nome: LineEdit = painel.campo_nome().caixa()
	await _clicar(nome.get_global_rect().get_center())
	nome.text = "Rolo"
	troca.preparar(FileDialog.FILE_MODE_SAVE_FILE).use_native_dialog = false
	await _apertar(ba.botao_exportar())
	var d: FileDialog = troca.dialogo()
	_conf(d.visible and d.file_mode == FileDialog.FILE_MODE_SAVE_FILE, "Exportar abre o diálogo de gravar")
	d.current_dir = pasta
	await _quadros(3)
	await _foto("arq_0.png")

	# Com o diálogo aberto, a cena não recebe tecla nem clique.
	await _tecla(KEY_DELETE)
	await _clicar(Vector2(20.0, 580.0))
	_conf(lista.quantidade() == 1 and _principal.selecao.peca() == peca, "diálogo aberto segura a entrada")

	# Nome sem extensão: ganha “.json”.
	await _digitar_no_dialogo(d, "meu")
	_conf(not d.visible, "o diálogo fecha")
	var arq: String = pasta.path_join("meu.json")
	_conf(FileAccess.file_exists(arq), "gravou meu.json em " + pasta)
	_conf(texto.text == "Projeto exportado: meu.json", "exportar: “%s”" % texto.text)
	_conf(FileAccess.get_file_as_string(arq).contains("\"Rolo\""), "o nome sem Enter foi junto")
	var exportado: Dictionary = lista.dados()

	# Cancelar não muda nada.
	await _apertar(ba.botao_importar())
	_conf(d.visible and d.file_mode == FileDialog.FILE_MODE_OPEN_FILE, "Importar abre o diálogo de abrir")
	await _tecla_no_dialogo(d, KEY_ESCAPE)
	_conf(not d.visible and lista.dados() == exportado, "Esc cancela sem mexer")

	await _clicar(clique_na_peca)
	await _tecla(KEY_DELETE)
	_conf(lista.quantidade() == 0 and h.pode_desfazer(), "(preparo) excluiu")
	await _apertar(ba.botao_importar())
	await _digitar_no_dialogo(d, "meu.json")
	_conf(lista.dados() == exportado and lista.por_id(id) != null, "importar traz a peça de volta")
	_conf(texto.text == "Projeto importado: meu.json", "importar: “%s”" % texto.text)
	_conf(not h.pode_desfazer() and not h.pode_refazer(), "histórico vazio")
	await _foto("arq_1.png")

	# Arquivo estragado: nada se perde.
	var f := FileAccess.open(pasta.path_join("ruim.json"), FileAccess.WRITE)
	f.store_string("oi")
	f.close()
	await _apertar(ba.botao_importar())
	await _digitar_no_dialogo(d, "ruim.json")
	_conf(texto.text.begins_with("Não importou: o arquivo não é um JSON válido"), "estragado: “%s”" % texto.text)
	_conf(texto.get_theme_color("font_color") == _principal.COR_AVISO, "erro em vermelho")
	_conf(lista.dados() == exportado, "a lista fica")
	_principal.importar_de(pasta.path_join("nao_existe.json"))
	_conf(texto.text == "Não importou: o arquivo não foi encontrado", "sumido: “%s”" % texto.text)

	# Caminho do navegador: o texto recebido substitui o projeto.
	var guardado: String = FileAccess.get_file_as_string(arq)
	await _clicar(clique_na_peca)
	await _tecla(KEY_DELETE)
	troca._ao_receber_da_web(["enviado.json", guardado])
	_conf(lista.dados() == exportado and texto.text == "Projeto importado: enviado.json", "web: “%s”" % texto.text)
	_conf(not h.pode_desfazer(), "web: histórico vazio")
	troca._ao_receber_da_web(["x.json", null])
	_conf(texto.text == "Não importou: não deu para ler o arquivo enviado", "web sem texto: “%s”" % texto.text)
	_limpar()
	DirAccess.remove_absolute(PASTA)
	_fim()


func _digitar_no_dialogo(d: FileDialog, nome: String) -> void:
	await _quadros(3)
	var caixa: LineEdit = d.get_line_edit()
	caixa.text = nome
	await _clicar(Vector2(d.position) + d.get_ok_button().get_global_rect().get_center())
	await _quadros(3)


func _tecla_no_dialogo(d: FileDialog, codigo: Key) -> void:
	for apertado: bool in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertado
		e.window_id = root.get_window_id()
		Input.parse_input_event(e)
		await _quadros(2)


func _limpar() -> void:
	for n: String in ["meu", "meu.json", "ruim.json"]:
		if FileAccess.file_exists(PASTA + "/" + n):
			DirAccess.remove_absolute(PASTA + "/" + n)
