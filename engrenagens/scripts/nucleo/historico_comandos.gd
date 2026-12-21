class_name HistoricoComandos
extends RefCounted
## Pilhas de desfazer e refazer (parte 1.7-1), sem Node. A edição passa por `executar`, que aplica o comando e o
## guarda; `desfazer` e `refazer` o passam de uma pilha para a outra. Ficam no máximo `LIMITE` passos (o mais velho
## sai). Um comando novo apaga o que havia para refazer.
## Enquanto um comando roda, e durante o sinal `mudou`, o histórico não muda: assim um campo do painel que reaja à
## própria mudança não entra como edição nova nem apaga o refazer.

## Emitido quando as pilhas mudam (para ligar e desligar botões).
signal mudou

const LIMITE: int = 100

var _feitos: Array[Comando] = [] # o último é o próximo a desfazer
var _desfeitos: Array[Comando] = [] # o último é o próximo a refazer
var _ocupado: bool = false


## Aplica e guarda. Devolve false, sem guardar nada, se o comando é nulo, se `aplicar` recusou ou se outro está rodando.
func executar(comando: Comando) -> bool:
	if _ocupado or comando == null:
		return false
	_ocupado = true
	var ok: bool = comando.aplicar()
	if ok:
		_feitos.append(comando)
		if _feitos.size() > LIMITE:
			_feitos.pop_front()
		_desfeitos.clear()
		mudou.emit()
	_ocupado = false
	return ok


## Desfaz o último passo e devolve o comando (para o texto na tela); null se não há o que desfazer.
## Um comando que não consegue desfazer sai do histórico (devolve null), para não travar os anteriores.
func desfazer() -> Comando:
	if _ocupado or _feitos.is_empty():
		return null
	_ocupado = true
	var comando: Comando = _feitos.pop_back()
	var ok: bool = comando.desfazer()
	if ok:
		_desfeitos.append(comando)
	mudou.emit()
	_ocupado = false
	return comando if ok else null


## Refaz o último desfeito e devolve o comando; null se não há o que refazer.
## Se ele não consegue reaplicar, o refazer inteiro é apagado (os de depois dependiam dele).
func refazer() -> Comando:
	if _ocupado or _desfeitos.is_empty():
		return null
	_ocupado = true
	var comando: Comando = _desfeitos.pop_back()
	var ok: bool = comando.aplicar()
	if ok:
		_feitos.append(comando)
	else:
		_desfeitos.clear()
	mudou.emit()
	_ocupado = false
	return comando if ok else null


## Esvazia as duas pilhas sem mexer nas peças (projeto novo ou carregado). Devolve false se um comando está rodando.
func limpar() -> bool:
	if _ocupado:
		return false
	if _feitos.is_empty() and _desfeitos.is_empty():
		return true
	_ocupado = true
	_feitos.clear()
	_desfeitos.clear()
	mudou.emit()
	_ocupado = false
	return true


func pode_desfazer() -> bool:
	return not _feitos.is_empty()


func pode_refazer() -> bool:
	return not _desfeitos.is_empty()


func quantos_para_desfazer() -> int:
	return _feitos.size()


func quantos_para_refazer() -> int:
	return _desfeitos.size()
