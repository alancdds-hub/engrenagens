extends RefCounted
## Check da 1.7-1, sem janela: `Comando` e `HistoricoComandos` (pilhas de desfazer e refazer).
## Usa comandos de mentira que anotam um número numa lista (o “estado”). Confere: ida e volta na ordem, comando novo
## apaga o refazer, recusados não entram, limite de 100 (sem reter os que saíram), falhas ao desfazer e ao refazer,
## limpar, reentrada (comando ou ouvinte de `mudou` mexendo no histórico) e uma sequência longa sorteada (semente
## fixa) contra um modelo feito de listas simples.

var _erros: Array = []


## Anota um número na lista `estado` e o tira na volta. Dá para mandar recusar.
class Anotar extends Comando:
	var estado: Array
	var valor: int
	var recusa_aplicar: bool = false
	var recusa_desfazer: bool = false

	func _init(lista: Array, v: int) -> void:
		estado = lista
		valor = v
		nome = "anotar %d" % v

	func aplicar() -> bool:
		if recusa_aplicar:
			return false
		estado.append(valor)
		return true

	func desfazer() -> bool:
		if recusa_desfazer:
			return false
		estado.erase(valor)
		return true


## Tenta mexer no histórico de dentro do próprio `aplicar` e `desfazer`; guarda as respostas.
class Intrometido extends Comando:
	var historico: HistoricoComandos
	var respostas: Array = []

	func aplicar() -> bool:
		_mexer()
		return true

	func desfazer() -> bool:
		_mexer()
		return true

	func _mexer() -> void:
		respostas.append([historico.executar(Anotar.new([], 99)), historico.desfazer(), historico.refazer(), historico.limpar()])


func rodar() -> Array:
	_erros = []
	_vazio()
	_ida_e_volta()
	_novo_apaga_o_refazer()
	_recusados()
	_limite()
	_solta_memoria()
	_falha_ao_desfazer()
	_falha_ao_refazer()
	_limpar()
	_reentrada()
	_sequencia_longa()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


## Confere de uma vez o tamanho das duas pilhas e o estado.
func _pilhas(h: HistoricoComandos, estado: Array, desfazer: int, refazer: int, esperado: Array, texto: String) -> void:
	_confere(h.quantos_para_desfazer() == desfazer and h.quantos_para_refazer() == refazer,
		"%s: pilhas %d/%d, esperado %d/%d" % [texto, h.quantos_para_desfazer(), h.quantos_para_refazer(), desfazer, refazer])
	_confere(h.pode_desfazer() == (desfazer > 0) and h.pode_refazer() == (refazer > 0), "%s: pode_desfazer ou pode_refazer" % texto)
	_confere(estado == esperado, "%s: estado %s, esperado %s" % [texto, estado, esperado])


## Conta os sinais `mudou` (item 0 da lista devolvida).
func _contar(h: HistoricoComandos) -> Array:
	var cont: Array = [0]
	h.mudou.connect(func() -> void: cont[0] += 1)
	return cont


func _vazio() -> void:
	var h := HistoricoComandos.new()
	var sinais: Array = _contar(h)
	_confere(h.desfazer() == null and h.refazer() == null, "vazio: desfazer e refazer devolvem null")
	_confere(h.limpar(), "vazio: limpar devolve true")
	_pilhas(h, [], 0, 0, [], "vazio")
	_confere(sinais[0] == 0, "vazio: %d sinais, esperado 0" % sinais[0])


func _ida_e_volta() -> void:
	var h := HistoricoComandos.new()
	var sinais: Array = _contar(h)
	var e: Array = []
	var c: Array = [Anotar.new(e, 1), Anotar.new(e, 2), Anotar.new(e, 3)]
	for cmd in c:
		_confere(h.executar(cmd), "executar devolve true")
	_pilhas(h, e, 3, 0, [1, 2, 3], "três feitos")
	_confere(h.desfazer() == c[2] and c[2].nome == "anotar 3", "desfaz primeiro o último")
	_pilhas(h, e, 2, 1, [1, 2], "um desfeito")
	_confere(h.desfazer() == c[1], "depois o segundo")
	_confere(h.desfazer() == c[0], "depois o primeiro")
	_pilhas(h, e, 0, 3, [], "tudo desfeito")
	_confere(h.desfazer() == null, "nada mais a desfazer")
	_confere(h.refazer() == c[0], "refaz primeiro o primeiro")
	_pilhas(h, e, 1, 2, [1], "um refeito")
	_confere(h.refazer() == c[1], "refaz o segundo")
	_confere(h.refazer() == c[2], "refaz o terceiro")
	_pilhas(h, e, 3, 0, [1, 2, 3], "tudo refeito")
	_confere(h.refazer() == null, "nada mais a refazer")
	_confere(sinais[0] == 9, "um sinal por mudança: %d, esperado 9" % sinais[0])


func _novo_apaga_o_refazer() -> void:
	var h := HistoricoComandos.new()
	var e: Array = []
	for v in [1, 2, 3]:
		h.executar(Anotar.new(e, v))
	h.desfazer()
	h.desfazer()
	h.executar(Anotar.new(e, 4))
	_pilhas(h, e, 2, 0, [1, 4], "comando novo apaga o refazer")
	h.desfazer()
	h.desfazer()
	_pilhas(h, e, 0, 2, [], "volta ao começo")


func _recusados() -> void:
	var h := HistoricoComandos.new()
	var e: Array = []
	h.executar(Anotar.new(e, 1))
	h.executar(Anotar.new(e, 2))
	h.desfazer()
	var sinais: Array = _contar(h)
	_confere(not h.executar(null), "executar null devolve false")
	_confere(not h.executar(Comando.new()), "o Comando base não é aceito")
	var ruim := Anotar.new(e, 3)
	ruim.recusa_aplicar = true
	_confere(not h.executar(ruim), "aplicar recusado devolve false")
	_pilhas(h, e, 1, 1, [1], "recusados não entram nem apagam o refazer")
	_confere(sinais[0] == 0, "recusado não avisa: %d sinais" % sinais[0])
	_confere(h.executar(Anotar.new(e, 4)), "depois da recusa o histórico segue")


## Desfaz até acabar (com teto, para um defeito não prender o teste) e devolve quantos desfez.
func _desfazer_tudo(h: HistoricoComandos) -> int:
	var n: int = 0
	while n < 1000 and h.desfazer() != null:
		n += 1
	return n


func _refazer_tudo(h: HistoricoComandos) -> int:
	var n: int = 0
	while n < 1000 and h.refazer() != null:
		n += 1
	return n


func _limite() -> void:
	_confere(HistoricoComandos.LIMITE == 100, "o limite é 100")
	for total in [99, 100, 101, 105]:
		var h := HistoricoComandos.new()
		var e: Array = []
		for v in total:
			h.executar(Anotar.new(e, v))
		var guardados: int = mini(total, 100)
		_pilhas(h, e, guardados, 0, range(total), "limite, %d comandos" % total)
		_confere(_desfazer_tudo(h) == guardados, "limite, %d comandos: desfaz %d" % [total, guardados])
		_pilhas(h, e, 0, guardados, range(total - guardados), "limite, %d desfeitos: saem os mais velhos" % total)
		_confere(_refazer_tudo(h) == guardados, "limite, %d comandos: refaz %d" % [total, guardados])
		_pilhas(h, e, guardados, 0, range(total), "limite, %d refeitos" % total)

	# Cheio, desfaz um pouco e segue editando.
	var cheio := HistoricoComandos.new()
	var estado: Array = []
	for v in 100:
		cheio.executar(Anotar.new(estado, v))
	for i in 30:
		cheio.desfazer()
	cheio.executar(Anotar.new(estado, 200))
	_confere(cheio.quantos_para_desfazer() == 71 and cheio.quantos_para_refazer() == 0, "limite: novo depois de desfazer")
	for v in range(201, 231):
		cheio.executar(Anotar.new(estado, v))
	_confere(cheio.quantos_para_desfazer() == 100, "limite: volta a parar em 100")


## Guarda um comando cuja única referência fica no histórico.
func _guardar(h: HistoricoComandos, e: Array, v: int) -> WeakRef:
	var c := Anotar.new(e, v)
	h.executar(c)
	return weakref(c)


## Quem sai do histórico (pelo limite, pelo comando novo ou por `limpar`) é liberado: nada fica escondido.
func _solta_memoria() -> void:
	var h := HistoricoComandos.new()
	var e: Array = []
	var velho: WeakRef = _guardar(h, e, 0)
	for v in range(1, 100):
		h.executar(Anotar.new(e, v))
	_confere(velho.get_ref() != null, "memória: o 1º de 100 ainda está guardado")
	h.executar(Anotar.new(e, 100))
	_confere(velho.get_ref() == null, "memória: o que passou do limite é liberado")
	var refazivel: WeakRef = _guardar(h, e, 101)
	h.desfazer()
	_confere(refazivel.get_ref() != null, "memória: o desfeito fica para refazer")
	h.executar(Anotar.new(e, 102))
	_confere(refazivel.get_ref() == null, "memória: o refazer apagado é liberado")
	var ultimo: WeakRef = _guardar(h, e, 103)
	h.limpar()
	_confere(ultimo.get_ref() == null, "memória: limpar libera")


func _falha_ao_desfazer() -> void:
	var h := HistoricoComandos.new()
	var e: Array = []
	var c: Array = [Anotar.new(e, 1), Anotar.new(e, 2), Anotar.new(e, 3)]
	for cmd in c:
		h.executar(cmd)
	h.desfazer()
	c[1].recusa_desfazer = true
	var sinais: Array = _contar(h)
	_confere(h.desfazer() == null, "desfazer que falha devolve null")
	_pilhas(h, e, 1, 1, [1, 2], "o que falhou sai das duas pilhas")
	_confere(sinais[0] == 1, "falha ao desfazer avisa uma vez: %d" % sinais[0])
	_confere(h.desfazer() == c[0], "os anteriores continuam")
	_confere(h.refazer() == c[0], "o refazer continua")
	_confere(h.refazer() == c[2], "sem o que falhou")
	_pilhas(h, e, 2, 0, [2, 1, 3], "depois da falha ao desfazer")


func _falha_ao_refazer() -> void:
	var h := HistoricoComandos.new()
	var e: Array = []
	var c: Array = [Anotar.new(e, 1), Anotar.new(e, 2), Anotar.new(e, 3)]
	for cmd in c:
		h.executar(cmd)
	_desfazer_tudo(h)
	h.refazer()
	c[1].recusa_aplicar = true
	var sinais: Array = _contar(h)
	_confere(h.refazer() == null, "refazer que falha devolve null")
	_pilhas(h, e, 1, 0, [1], "falha ao refazer apaga o refazer")
	_confere(sinais[0] == 1, "falha ao refazer avisa uma vez: %d" % sinais[0])
	_confere(h.desfazer() == c[0], "o desfazer continua")
	_pilhas(h, e, 0, 1, [], "desfeito depois da falha")


func _limpar() -> void:
	var h := HistoricoComandos.new()
	var e: Array = []
	h.executar(Anotar.new(e, 1))
	h.executar(Anotar.new(e, 2))
	h.desfazer()
	var sinais: Array = _contar(h)
	_confere(h.limpar(), "limpar devolve true")
	_pilhas(h, e, 0, 0, [1], "limpar esvazia sem mexer no estado")
	_confere(sinais[0] == 1, "limpar avisa uma vez: %d" % sinais[0])
	h.executar(Anotar.new(e, 3))
	_pilhas(h, e, 1, 0, [1, 3], "depois de limpar funciona")
	h.desfazer()
	sinais[0] = 0
	h.limpar()
	_pilhas(h, e, 0, 0, [1], "limpar só com refazer")
	_confere(sinais[0] == 1, "limpar só com refazer avisa: %d" % sinais[0])


func _reentrada() -> void:
	var h := HistoricoComandos.new()
	var e: Array = []
	h.executar(Anotar.new(e, 1))
	h.executar(Anotar.new(e, 2))
	h.desfazer() # fica um para desfazer e um para refazer
	var intruso := Intrometido.new()
	intruso.historico = h
	var recusado: Array = [false, null, null, false]
	_confere(h.executar(intruso), "o comando que se intromete é aceito")
	_confere(intruso.respostas == [recusado], "de dentro do aplicar tudo é recusado: %s" % [intruso.respostas])
	_pilhas(h, e, 2, 0, [1], "intromissão ao executar")
	h.desfazer()
	_confere(intruso.respostas == [recusado, recusado], "de dentro do desfazer também: %s" % [intruso.respostas])
	_pilhas(h, e, 1, 1, [1], "intromissão ao desfazer")
	h.refazer()
	_confere(intruso.respostas == [recusado, recusado, recusado], "de dentro do refazer também: %s" % [intruso.respostas])
	_pilhas(h, e, 2, 0, [1], "intromissão ao refazer")

	# Ouvinte de `mudou` que tenta mexer no histórico durante o aviso.
	var respostas: Array = []
	var ouvinte := func() -> void: respostas.append([h.executar(Anotar.new(e, 50)), h.desfazer(), h.refazer(), h.limpar()])
	h.mudou.connect(ouvinte)
	h.executar(Anotar.new(e, 4))
	h.desfazer()
	h.refazer()
	h.limpar()
	h.mudou.disconnect(ouvinte)
	_confere(respostas == [recusado, recusado, recusado, recusado], "durante o aviso tudo é recusado: %s" % [respostas])
	_pilhas(h, e, 0, 0, [1, 4], "intromissão durante o aviso")
	_confere(h.executar(Anotar.new(e, 5)), "depois o histórico volta a aceitar")
	intruso.historico = null # desfaz a referência em círculo


## Mais de 4.000 operações sorteadas em rajadas (semente fixa), comparadas passo a passo com um modelo simples.
func _sequencia_longa() -> void:
	var h := HistoricoComandos.new()
	var e: Array = []
	var base: Array = [] # o que já não dá para desfazer
	var feitos: Array = []
	var desfeitos: Array = []
	var sorte := RandomNumberGenerator.new()
	sorte.seed = 1712
	var valor: int = 0
	var passos: int = 0
	var saiu_pelo_limite: int = 0
	while passos < 4000:
		var op: int = sorte.randi_range(0, 99)
		var rajada: int = 1 if op == 99 else sorte.randi_range(1, 40)
		for i in rajada:
			passos += 1
			if op < 55:
				valor += 1
				h.executar(Anotar.new(e, valor))
				feitos.append(valor)
				desfeitos.clear()
				if feitos.size() > 100:
					base.append(feitos.pop_front())
					saiu_pelo_limite += 1
			elif op < 78:
				h.desfazer()
				if not feitos.is_empty():
					desfeitos.append(feitos.pop_back())
			elif op < 99:
				h.refazer()
				if not desfeitos.is_empty():
					feitos.append(desfeitos.pop_back())
			else:
				h.limpar()
				base.append_array(feitos)
				feitos.clear()
				desfeitos.clear()
			if h.quantos_para_desfazer() != feitos.size() or h.quantos_para_refazer() != desfeitos.size() or e != base + feitos:
				_erros.append("sequência sorteada: divergiu no passo %d" % passos)
				return
	_confere(saiu_pelo_limite > 50, "sequência sorteada: o limite quase não entrou (%d)" % saiu_pelo_limite)
