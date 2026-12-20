extends RefCounted
## Check da 1.5-3 (parte B): `CamposPosicao` e a ligação no `PainelPropriedades`, sem janela. O foco de verdade e a cena
## principal ficam em `integracao_campos.gd`.
## Confere: os campos mostram a peça (X, Y, Z, giro); digitar move só o eixo digitado ("2,5", "25 cm"); encaixe no
## passo (1 cm padrão, 5 cm, 0 = livre) vale também para o digitado e o campo mostra o valor já encaixado; limite de
## ±10.000 m recusado sem mover; giro em graus vira rad normalizado (270° = -90°, ±180° = +180°) com encaixe de 5°
## ou de outro passo; X e Y da rotação nunca mudam; passos: aceitam 0, recusam negativo e acima do máximo, avisam por
## sinal; só a peça selecionada muda; sem seleção nada quebra; `atualizar` copia a peça sem emitir nada; painel:
## nome pelo campo, aviso de recusa, passos chegam ao `Manipulador`.

const GRAU: float = PI / 180.0
const FOLGA: float = 1.0e-6

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_mostra_a_peca()
	_posicao_digitada()
	_encaixe_e_passos()
	_limites_e_recusas()
	_giro()
	_passos_dos_campos()
	_so_a_selecionada()
	_painel()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float) -> bool:
	return absf(a - b) <= FOLGA


func _montar(n: int = 1) -> Array:
	var lista := ListaPecas.new()
	var sel := Selecao.new(lista)
	for i in n:
		lista.adicionar(PecaCilindro.new())
	sel.selecionar(lista.todas()[0])
	return [lista, sel]


func _mostra_a_peca() -> void:
	var m: Array = _montar()
	var p: Peca = m[1].peca()
	p.position = Vector3(1.5, 2.0, -0.25)
	p.rotation = Vector3(0, 0, 90.0 * GRAU)
	var c := CamposPosicao.new(m[1])
	var avisos: Array = []
	c.invalido.connect(func(t: String) -> void: avisos.append(t))
	c.atualizar()
	_confere(_perto(c.campo_eixo(0).valor_si(), 1.5), "X deveria mostrar 1,5 m")
	_confere(_perto(c.campo_eixo(1).valor_si(), 2.0), "Y deveria mostrar 2 m")
	_confere(_perto(c.campo_eixo(2).valor_si(), -0.25), "Z deveria mostrar -0,25 m")
	_confere(_perto(c.campo_giro().valor_si(), 90.0 * GRAU), "o giro deveria mostrar 90°")
	_confere(c.campo_eixo(2).texto() == "-0,25 m", "Z deveria aparecer como \"-0,25 m\", apareceu \"%s\"" % c.campo_eixo(2).texto())
	_confere(c.campo_giro().texto() == "90 °", "giro deveria aparecer como \"90 °\", apareceu \"%s\"" % c.campo_giro().texto())
	p.position = Vector3(3, 0, 0)
	c.atualizar()
	_confere(_perto(c.campo_eixo(0).valor_si(), 3.0), "depois de mover a peça por fora, atualizar deveria copiar")
	_confere(avisos.is_empty() and p.position == Vector3(3, 0, 0), "atualizar não deveria avisar nem mexer na peça")
	c.free()
	m[0].free()


func _posicao_digitada() -> void:
	var m: Array = _montar()
	var p: Peca = m[1].peca()
	p.position = Vector3(1, 2, 3)
	var c := CamposPosicao.new(m[1])
	c.atualizar()
	_confere(c.campo_eixo(0).digitar("2,5"), "digitar 2,5 em X deveria ser aceito")
	_confere(_perto(p.position.x, 2.5) and _perto(p.position.y, 2.0) and _perto(p.position.z, 3.0), "X = 2,5 sem mexer em Y e Z, ficou " + str(p.position))
	_confere(c.campo_eixo(1).digitar("25 cm"), "digitar 25 cm em Y deveria ser aceito")
	_confere(_perto(p.position.y, 0.25), "25 cm em Y = 0,25 m, ficou %s" % p.position.y)
	_confere(c.campo_eixo(2).digitar("-1,5"), "digitar -1,5 em Z deveria ser aceito")
	_confere(_perto(p.position.z, -1.5) and _perto(p.position.x, 2.5), "Z = -1,5 sem mexer em X")
	c.free()
	m[0].free()


func _encaixe_e_passos() -> void:
	var m: Array = _montar()
	var p: Peca = m[1].peca()
	var c := CamposPosicao.new(m[1])
	_confere(_perto(c.passo_posicao(), 0.01) and _perto(c.passo_angulo(), 5.0 * GRAU), "passos padrão: 1 cm e 5°")
	c.campo_eixo(0).digitar("1,234")
	_confere(_perto(p.position.x, 1.23), "1,234 com passo de 1 cm deveria virar 1,23, ficou %s" % p.position.x)
	_confere(c.campo_eixo(0).texto() == "1,23 m", "o campo deveria mostrar o valor já encaixado, mostrou \"%s\"" % c.campo_eixo(0).texto())
	c.campo_passo_posicao().digitar("5 cm")
	_confere(_perto(c.passo_posicao(), 0.05), "passo de 5 cm deveria valer 0,05 m")
	c.campo_eixo(0).digitar("1,234")
	_confere(_perto(p.position.x, 1.25), "1,234 com passo de 5 cm deveria virar 1,25, ficou %s" % p.position.x)
	c.campo_passo_posicao().digitar("0")
	_confere(c.passo_posicao() == 0.0, "passo 0 deveria ser aceito (sem encaixe)")
	c.campo_eixo(0).digitar("1,234")
	_confere(_perto(p.position.x, 1.234), "passo 0: 1,234 deveria ficar 1,234, ficou %s" % p.position.x)
	c.campo_eixo(1).digitar("-0,004")
	_confere(_perto(p.position.y, -0.004), "passo 0: -0,004 deveria ficar -0,004")
	c.free()
	m[0].free()


func _limites_e_recusas() -> void:
	var m: Array = _montar()
	var p: Peca = m[1].peca()
	p.position = Vector3(1, 1, 1)
	var c := CamposPosicao.new(m[1])
	var avisos: Array = []
	c.invalido.connect(func(t: String) -> void: avisos.append(t))
	c.atualizar()
	_confere(not c.campo_eixo(0).digitar("10001"), "10.001 m deveria ser recusado")
	_confere(p.position == Vector3(1, 1, 1), "recusado não pode mover a peça, ficou " + str(p.position))
	_confere(c.campo_eixo(0).digitar("10000"), "10.000 m (o limite) deveria passar")
	_confere(not c.campo_eixo(1).digitar("abc"), "texto inválido deveria ser recusado")
	_confere(not c.campo_eixo(2).digitar("5 kg"), "unidade de outra grandeza deveria ser recusada")
	_confere(not c.campo_eixo(2).digitar(""), "campo vazio deveria ser recusado")
	_confere(avisos.size() == 4, "deveria haver 4 avisos de recusa, houve %d" % avisos.size())
	_confere(_perto(p.position.x, 10000.0) and _perto(p.position.y, 1.0) and _perto(p.position.z, 1.0), "só o X aceito deveria ter mudado")
	c.free()
	m[0].free()


func _giro() -> void:
	var m: Array = _montar()
	var p: Peca = m[1].peca()
	var c := CamposPosicao.new(m[1])
	c.campo_giro().digitar("90")
	_confere(_perto(p.rotation.z, PI / 2.0), "90° deveria dar PI/2, deu %s" % p.rotation.z)
	c.campo_giro().digitar("92")
	_confere(_perto(p.rotation.z, PI / 2.0), "92° com passo de 5° deveria virar 90°, deu %s" % (p.rotation.z / GRAU))
	c.campo_giro().digitar("270")
	_confere(_perto(p.rotation.z, -PI / 2.0), "270° deveria virar -90° (normalizado), deu %s°" % (p.rotation.z / GRAU))
	c.campo_giro().digitar("180")
	_confere(_perto(p.rotation.z, PI), "180° deveria ficar +180°")
	c.campo_giro().digitar("-180")
	_confere(_perto(p.rotation.z, PI), "-180° deveria virar +180°")
	c.campo_giro().digitar("720")
	_confere(_perto(p.rotation.z, 0.0), "720° deveria virar 0°, deu %s°" % (p.rotation.z / GRAU))
	c.campo_passo_angulo().digitar("0")
	c.campo_giro().digitar("33,3")
	_confere(_perto(p.rotation.z, 33.3 * GRAU), "passo 0: 33,3° deveria ficar 33,3°, deu %s°" % (p.rotation.z / GRAU))
	_confere(p.rotation.x == 0.0 and p.rotation.y == 0.0, "o giro em Z não pode mexer em X e Y da rotação")
	_confere(c.campo_giro().texto() == "33,3 °", "o campo deveria mostrar \"33,3 °\", mostrou \"%s\"" % c.campo_giro().texto())
	_confere(not c.campo_giro().digitar("5000 rad"), "unidade de outra grandeza no giro deveria ser recusada")
	c.free()
	m[0].free()


func _passos_dos_campos() -> void:
	var m: Array = _montar()
	var c := CamposPosicao.new(m[1])
	var pos: Array = []
	var ang: Array = []
	c.passo_posicao_mudou.connect(func(v: float) -> void: pos.append(v))
	c.passo_angulo_mudou.connect(func(v: float) -> void: ang.append(v))
	_confere(c.campo_passo_posicao().digitar("2"), "passo de posição 2 cm deveria passar")
	_confere(c.campo_passo_angulo().digitar("15"), "passo de giro 15° deveria passar")
	_confere(pos.size() == 1 and _perto(pos[0], 0.02), "sinal do passo de posição deveria trazer 0,02 m, trouxe " + str(pos))
	_confere(ang.size() == 1 and _perto(ang[0], 15.0 * GRAU), "sinal do passo de giro deveria trazer 15°")
	_confere(not c.campo_passo_posicao().digitar("-1"), "passo de posição negativo deveria ser recusado")
	_confere(not c.campo_passo_posicao().digitar("101 cm"), "passo de posição acima de 1 m deveria ser recusado")
	_confere(not c.campo_passo_angulo().digitar("181"), "passo de giro acima de 180° deveria ser recusado")
	_confere(c.campo_passo_angulo().digitar("180"), "passo de giro de 180° (o máximo) deveria passar")
	_confere(_perto(c.passo_posicao(), 0.02), "recusar não pode mudar o passo vigente")
	c.free()
	m[0].free()


func _so_a_selecionada() -> void:
	var m: Array = _montar(2)
	var a: Peca = m[0].todas()[0]
	var b: Peca = m[0].todas()[1]
	a.position = Vector3(1, 1, 1)
	b.position = Vector3(5, 5, 5)
	var c := CamposPosicao.new(m[1])
	c.atualizar()
	c.campo_eixo(0).digitar("2")
	_confere(_perto(a.position.x, 2.0) and b.position == Vector3(5, 5, 5), "só a peça selecionada deveria mudar")
	m[1].selecionar(b)
	c.atualizar()
	_confere(_perto(c.campo_eixo(0).valor_si(), 5.0), "trocar a seleção e atualizar deveria mostrar a outra peça")
	c.campo_giro().digitar("45")
	_confere(_perto(b.rotation.z, 45.0 * GRAU) and a.rotation.z == 0.0, "o giro deveria ir só para a peça B")
	m[1].limpar()
	var ok: bool = c.campo_eixo(1).digitar("9")
	_confere(ok and _perto(a.position.y, 1.0) and _perto(b.position.y, 5.0), "sem seleção, digitar não pode mexer em peça nenhuma nem quebrar")
	c.free()
	m[0].free()


func _painel() -> void:
	var m: Array = _montar()
	var p: Peca = m[1].peca()
	var man := Manipulador.new(m[1])
	var painel := PainelPropriedades.new(m[1], man)
	painel.atualizar()
	_confere(painel.campo_nome().texto() == p.nome, "o campo de nome deveria mostrar o nome da peça")
	painel.campo_nome().digitar("Eixo 1")
	_confere(p.nome == "Eixo 1", "digitar no campo de nome deveria renomear a peça, ficou \"%s\"" % p.nome)
	painel.atualizar()
	_confere(painel.texto_nome() == "Eixo 1", "o título do painel deveria acompanhar o novo nome")
	painel.campo_nome().digitar("   ")
	_confere(p.nome == "Eixo 1" and painel.texto_aviso() != "", "nome vazio: a peça fica como está e o painel avisa")
	painel.campos_posicao().campo_eixo(0).digitar("99999")
	_confere(painel.texto_aviso().contains("limite"), "recusa de posição deveria aparecer no aviso, apareceu \"%s\"" % painel.texto_aviso())
	painel.campos_posicao().campo_passo_posicao().digitar("5 cm")
	_confere(_perto(man.passo_posicao, 0.05) and painel.texto_aviso() == "", "o passo digitado deveria chegar ao Manipulador e limpar o aviso")
	painel.campos_posicao().campo_passo_angulo().digitar("0")
	_confere(man.passo_angulo == 0.0, "passo de giro 0 deveria chegar ao Manipulador")
	painel.campos_posicao().campo_passo_posicao().digitar("-3")
	m[1].limpar()
	_confere(painel.texto_aviso() == "", "trocar a seleção deveria limpar o aviso")
	painel.free()
	man.free()
	m[0].free()
