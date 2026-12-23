class_name MalhaEngrenagem
extends RefCounted
## Malha 3D da engrenagem reta (parte 3.1-3): o contorno de `PerfilEngrenagem` extrudado em Z, centrado
## na origem (faces em z = ±largura/2). Metros. Normais planas: cada triângulo tem os seus 3 vértices.
## Entrada inválida (perfil vazio, largura não positiva, NaN ou infinita) devolve null.
##
## Tampas em leque a partir do centro (o contorno todo é visível dali). Nos flancos radiais, abaixo da
## base, o triângulo do leque tem área zero e é pulado.
## Flanco: aresta a→b do contorno anti-horário tem normal para fora (dy, −dx)/|b − a|.
## Godot: a face é vista de frente quando os vértices estão em sentido horário.

## Abaixo disto (seno do ângulo entre os dois raios) o triângulo do leque conta como área zero.
const _SENO_MIN: float = 1e-5


static func gerar(m: float, z: int, largura: float, alfa: float = GeometriaEngrenagem.ANGULO_PADRAO) -> ArrayMesh:
	return extrudar(PerfilEngrenagem.pontos(m, z, alfa), largura)


## Extruda um contorno anti-horário visível do centro (a peça usa também para o destaque, 3.1-4).
static func extrudar(contorno: PackedVector2Array, largura: float) -> ArrayMesh:
	if contorno.is_empty() or not is_finite(largura) or largura <= 0.0:
		return null
	var vertices := PackedVector3Array()
	var normais := PackedVector3Array()
	var h: float = largura / 2.0
	for i in contorno.size():
		var a: Vector2 = contorno[i]
		var b: Vector2 = contorno[(i + 1) % contorno.size()]
		# flanco: um retângulo de dois triângulos
		var d: Vector2 = (b - a).normalized()
		var n := Vector3(d.y, -d.x, 0.0)
		var a1 := Vector3(a.x, a.y, h)
		var b1 := Vector3(b.x, b.y, h)
		var a0 := Vector3(a.x, a.y, -h)
		var b0 := Vector3(b.x, b.y, -h)
		_triangulo(vertices, normais, a1, b1, b0, n)
		_triangulo(vertices, normais, a1, b0, a0, n)
		# tampas
		if a.cross(b) > _SENO_MIN * a.length() * b.length():
			_triangulo(vertices, normais, Vector3(0, 0, h), b1, a1, Vector3.BACK)  # +Z
			_triangulo(vertices, normais, Vector3(0, 0, -h), a0, b0, Vector3.FORWARD)  # −Z
	var dados: Array = []
	dados.resize(Mesh.ARRAY_MAX)
	dados[Mesh.ARRAY_VERTEX] = vertices
	dados[Mesh.ARRAY_NORMAL] = normais
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dados)
	return malha


static func _triangulo(v: PackedVector3Array, nn: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	v.append(a)
	v.append(b)
	v.append(c)
	for i in 3:
		nn.append(n)
