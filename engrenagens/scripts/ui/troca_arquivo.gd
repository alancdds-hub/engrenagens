class_name TrocaArquivo
extends Node
## Parte 1.8-3: leva o projeto para um arquivo e traz de volta. No computador abre o diálogo de arquivos; no navegador
## baixa o arquivo (`baixar`) e pede o envio de um. Quem grava, carrega e avisa na tela é a cena, pelos sinais.

## Computador: o arquivo escolhido para gravar (já com “.json”) ou para abrir.
signal destino_escolhido(caminho: String)
signal origem_escolhida(caminho: String)
## Navegador: o arquivo enviado chega como texto.
signal texto_recebido(nome: String, texto: String)
signal falhou(frase: String)

const NOME: String = "projeto.json"
## Cria um `<input type=file>` e devolve nome e texto do escolhido ao Godot (texto nulo = não deu para ler).
const JS_ENVIAR: String = """
window.engrenagensEscolher = function (retorno) {
	var entrada = document.createElement('input');
	entrada.type = 'file';
	entrada.accept = '.json,application/json';
	entrada.onchange = function () {
		var arquivo = entrada.files[0];
		if (!arquivo) { return; }
		var leitor = new FileReader();
		leitor.onload = function () { retorno(arquivo.name, leitor.result); };
		leitor.onerror = function () { retorno(arquivo.name, null); };
		leitor.readAsText(arquivo);
	};
	window.engrenagensEntrada = entrada;
	entrada.click();
};
"""

## Os testes trocam para exercitar o outro caminho.
var na_web: bool = OS.has_feature("web")
var _dialogo: FileDialog
var _retorno: JavaScriptObject


static func com_extensao(caminho: String) -> String:
	return caminho if caminho.to_lower().ends_with(".json") else caminho + ".json"


## O diálogo (para testes). Nulo até o primeiro uso no computador.
func dialogo() -> FileDialog:
	return _dialogo


func pedir_destino() -> void:
	preparar(FileDialog.FILE_MODE_SAVE_FILE).popup_centered(Vector2i(680, 460))


func pedir_origem() -> void:
	if not na_web:
		preparar(FileDialog.FILE_MODE_OPEN_FILE).popup_centered(Vector2i(680, 460))
		return
	if _retorno == null:
		JavaScriptBridge.eval(JS_ENVIAR, true)
		_retorno = JavaScriptBridge.create_callback(_ao_receber_da_web) # guardar: senão a chamada se perde
	JavaScriptBridge.get_interface("window").engrenagensEscolher(_retorno)


## Navegador: baixa o projeto como arquivo. Devolve "" ou a frase do problema.
func baixar(lista: ListaPecas) -> String:
	var texto: String = FormatoProjeto.para_texto(lista)
	var erro: String = String(FormatoProjeto.ler(texto)["erro"])
	if erro != "":
		return erro # não entregar o que depois não abre
	JavaScriptBridge.download_buffer(texto.to_utf8_buffer(), NOME, "application/json")
	return ""


## Monta (uma vez só, para lembrar a pasta) e ajusta o diálogo, sem abrir.
func preparar(modo: FileDialog.FileMode) -> FileDialog:
	if _dialogo == null:
		_dialogo = FileDialog.new()
		_dialogo.access = FileDialog.ACCESS_FILESYSTEM
		_dialogo.use_native_dialog = true # a janela do sistema, onde houver
		_dialogo.filters = PackedStringArray(["*.json ; Projeto do Engrenagens"])
		_dialogo.current_dir = OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
		_dialogo.file_selected.connect(_ao_escolher)
		add_child(_dialogo)
	var gravando: bool = modo == FileDialog.FILE_MODE_SAVE_FILE
	_dialogo.file_mode = modo
	_dialogo.title = "Exportar projeto" if gravando else "Importar projeto"
	_dialogo.ok_button_text = "Exportar" if gravando else "Importar"
	_dialogo.cancel_button_text = "Cancelar"
	_dialogo.current_file = NOME if gravando else ""
	return _dialogo


func _ao_escolher(caminho: String) -> void:
	if _dialogo.file_mode == FileDialog.FILE_MODE_SAVE_FILE:
		destino_escolhido.emit(com_extensao(caminho))
	else:
		origem_escolhida.emit(caminho)


func _ao_receber_da_web(argumentos: Array) -> void:
	if argumentos.size() < 2 or not argumentos[1] is String:
		falhou.emit("não deu para ler o arquivo enviado")
		return
	texto_recebido.emit(str(argumentos[0]), argumentos[1])
