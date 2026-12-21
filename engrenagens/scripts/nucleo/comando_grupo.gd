class_name ComandoGrupo
extends Comando
## Vários comandos num passo só (parte 2.1-4): o primeiro e o que veio em consequência (`HistoricoComandos.anexar`).
## Refaz na ordem e desfaz ao contrário; se um falhar, os já feitos voltam. Leva o nome do primeiro.

var _passos: Array[Comando] = []


func _init(primeiro: Comando) -> void:
	nome = primeiro.nome
	_passos = [primeiro]


func somar(comando: Comando) -> void:
	_passos.append(comando)


func aplicar() -> bool:
	for i in _passos.size():
		if not _passos[i].aplicar():
			for j in range(i - 1, -1, -1):
				_passos[j].desfazer()
			return false
	return true


func desfazer() -> bool:
	for i in range(_passos.size() - 1, -1, -1):
		if not _passos[i].desfazer():
			for j in range(i + 1, _passos.size()):
				_passos[j].aplicar()
			return false
	return true
