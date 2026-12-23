class_name AvisoEngrenamento
extends Label
## Aviso na tela (parte 3.2-4): texto e cor do engrenamento da engrenagem selecionada com a mais próxima.
## “Mais próxima” = a outra engrenagem de centro mais perto, em 3D (empate: a primeira da lista).
## Esconde se a seleção não é engrenagem, se não há outra ou se `Engrenamento.resultado` dá "".

const COR_ENGRENADA: Color = Color(0.05, 0.42, 0.13) # verde (escuro: o fundo do painel é claro)
const COR_LONGE: Color = Color(0.58, 0.34, 0.0) # âmbar
const COR_ERRO: Color = Color(0.75, 0.07, 0.07) # vermelho: sobreposta e módulos diferentes

var _selecao: Selecao
var _lista: ListaPecas
var _resultado: String = ""


func _init(selecao: Selecao = null, lista: ListaPecas = null) -> void:
	_selecao = selecao
	_lista = lista
	name = "AvisoEngrenamento"
	visible = false
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	custom_minimum_size.x = PainelPropriedades.LARGURA - 2.0 * PainelPropriedades.MARGEM
	add_theme_font_size_override("font_size", 15)


func _process(_delta: float) -> void:
	atualizar()


## Só mexe no texto e na cor quando mudam.
func atualizar() -> void:
	var g: PecaEngrenagem = null if _selecao == null else _selecao.peca() as PecaEngrenagem
	var outra: PecaEngrenagem = mais_proxima(_lista, g)
	var r: String = "" if outra == null else Engrenamento.resultado(roda_de(g), roda_de(outra))
	var novo: String = "" if outra == null else frase(r, outra.nome)
	if text != novo:
		text = novo
	visible = novo != ""
	if r != _resultado:
		_resultado = r
		add_theme_color_override("font_color", cor(r))


static func mais_proxima(lista: ListaPecas, g: PecaEngrenagem) -> PecaEngrenagem:
	if lista == null or g == null:
		return null
	var melhor: PecaEngrenagem = null
	var melhor_d: float = INF
	var centro: Vector3 = g.centro_no_mundo()
	for p in lista.todas():
		var outra := p as PecaEngrenagem
		if outra == null or outra == g:
			continue
		var d: float = centro.distance_to(outra.centro_no_mundo())
		if d < melhor_d:
			melhor_d = d
			melhor = outra
	return melhor


static func roda_de(g: PecaEngrenagem) -> Engrenamento.Roda:
	var t: Transform3D = g.transform_no_mundo()
	return Engrenamento.Roda.new(t.origin, t.basis.z, g.modulo, g.dentes, g.angulo_pressao, g.largura)


static func frase(resultado: String, nome_da_outra: String) -> String:
	var quem: String = nome_da_outra if nome_da_outra != "" else "outra engrenagem"
	match resultado:
		Engrenamento.ENGRENADA:
			return "Engrenada com %s" % quem
		Engrenamento.LONGE:
			return "Longe de %s" % quem
		Engrenamento.SOBREPOSTA:
			return "Sobreposta com %s" % quem
		Engrenamento.MODULOS_DIFERENTES:
			return "Módulos diferentes: %s" % quem
	return ""


static func cor(resultado: String) -> Color:
	match resultado:
		Engrenamento.ENGRENADA:
			return COR_ENGRENADA
		Engrenamento.LONGE:
			return COR_LONGE
	return COR_ERRO
