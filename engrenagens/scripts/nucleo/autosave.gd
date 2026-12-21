class_name Autosave
extends Node
## Parte 1.8-4: grava o projeto num arquivo próprio a cada 2 min e ao fechar a janela, sem tocar no salvo do usuário.
## Só grava o que mudou em relação a `marcar` ou à última gravação: abrir e fechar sem mexer não apaga o autosave
## que já existe. Enquanto `suspenso` (a oferta de recuperar espera resposta) nada é gravado por cima.

## A janela vai fechar: quem usa termina gestos e confirma o campo em edição antes da gravação.
signal antes_de_fechar
signal falhou(frase: String)

const CAMINHO: String = "user://autosave.json"
const INTERVALO_S: float = 120.0

var caminho: String = CAMINHO
var lista: ListaPecas
var suspenso: bool = false
var relogio: Timer
## Projeto que não precisa ser gravado de novo: a cena de abertura, o último gravado ou o recuperado.
var _ultimo: String = ""


func _ready() -> void:
	relogio = Timer.new()
	relogio.wait_time = INTERVALO_S
	relogio.ignore_time_scale = true
	relogio.timeout.connect(gravar)
	add_child(relogio)
	relogio.start()


func marcar() -> void:
	_ultimo = FormatoProjeto.para_texto(lista)


func gravar() -> void:
	if suspenso or lista == null:
		return
	var texto: String = FormatoProjeto.para_texto(lista)
	if texto == _ultimo:
		return
	var erro: String = ProjetoArquivo.salvar(lista, caminho)
	if erro != "":
		falhou.emit(erro)
		return
	_ultimo = texto


## Há autosave diferente da cena marcada e do projeto salvo (igual ao salvo: nada se perdeu, basta Abrir).
func ha_o_que_recuperar(caminho_salvo: String) -> bool:
	if not FileAccess.file_exists(caminho):
		return false
	var texto: String = FileAccess.get_file_as_string(caminho)
	if texto == _ultimo:
		return false
	return not (FileAccess.file_exists(caminho_salvo) and FileAccess.get_file_as_string(caminho_salvo) == texto)


## Devolve "" ou a frase do problema (a lista fica como estava).
func recuperar() -> String:
	var erro: String = ProjetoArquivo.abrir(lista, caminho)
	if erro == "":
		marcar()
	return erro


func descartar() -> void:
	if FileAccess.file_exists(caminho):
		DirAccess.remove_absolute(caminho)


func _notification(aviso: int) -> void:
	if aviso == NOTIFICATION_WM_CLOSE_REQUEST:
		antes_de_fechar.emit()
		gravar()
