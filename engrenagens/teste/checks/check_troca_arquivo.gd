extends RefCounted
## Check da 1.8-3, sem janela: `TrocaArquivo` (nome do arquivo, diálogo, texto vindo do navegador) e os sinais de
## `BotoesArquivo`. O diálogo aberto e o botão na cena ficam em `integracao_arquivo.gd`.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_nome()
	_dialogo()
	_web()
	_botoes()
	return _erros


func _nome() -> void:
	_confere(TrocaArquivo.com_extensao("/a/meu") == "/a/meu.json", "sem extensão ganha .json")
	_confere(TrocaArquivo.com_extensao("/a/meu.json") == "/a/meu.json", "com .json fica")
	_confere(TrocaArquivo.com_extensao("C:/a/MEU.JSON") == "C:/a/MEU.JSON", "maiúsculas valem")
	_confere(TrocaArquivo.com_extensao("/a.json/meu.txt") == "/a.json/meu.txt.json", "só o fim do nome conta")


func _dialogo() -> void:
	var troca := TrocaArquivo.new()
	var saidas: Array = []
	troca.destino_escolhido.connect(func(c: String) -> void: saidas.append("gravar " + c))
	troca.origem_escolhida.connect(func(c: String) -> void: saidas.append("abrir " + c))
	var d: FileDialog = troca.preparar(FileDialog.FILE_MODE_SAVE_FILE)
	_confere(d.access == FileDialog.ACCESS_FILESYSTEM and d.use_native_dialog, "arquivos do computador, janela do sistema")
	_confere(d.current_file == "projeto.json" and d.title == "Exportar projeto" and d.ok_button_text == "Exportar", "gravar: textos")
	_confere(d.filters == PackedStringArray(["*.json ; Projeto do Engrenagens"]), "filtro .json")
	d.file_selected.emit("/x/um")
	var d2: FileDialog = troca.preparar(FileDialog.FILE_MODE_OPEN_FILE)
	_confere(d2 == d and troca.get_child_count() == 1, "um só diálogo (lembra a pasta)")
	_confere(d.file_mode == FileDialog.FILE_MODE_OPEN_FILE and d.current_file == "" and d.ok_button_text == "Importar", "abrir: ajuste")
	d.file_selected.emit("/x/dois")
	_confere(saidas == ["gravar /x/um.json", "abrir /x/dois"], "sinais do diálogo: %s" % str(saidas))
	troca.free()


func _web() -> void:
	var troca := TrocaArquivo.new()
	var saidas: Array = []
	troca.texto_recebido.connect(func(n: String, t: String) -> void: saidas.append([n, t]))
	troca.falhou.connect(func(f: String) -> void: saidas.append(f))
	troca._ao_receber_da_web(["p.json", "{ção}"])
	troca._ao_receber_da_web(["p.json", null])
	troca._ao_receber_da_web([])
	var ruim: String = "não deu para ler o arquivo enviado"
	_confere(saidas == [["p.json", "{ção}"], ruim, ruim], "recebido da web: %s" % str(saidas))
	_confere(not troca.na_web, "fora do navegador")
	troca.free()


func _botoes() -> void:
	var b := BotoesArquivo.new()
	var avisos: Array = []
	b.exportar.connect(func() -> void: avisos.append("e"))
	b.importar.connect(func() -> void: avisos.append("i"))
	b.botao_exportar().pressed.emit()
	b.botao_importar().pressed.emit()
	_confere(avisos == ["e", "i"], "sinais dos botões: %s" % str(avisos))
	_confere(b.botao_exportar().text == "Exportar" and b.botao_importar().text == "Importar", "rótulos")
	_confere(b.botao_exportar().focus_mode == Control.FOCUS_NONE and b.botao_importar().focus_mode == Control.FOCUS_NONE, "sem foco")
	b.free()


func _confere(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_erros.append(mensagem)
