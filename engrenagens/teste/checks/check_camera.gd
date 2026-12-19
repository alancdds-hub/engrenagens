extends RefCounted
## Check da parte 0.4: matemática da câmera orbital (sem janela). Respostas de caderno, tolerância 0,1%
## (valores que valem 0 usam tolerância absoluta de 1e-6).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_posicao_e_orientacao()
	_limites_e_zoom()
	_tamanho_ortogonal_e_deslocamento()
	_enquadrar()
	_vistas()
	_camera_completa()
	return _erros


func _perto(valor: float, esperado: float, nome: String) -> void:
	var tol: float = maxf(0.001 * absf(esperado), 1.0e-6)
	if absf(valor - esperado) > tol:
		_erros.append("%s: veio %s, esperado %s" % [nome, valor, esperado])


func _perto_v(v: Vector3, esperado: Vector3, nome: String) -> void:
	_perto(v.x, esperado.x, nome + " x")
	_perto(v.y, esperado.y, nome + " y")
	_perto(v.z, esperado.z, nome + " z")


func _verdade(cond: bool, nome: String) -> void:
	if not cond:
		_erros.append(nome)


func _posicao_e_orientacao() -> void:
	var o := Vector3.ZERO
	# Frente: câmera em +Z. Lado: câmera em +X. Topo: câmera em +Y.
	_perto_v(CameraOrbital.posicao(o, 0.0, 0.0, 4.0), Vector3(0, 0, 4), "posicao frente")
	_perto_v(CameraOrbital.posicao(o, PI / 2.0, 0.0, 4.0), Vector3(4, 0, 0), "posicao lado")
	_perto_v(CameraOrbital.posicao(o, 0.0, PI / 2.0, 4.0), Vector3(0, 4, 0), "posicao topo")
	# 30° de elevação a 2 m: altura 2*sen30 = 1, afastamento 2*cos30 = 1,7320508
	_perto_v(CameraOrbital.posicao(o, 0.0, PI / 6.0, 2.0), Vector3(0, 1, 1.7320508), "posicao el 30")
	_perto_v(CameraOrbital.posicao(o, PI / 2.0, PI / 6.0, 2.0), Vector3(1.7320508, 1, 0), "posicao az 90 el 30")
	_perto_v(CameraOrbital.posicao(Vector3(1, 2, 3), PI, 0.0, 5.0), Vector3(1, 2, -2), "posicao atras com alvo deslocado")

	# A câmera olha para o alvo, a distância é a pedida, a base é ortonormal e nunca fica de cabeça para baixo.
	var alvo := Vector3(0.5, 0.4, 0.5)
	var n: int = 0
	for az_graus in [-170.0, -90.0, -35.0, 0.0, 35.0, 90.0, 135.0, 180.0]:
		for el_graus in [-89.0, -45.0, 0.0, 25.0, 60.0, 89.0]:
			var az: float = deg_to_rad(az_graus)
			var el: float = deg_to_rad(el_graus)
			var b: Basis = CameraOrbital.orientacao(az, el)
			var p: Vector3 = CameraOrbital.posicao(alvo, az, el, 3.0)
			var nome: String = "az %s el %s" % [az_graus, el_graus]
			_perto((p - alvo).length(), 3.0, "distancia " + nome)
			_perto_v(-b.z, (alvo - p) / 3.0, "olha para o alvo " + nome)
			_perto(b.x.dot(b.y), 0.0, "x.y " + nome)
			_perto(b.x.dot(b.z), 0.0, "x.z " + nome)
			_perto(b.y.dot(b.z), 0.0, "y.z " + nome)
			_perto(b.x.length(), 1.0, "|x| " + nome)
			_verdade(b.y.y > 0.0, "de cabeca para baixo em " + nome)
			n += 1
	_verdade(n == 48, "laco de angulos incompleto")
	# No topo, o alto da tela é -Z (a frente fica embaixo) e a direita da tela é +X.
	var topo: Basis = CameraOrbital.orientacao(0.0, PI / 2.0)
	_perto_v(topo.y, Vector3(0, 0, -1), "topo: alto da tela")
	_perto_v(topo.x, Vector3(1, 0, 0), "topo: direita da tela")
	var frente: Basis = CameraOrbital.orientacao(0.0, 0.0)
	_perto_v(frente.y, Vector3(0, 1, 0), "frente: alto da tela")
	_perto_v(frente.x, Vector3(1, 0, 0), "frente: direita da tela")


func _limites_e_zoom() -> void:
	_perto(CameraOrbital.limitar_elevacao(2.0), deg_to_rad(89.0), "elevacao limite alto")
	_perto(CameraOrbital.limitar_elevacao(-2.0), -deg_to_rad(89.0), "elevacao limite baixo")
	_perto(CameraOrbital.limitar_elevacao(0.3), 0.3, "elevacao dentro do limite")
	_perto(CameraOrbital.limitar_distancia(0.0), CameraOrbital.DIST_MIN, "distancia minima")
	_perto(CameraOrbital.limitar_distancia(1.0e9), CameraOrbital.DIST_MAX, "distancia maxima")
	_perto(CameraOrbital.limitar_distancia(3.0), 3.0, "distancia dentro do limite")
	# Um passo da roda: 1,15 vezes mais perto ou mais longe; ida e volta dá o mesmo.
	_perto(CameraOrbital.zoom_distancia(4.0, 1.0), 4.0 / 1.15, "zoom aproxima")
	_perto(CameraOrbital.zoom_distancia(4.0, -1.0), 4.0 * 1.15, "zoom afasta")
	_perto(CameraOrbital.zoom_distancia(4.0, 0.0), 4.0, "zoom zero")
	_perto(CameraOrbital.zoom_distancia(CameraOrbital.zoom_distancia(4.0, 3.0), -3.0), 4.0, "zoom ida e volta")
	_perto(CameraOrbital.zoom_distancia(4.0, 1000.0), CameraOrbital.DIST_MIN, "zoom para no minimo")
	_perto(CameraOrbital.zoom_distancia(4.0, -1000.0), CameraOrbital.DIST_MAX, "zoom para no maximo")


func _tamanho_ortogonal_e_deslocamento() -> void:
	# 2 * d * tan(fov/2): fov 90° a 1 m = 2 m; fov 60° a 2 m = 4*tan30 = 2,3094011.
	_perto(CameraOrbital.tamanho_ortogonal(1.0, 90.0), 2.0, "tamanho ortogonal fov 90")
	_perto(CameraOrbital.tamanho_ortogonal(2.0, 60.0), 2.3094011, "tamanho ortogonal fov 60")
	# fov 90° a 1 m, janela de 100 px: 2 m / 100 px = 0,02 m por pixel.
	# Arrastar 50 px para a direita: o alvo anda 1 m para a esquerda da tela (-X na vista de frente).
	_perto_v(CameraOrbital.deslocamento(0.0, 0.0, 1.0, Vector2(50, 0), 100.0, 90.0), Vector3(-1, 0, 0), "deslocar direita (frente)")
	# Arrastar 50 px para baixo: o alvo sobe 1 m.
	_perto_v(CameraOrbital.deslocamento(0.0, 0.0, 1.0, Vector2(0, 50), 100.0, 90.0), Vector3(0, 1, 0), "deslocar baixo (frente)")
	# Vista de lado (câmera em +X): a direita da tela é -Z, então o alvo vai para +Z.
	_perto_v(CameraOrbital.deslocamento(PI / 2.0, 0.0, 1.0, Vector2(50, 0), 100.0, 90.0), Vector3(0, 0, 1), "deslocar direita (lado)")
	# Vista de topo: o alto da tela é -Z. Arrastar para baixo faz o mundo descer na tela, então o alvo vai para -Z.
	_perto_v(CameraOrbital.deslocamento(0.0, PI / 2.0, 1.0, Vector2(0, 50), 100.0, 90.0), Vector3(0, 0, -1), "deslocar baixo (topo)")
	# Quanto mais longe, mais metros por pixel (proporcional à distância).
	_perto_v(CameraOrbital.deslocamento(0.0, 0.0, 3.0, Vector2(50, 0), 100.0, 90.0), Vector3(-3, 0, 0), "deslocar proporcional a distancia")
	_perto(CameraOrbital.deslocamento(0.3, 0.2, 2.0, Vector2.ZERO, 100.0).length(), 0.0, "deslocar parado")
	# Janela de altura 0 não pode dar infinito.
	_verdade(is_finite(CameraOrbital.deslocamento(0.0, 0.0, 1.0, Vector2(10, 10), 0.0).x), "altura 0 deu infinito")


func _enquadrar() -> void:
	# d = 1,2 * r / sen(fov/2): r = 1 e fov 90° dão 1,2 / 0,7071068 = 1,6970563.
	_perto(CameraOrbital.distancia_para_enquadrar(1.0, 90.0, 1.0), 1.6970563, "enquadrar r 1 fov 90")
	# Janela com metade da largura da altura (aspecto 0,5): meio ângulo = atan(tan45° * 0,5) = 26,565°, sen = 0,4472136.
	_perto(CameraOrbital.distancia_para_enquadrar(1.0, 90.0, 0.5), 2.6832816, "enquadrar janela estreita")
	# Janela larga (aspecto 2) usa o ângulo vertical, igual ao aspecto 1.
	_perto(CameraOrbital.distancia_para_enquadrar(1.0, 90.0, 2.0), 1.6970563, "enquadrar janela larga")
	_perto(CameraOrbital.distancia_para_enquadrar(1.0e9, 45.0, 1.0), CameraOrbital.DIST_MAX, "enquadrar enorme")
	_perto(CameraOrbital.distancia_para_enquadrar(0.0, 45.0, 1.0), CameraOrbital.DIST_MIN, "enquadrar ponto")


func _vistas() -> void:
	var o := Vector3.ZERO
	var frente: Vector2 = CameraOrbital.angulos_da_vista(CameraOrbital.Vista.FRENTE)
	var lado: Vector2 = CameraOrbital.angulos_da_vista(CameraOrbital.Vista.LADO)
	var topo: Vector2 = CameraOrbital.angulos_da_vista(CameraOrbital.Vista.TOPO)
	_perto_v(CameraOrbital.posicao(o, frente.x, frente.y, 2.0), Vector3(0, 0, 2), "vista frente")
	_perto_v(CameraOrbital.posicao(o, lado.x, lado.y, 2.0), Vector3(2, 0, 0), "vista lado")
	_perto_v(CameraOrbital.posicao(o, topo.x, topo.y, 2.0), Vector3(0, 2, 0), "vista topo")
	_verdade(CameraOrbital.nome_da_vista(CameraOrbital.Vista.LIVRE) == "Perspectiva livre", "nome vista livre")
	_verdade(CameraOrbital.nome_da_vista(CameraOrbital.Vista.TOPO) == "Topo (ortográfica)", "nome vista topo")


## Câmera inteira, fora da cena (sem janela): os métodos de verdade que o mouse e o teclado chamam.
func _camera_completa() -> void:
	var c := CameraOrbital.new()
	_verdade(c.projection == Camera3D.PROJECTION_PERSPECTIVE, "comeca em perspectiva")
	_perto_v(c.transform.origin, CameraOrbital.posicao(c.alvo, c.azimute, c.elevacao, c.distancia), "posicao inicial")

	# Girar 100 px para a direita: o azimute diminui 100 * 0,005 = 0,5 rad; a elevação não muda.
	var az0: float = c.azimute
	var el0: float = c.elevacao
	c.orbitar(Vector2(100, 0))
	_perto(c.azimute, az0 - 0.5, "orbitar azimute")
	_perto(c.elevacao, el0, "orbitar nao mexe na elevacao")
	# Arrastar muito para baixo e muito para cima para no limite.
	c.orbitar(Vector2(0, 1.0e6))
	_perto(c.elevacao, CameraOrbital.ELEVACAO_MAX, "orbitar limite alto")
	c.orbitar(Vector2(0, -1.0e6))
	_perto(c.elevacao, -CameraOrbital.ELEVACAO_MAX, "orbitar limite baixo")
	# Muitas voltas: o azimute continua entre -PI e PI.
	for i in 50:
		c.orbitar(Vector2(777, 0))
	_verdade(c.azimute >= -PI and c.azimute <= PI, "azimute fora de -PI..PI")
	_verdade(is_finite(c.transform.origin.x) and is_finite(c.transform.origin.y) and is_finite(c.transform.origin.z), "posicao nao finita")

	# Zoom.
	c.distancia = 4.0
	c.zoom(1.0)
	_perto(c.distancia, 4.0 / 1.15, "zoom da camera")
	c.zoom(10000.0)
	_perto(c.distancia, CameraOrbital.DIST_MIN, "zoom da camera no minimo")

	# Deslocar: com a câmera de frente, 50 px a 1 m (fov 90°, janela 100 px) = 1 m para a esquerda.
	var d := CameraOrbital.new()
	d.fov = 90.0
	d.alvo = Vector3.ZERO
	d.distancia = 1.0
	d.definir_vista(CameraOrbital.Vista.FRENTE)
	d.deslocar(Vector2(50, 0), 100.0)
	_perto_v(d.alvo, Vector3(-1, 0, 0), "deslocar da camera")
	d.free()

	# Enquadrar: alvo no centro pedido e distância certa (aspecto 1 fora da cena).
	c.enquadrar(Vector3(1, 2, 3), 1.0)
	_perto_v(c.alvo, Vector3(1, 2, 3), "enquadrar alvo")
	_perto(c.distancia, CameraOrbital.distancia_para_enquadrar(1.0, CameraOrbital.FOV_GRAUS), "enquadrar distancia")
	_perto_v(c.transform.origin, CameraOrbital.posicao(c.alvo, c.azimute, c.elevacao, c.distancia), "posicao depois de enquadrar")

	# Vistas ortográficas: projeção ortogonal, mesma altura visível que a perspectiva, ângulos certos.
	c.definir_vista(CameraOrbital.Vista.TOPO)
	_verdade(c.projection == Camera3D.PROJECTION_ORTHOGONAL, "topo e ortogonal")
	_perto(c.size, CameraOrbital.tamanho_ortogonal(c.distancia, c.fov), "tamanho do topo")
	_perto(c.elevacao, PI / 2.0, "elevacao do topo")
	_perto_v(c.transform.origin, c.alvo + Vector3(0, c.distancia, 0), "camera em cima do alvo no topo")
	_perto_v(-c.transform.basis.z, Vector3(0, -1, 0), "topo olha para baixo")
	c.definir_vista(CameraOrbital.Vista.LADO)
	_perto_v(c.transform.origin, c.alvo + Vector3(c.distancia, 0, 0), "camera de lado")
	_verdade(c.vista == CameraOrbital.Vista.LADO, "vista lado guardada")
	c.definir_vista(CameraOrbital.Vista.FRENTE)
	_perto_v(c.transform.origin, c.alvo + Vector3(0, 0, c.distancia), "camera de frente")
	# Zoom em vista ortográfica muda o tamanho visível.
	var antes: float = c.size
	c.zoom(1.0)
	_perto(c.size, antes / 1.15, "zoom ortografico")
	# Girar sai da vista ortográfica e volta para a perspectiva livre.
	c.orbitar(Vector2(10, 0))
	_verdade(c.vista == CameraOrbital.Vista.LIVRE, "girar volta para vista livre")
	_verdade(c.projection == Camera3D.PROJECTION_PERSPECTIVE, "girar volta para perspectiva")
	c.free()
