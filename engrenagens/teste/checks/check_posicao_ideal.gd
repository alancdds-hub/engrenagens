extends RefCounted
## Check de `EncaixeDentes.posicao_ideal` (3.3-1).
## Caderno: m = 2 mm, z = 20 (fixa) e 40 (arrastada) → a = 60 mm.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_caderno()
	_inclinada()
	_sem_posicao()
	return _erros


func _caderno() -> void:
	var o: Vector3 = Vector3.ZERO
	var z: Vector3 = Vector3.BACK
	_ponto(o, z, Vector3(0.1, 0.0, 0.0), Vector3(0.06, 0.0, 0.0), "longe, puxa para perto")
	_ponto(o, z, Vector3(0.01, 0.0, 0.0), Vector3(0.06, 0.0, 0.0), "sobreposta, empurra para fora")
	_ponto(o, z, Vector3(0.0, -0.2, 0.0), Vector3(0.0, -0.06, 0.0), "lado de baixo")
	_ponto(o, z, Vector3(0.03, 0.04, 0.02), Vector3(0.036, 0.048, 0.0), "3-4-5 fora do plano")
	# Eixo X, centro fora da origem: só a parte Z do deslocamento decide o lado.
	var c: Vector3 = Vector3(1.0, 2.0, 3.0)
	_ponto(c, Vector3.RIGHT, Vector3(1.5, 2.0, 3.01), Vector3(1.0, 2.0, 3.06), "eixo X")
	_ponto(c, Vector3(-5.0, 0.0, 0.0), Vector3(1.5, 2.0, 3.01), Vector3(1.0, 2.0, 3.06), "eixo invertido, módulo 5")


## Eixo (1,1,1): a resposta tem de sair engrenada, no plano da fixa e do mesmo lado.
func _inclinada() -> void:
	var c: Vector3 = Vector3(0.4, -0.2, 0.7)
	var n: Vector3 = Vector3.ONE
	var arrastada: Vector3 = c + Vector3(0.09, -0.02, 0.01)
	var p: Vector3 = EncaixeDentes.posicao_ideal(c, n, arrastada, 0.002, 20, 40)
	var fixa: Engrenamento.Roda = Engrenamento.Roda.new(c, n, 0.002, 20, deg_to_rad(20.0), 0.01)
	var movida: Engrenamento.Roda = Engrenamento.Roda.new(p, n, 0.002, 40, deg_to_rad(20.0), 0.01)
	if Engrenamento.resultado(fixa, movida) != Engrenamento.ENGRENADA:
		_erros.append("inclinada: não engrenou (%s)" % p)
	if absf(Engrenamento.distancia_no_plano(c, p, n) - 0.06) > 1e-6 or Engrenamento.deslocamento_axial(c, p, n) > 1e-6:
		_erros.append("inclinada: distância ou plano errado (%s)" % p)
	if (p - c).dot(arrastada - c) <= 0.0:
		_erros.append("inclinada: lado trocado (%s)" % p)


func _sem_posicao() -> void:
	var o: Vector3 = Vector3.ZERO
	var z: Vector3 = Vector3.BACK
	var x: Vector3 = Vector3(0.1, 0.0, 0.0)
	var casos: Array = [
		[o, z, o, 0.002, 20, 40, "mesmo centro"],
		[o, z, Vector3(0.0, 0.0, 0.3), 0.002, 20, 40, "só no eixo"],
		[o, Vector3.ONE, Vector3(0.3, 0.3, 0.3), 0.002, 20, 40, "eixo inclinado, só no eixo"],
		[o, Vector3.ZERO, x, 0.002, 20, 40, "eixo nulo"],
		[Vector3(NAN, 0.0, 0.0), z, x, 0.002, 20, 40, "centro NaN"],
		[o, z, Vector3(INF, 0.0, 0.0), 0.002, 20, 40, "arrasto infinito"],
		[o, z, x, 0.0, 20, 40, "módulo zero"],
		[o, z, x, 0.002, 5, 40, "5 dentes"],
		[o, z, x, 0.002, 20, 201, "201 dentes"],
	]
	for k in casos:
		var p: Vector3 = EncaixeDentes.posicao_ideal(k[0], k[1], k[2], k[3], k[4], k[5])
		if p.is_finite():
			_erros.append("%s: devia não ter posição, veio %s" % [k[6], p])


func _ponto(centro: Vector3, eixo: Vector3, arrastada: Vector3, esperado: Vector3, nome: String) -> void:
	var p: Vector3 = EncaixeDentes.posicao_ideal(centro, eixo, arrastada, 0.002, 20, 40)
	if not p.is_finite() or p.distance_to(esperado) > 1e-6:
		_erros.append("%s: esperado %s, veio %s" % [nome, esperado, p])
