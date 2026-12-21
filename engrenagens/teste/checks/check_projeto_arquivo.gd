extends RefCounted
## Check da 1.8-2, sem janela: `ProjetoArquivo` (salvar e abrir no disco) e os sinais de `BotoesProjeto`.

const PASTA: String = "user://check_projeto"
const ARQ: String = "user://check_projeto/p.json"

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	DirAccess.make_dir_recursive_absolute(PASTA)
	_limpar()
	_disco()
	_botoes()
	_limpar()
	DirAccess.remove_absolute(PASTA)
	return _erros


func _disco() -> void:
	var lista := ListaPecas.new()
	var destino := ListaPecas.new()
	destino.adicionar(PecaCilindro.new())
	var antes: Dictionary = destino.dados()
	_confere(ProjetoArquivo.abrir(destino, ARQ) == "ainda não há projeto salvo", "sem arquivo: frase")
	_confere(destino.dados() == antes, "sem arquivo: lista intacta")
	for i in 3:
		var c := PecaCilindro.new()
		c.position = Vector3(float(i), 0.25, -1.5)
		c.nome = "Rolo ç %d" % i
		lista.adicionar(c)
	_confere(ProjetoArquivo.salvar(lista, ARQ) == "", "salvar")
	_confere(FileAccess.file_exists(ARQ) and not FileAccess.file_exists(ARQ + ".tmp"), "arquivo no lugar, sem .tmp")
	_confere(ProjetoArquivo.abrir(destino, ARQ) == "", "abrir")
	_confere(FormatoProjeto.para_texto(destino) == FormatoProjeto.para_texto(lista), "ida e volta pelo disco")
	# Salvar de novo substitui.
	lista.remover(2).free()
	_confere(ProjetoArquivo.salvar(lista, ARQ) == "", "salvar por cima")
	_confere(ProjetoArquivo.abrir(destino, ARQ) == "" and destino.quantidade() == 2, "o salvo novo substitui o velho")
	var bom: String = FileAccess.get_file_as_string(ARQ)
	# Peça que não abriria depois: não grava, o salvo antigo fica.
	lista.todas()[0].position.x = 2.0e4
	_confere(ProjetoArquivo.salvar(lista, ARQ) != "", "peça fora do limite: recusa")
	_confere(FileAccess.get_file_as_string(ARQ) == bom, "recusa não mexe no salvo")
	lista.todas()[0].position.x = 0.0
	# Pasta que não existe.
	_confere(ProjetoArquivo.salvar(lista, PASTA + "/nao/existe.json").begins_with("não deu para criar"), "pasta inexistente: frase")
	# Arquivo estragado.
	var f := FileAccess.open(ARQ, FileAccess.WRITE)
	f.store_string(bom.left(40))
	f.close()
	antes = destino.dados()
	_confere(ProjetoArquivo.abrir(destino, ARQ).contains("JSON"), "estragado: frase")
	_confere(destino.dados() == antes, "estragado: lista intacta")
	lista.free()
	destino.free()


func _botoes() -> void:
	var b := BotoesProjeto.new()
	var vezes: Array[int] = [0, 0]
	b.salvar.connect(func() -> void: vezes[0] += 1)
	b.abrir.connect(func() -> void: vezes[1] += 1)
	b.botao_salvar().pressed.emit()
	_confere(vezes == [1, 0], "Salvar avisa só salvar")
	b.botao_abrir().pressed.emit()
	_confere(vezes == [1, 1], "Abrir avisa abrir")
	_confere(b.botao_salvar().focus_mode == Control.FOCUS_NONE and b.botao_abrir().focus_mode == Control.FOCUS_NONE, "sem foco")
	b.free()


func _limpar() -> void:
	for nome in [ARQ, ARQ + ".tmp"]:
		if FileAccess.file_exists(nome):
			DirAccess.remove_absolute(nome)


func _confere(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_erros.append(mensagem)
