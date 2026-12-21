extends RefCounted
## Parte 1.8-4: `Autosave` sem janela: quando grava, quando não grava, quando oferece e a recuperação.

const ARQ: String = "user://check_autosave.json"
const SALVO: String = "user://check_autosave_salvo.json"

var _e: Array[String] = []


func rodar() -> Array:
	_apagar()
	var lista := ListaPecas.new()
	var p := PecaCilindro.new()
	lista.adicionar(p)
	var a := Autosave.new()
	a.caminho = ARQ
	a.lista = lista
	a.marcar()

	_conf(Autosave.CAMINHO != ProjetoArquivo.CAMINHO, "o autosave tem arquivo próprio")
	_conf(is_equal_approx(Autosave.INTERVALO_S, 120.0), "intervalo de 2 min")
	_conf(not a.ha_o_que_recuperar(SALVO), "sem arquivo não há o que recuperar")
	a.gravar()
	_conf(not FileAccess.file_exists(ARQ), "sem mudança não grava")

	p.position.x = 2.5
	a.suspenso = true
	a.gravar()
	_conf(not FileAccess.file_exists(ARQ), "suspenso não grava")
	a.suspenso = false
	a.gravar()
	_conf(FileAccess.file_exists(ARQ), "mudou: grava")
	var mudado: String = FormatoProjeto.para_texto(lista)

	# Abertura seguinte: cena de sempre, autosave com o trabalho.
	p.position.x = 0.0
	a.marcar()
	_conf(a.ha_o_que_recuperar(SALVO), "autosave diferente e sem salvo: oferece")
	a.gravar()
	_conf(FileAccess.get_file_as_string(ARQ) == mudado, "abrir e fechar sem mexer não apaga o autosave")
	_copiar(ARQ, SALVO)
	_conf(not a.ha_o_que_recuperar(SALVO), "igual ao salvo: não oferece")
	_escrever(SALVO, FormatoProjeto.para_texto(lista))
	_conf(a.ha_o_que_recuperar(SALVO), "salvo diferente: oferece")

	_conf(a.recuperar() == "", "recupera")
	_conf(is_equal_approx((lista.todas()[0] as Peca).position.x, 2.5), "com a posição guardada")
	DirAccess.remove_absolute(ARQ)
	a.gravar()
	_conf(not FileAccess.file_exists(ARQ), "o recuperado conta como já gravado")
	# Voltar à cena anterior depois de uma gravação também é mudança.
	(lista.todas()[0] as Peca).position.x = 0.0
	a.gravar()
	_conf(FileAccess.file_exists(ARQ), "mudar de volta grava")

	_escrever(ARQ, "{ estragado")
	var antes: Dictionary = lista.dados()
	_conf(a.recuperar() != "" and lista.dados() == antes, "estragado: avisa e a lista fica")
	a.descartar()
	_conf(not FileAccess.file_exists(ARQ), "descartar apaga")
	a.descartar()

	var frases: Array[String] = []
	a.falhou.connect(func(f: String) -> void: frases.append(f))
	a.caminho = "user://pasta_que_nao_existe/x.json"
	(lista.todas()[0] as Peca).position.x = 3.0
	a.gravar()
	a.gravar()
	_conf(frases.size() == 2, "falha avisa e tenta de novo depois: %d" % frases.size())

	_apagar()
	a.free()
	lista.free()
	return _e


func _conf(condicao: bool, mensagem: String) -> void:
	if not condicao:
		_e.append(mensagem)


func _escrever(caminho: String, texto: String) -> void:
	var f := FileAccess.open(caminho, FileAccess.WRITE)
	f.store_string(texto)
	f.close()


func _copiar(de: String, para: String) -> void:
	_escrever(para, FileAccess.get_file_as_string(de))


func _apagar() -> void:
	for c in [ARQ, SALVO]:
		if FileAccess.file_exists(c):
			DirAccess.remove_absolute(c)
