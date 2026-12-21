extends RefCounted
## Check da 2.2-4, sem janela: encaixe do volante no eixo, o eixo levando o volante (com desfazer) e J do conjunto.

var _erros: Array = []
var _lista: ListaPecas
var _selecao: Selecao
var _ligacao: LigacaoHistorico
var _eixo: PecaEixo
var _vol: PecaVolante


func rodar() -> Array:
	_erros = []
	_encaixe()
	_mover()
	_conjunto()
	return _erros


func _confere(ok: bool, texto: String) -> void:
	if not ok:
		_erros.append(texto)


## Eixo (id 1, 50 cm) em (1; 0,5; 0,2) e volante (id 2) no desvio pedido.
func _montar(desvio: Vector3) -> void:
	_lista = ListaPecas.new()
	_eixo = PecaEixo.new()
	_eixo.position = Vector3(1.0, 0.5, 0.2)
	_lista.adicionar(_eixo)
	_vol = PecaVolante.new()
	_vol.position = _eixo.position + desvio
	_lista.adicionar(_vol)


func _encaixe() -> void:
	# [desvio, prende?, texto]
	for c: Array in [
		[Vector3(0.02, 0.0, 0.1), true, "2 cm de lado"], [Vector3(0.0, -0.03, 0.0), true, "no limite de 3 cm"],
		[Vector3(0.031, 0.0, 0.0), false, "3,1 cm"], [Vector3(0.0, 0.0, -0.25), true, "na ponta"],
		[Vector3(0.0, 0.0, 0.26), false, "além da ponta"]]:
		_montar(c[0])
		EncaixeVolante.encaixar(_lista, _vol)
		_confere((_vol.preso_a == 1) == c[1], "encaixe: " + c[2])
		if c[1]:
			var alvo: Vector3 = _eixo.position + Vector3(0.0, 0.0, c[0].z)
			_confere(_vol.position.distance_to(alvo) < 1.0e-6, "alinha só de lado: " + c[2])
		_lista.free()
	_montar(Vector3.ZERO)
	_vol.rotation.x = PI / 2.0
	_confere(EncaixeVolante.eixo_para(_lista, _vol) == 0, "atravessado não encaixa")
	_vol.rotation.x = 0.0
	var outro := PecaEixo.new()
	outro.position = _eixo.position + Vector3(0.02, 0.0, 0.0)
	_lista.adicionar(outro)
	_vol.position.x += 0.015
	_confere(EncaixeVolante.eixo_para(_lista, _vol) == outro.id, "o mais perto ganha")
	_vol.position.x = _eixo.position.x + 0.01
	LigacaoPecas.ligar(_lista, _vol.id, outro.id)
	_confere(EncaixeVolante.eixo_para(_lista, _vol) == outro.id, "no empate fica o de agora")
	_vol.position.x += 1.0
	EncaixeVolante.encaixar(_lista, _vol)
	_confere(_vol.preso_a == 0, "solto longe desprende")
	_lista.free()


func _mover() -> void:
	_montar(Vector3(0.0, 0.0, 0.1))
	LigacaoPecas.ligar(_lista, 2, 1)
	_selecao = Selecao.new(_lista)
	_ligacao = LigacaoHistorico.new(_lista, _selecao)
	_selecao.selecionar(_eixo)
	var inicio: Vector3 = _vol.position
	_ligacao.comecar_gesto()
	for i in 100: # arrasto longo, em passos de 1 cm
		_eixo.position.x += 0.01
		_ligacao.registrar("posicao")
	_confere(_vol.position.distance_to(inicio + Vector3(1.0, 0.0, 0.0)) < 1.0e-5, "volante segue %s" % _vol.position)
	_confere(EncaixeVolante.desalinhados(_lista).is_empty(), "continua alinhado depois do arrasto")
	_confere(_ligacao.historico.quantos_para_desfazer() == 1, "um arrasto, um passo")
	_ligacao.historico.desfazer()
	_confere(_vol.position.distance_to(inicio) < 1.0e-6 and _vol.preso_a == 1, "desfazer volta o volante")
	_ligacao.historico.refazer()
	_confere(_vol.position.distance_to(inicio + Vector3(1.0, 0.0, 0.0)) < 1.0e-5, "refazer leva de novo")
	_ligacao.comecar_gesto()
	_eixo.rotation.z = PI / 2.0
	_ligacao.registrar("rotacao")
	_confere(absf(_vol.rotation.z - PI / 2.0) < 1.0e-6, "gira junto")
	_ligacao.historico.desfazer()
	_confere(absf(_vol.rotation.z) < 1.0e-6, "desfazer o giro")
	# Mover o volante não leva o eixo.
	var do_eixo: Vector3 = _eixo.position
	_selecao.selecionar(_vol)
	_vol.position.z -= 0.05
	_ligacao.registrar("posicao")
	_confere(_eixo.position == do_eixo, "o volante não leva o eixo")
	_vol.position.y += 0.5
	_confere(EncaixeVolante.desalinhados(_lista).size() == 1, "volante fora da linha é desalinhado")
	_vol.position.y -= 0.5
	_eixo.comprimento = 0.05
	_confere(EncaixeVolante.desalinhados(_lista).size() == 1, "eixo encurtado desalinha")
	_selecao.limpar()
	_lista.free()


## Contas de caderno: eixo 2 kg, r 12,5 mm: J = 0,00015625. Volante 10 kg, r 20 cm: J = 0,2.
func _conjunto() -> void:
	_montar(Vector3.ZERO)
	_eixo.definir_massa_manual(2.0)
	_vol.definir_massa_manual(10.0)
	_vol.raio = 0.2
	_confere(absf(EncaixeVolante.j_conjunto(_lista, _eixo) - 0.00015625) < 1.0e-9, "sem volante preso: só o eixo")
	LigacaoPecas.ligar(_lista, 2, 1)
	_confere(absf(EncaixeVolante.j_conjunto(_lista, _eixo) - 0.20015625) < 1.0e-8, "eixo + 1 volante")
	var segundo := PecaVolante.new()
	segundo.position = _eixo.position
	segundo.definir_massa_manual(10.0)
	segundo.raio = 0.2
	_lista.adicionar(segundo)
	LigacaoPecas.ligar(_lista, segundo.id, 1)
	_confere(absf(EncaixeVolante.j_conjunto(_lista, _eixo) - 0.40015625) < 1.0e-8, "eixo + 2 volantes")
	var selecao := Selecao.new(_lista)
	var campos := CamposInercia.new(selecao)
	selecao.selecionar(_eixo)
	campos.atualizar()
	_confere(campos.visible and campos.campo_conjunto().visible and not campos.campo_j().visible, "painel do eixo")
	_confere(absf(campos.campo_conjunto().valor_si() - 0.40015625) < 1.0e-8, "valor no painel do eixo")
	selecao.selecionar(segundo)
	campos.atualizar()
	_confere(campos.campo_conjunto().visible and campos.campo_j().visible, "painel do volante preso")
	LigacaoPecas.ligar(_lista, segundo.id, 0)
	campos.atualizar()
	_confere(not campos.campo_conjunto().visible and campos.campo_j().visible, "painel do volante solto")
	var copia := ListaPecas.new()
	_confere(copia.carregar(_lista.dados()) == "" and copia.por_id(2).preso_a == 1, "salvar e abrir")
	selecao.limpar()
	campos.free()
	copia.free()
	_lista.free()
