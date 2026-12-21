class_name LigacaoHistorico
extends RefCounted
## Liga o `HistoricoComandos` às edições do jogo (parte 1.7-4). Guarda uma foto (`Peca.dados()`) da peça selecionada:
## quem edita muda a peça e chama `registrar(campo)`, que faz o comando da diferença entre a foto e agora. A foto é
## refeita ao trocar a seleção e a cada mudança do histórico. Sem diferença (valor recusado ou igual), nada entra.
## Os campos do painel são ouvidos por `ligar_painel` (depois do próprio painel, que já mudou a peça).

var historico: HistoricoComandos = HistoricoComandos.new()

var _lista: ListaPecas
var _selecao: Selecao
var _foto: Dictionary = {}


func _init(lista: ListaPecas, selecao: Selecao) -> void:
	_lista = lista
	_selecao = selecao
	_selecao.mudou.connect(_ao_mudar_selecao)
	historico.mudou.connect(fotografar)
	fotografar()


func ligar_painel(painel: PainelPropriedades) -> void:
	painel.campo_nome().mudou.connect(_ao_mudar_campo.bind("nome"))
	for eixo in 3:
		painel.campos_posicao().campo_eixo(eixo).mudou.connect(_ao_mudar_campo.bind("posicao"))
	painel.campos_posicao().campo_giro().mudou.connect(_ao_mudar_campo.bind("rotacao"))
	painel.campos_cilindro().campo_raio().mudou.connect(_ao_mudar_campo.bind("raio"))
	painel.campos_cilindro().campo_comprimento().mudou.connect(_ao_mudar_campo.bind("comprimento"))
	painel.campos_material().mudou.connect(_ao_mudar_material)
	painel.campos_mancal().mudou.connect(_editar)


func fotografar() -> void:
	var p: Peca = _selecao.peca()
	_foto = {} if p == null else p.dados().duplicate(true)


## Começo de um arrasto ou giro: o que vier até o próximo gesto ou edição é um passo só.
func comecar_gesto() -> void:
	historico.fechar_passo()
	fotografar()


## A peça selecionada já mudou: guarda o passo. Chamadas seguidas do mesmo campo se juntam até `fechar_passo`.
func registrar(campo: String) -> bool:
	var p: Peca = _selecao.peca()
	if p == null:
		return false
	var comando: Comando
	if p is PecaEixo and (campo == "posicao" or campo == "rotacao"):
		comando = ComandoMoverEixo.new(_lista, p as PecaEixo, campo, _foto) # leva os volantes (2.2-4)
	else:
		comando = ComandoMudarPropriedade.new(_lista, p, campo, _foto)
	var ok: bool = historico.executar(comando)
	fotografar()
	return ok


## Peça que já entrou na lista (colada).
func registrar_criada(p: Peca) -> bool:
	historico.fechar_passo()
	return historico.executar(ComandoCriarPeca.new(_lista, p))


## Solta a seleção (o nó vai sumir) e exclui pelo histórico.
func excluir(p: Peca) -> bool:
	var comando := ComandoExcluirPeca.new(_lista, p)
	_selecao.limpar()
	historico.fechar_passo()
	return historico.executar(comando)


## Campo confirmado: sempre um passo sozinho.
func _editar(campo: String) -> void:
	historico.fechar_passo()
	registrar(campo)
	historico.fechar_passo()


func _ao_mudar_campo(_valor: Variant, campo: String) -> void:
	_editar(campo)


## Lista de materiais, campo de massa e caixa "Massa automática" avisam pelo mesmo sinal.
func _ao_mudar_material() -> void:
	var p: Peca = _selecao.peca()
	if p != null:
		_editar("material" if _foto.get("material") != p.material else "massa")


func _ao_mudar_selecao() -> void:
	historico.fechar_passo()
	fotografar()
