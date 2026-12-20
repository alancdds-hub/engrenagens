extends RefCounted
## Check da 1.3b (parte 1/2): contorno de destaque da peça, sem janela (a foto e a ligação com a seleção vêm à parte).
## Confere: contorno só existe enquanto a peça está destacada, é um casco invertido sem luz um pouco maior que a peça
## (inclusive nas tampas), segue raio, comprimento, material, cor, ida e volta de dados e liberação, não muda a cor
## nem o brilho da peça, não vai para o arquivo salvo, não duplica nem vaza e não atrapalha o raio da seleção.

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_sem_destaque()
	_ligado()
	_cor_da_peca_intacta()
	_espessura()
	_segue_medidas()
	_segue_material_e_cor()
	_dados_e_carregar()
	_liga_e_desliga()
	_nao_vaza()
	_nao_atrapalha()
	_peca_base()
	_liberar()
	return _erros


func _confere(condicao: bool, texto: String) -> void:
	if not condicao:
		_erros.append(texto)


func _perto(a: float, b: float, tol: float = 1.0e-6) -> bool:
	return absf(a - b) <= tol


func _nova(raio: float = 0.15, comprimento: float = 0.10) -> PecaCilindro:
	var p: PecaCilindro = PecaCilindro.new()
	p.id = 1 # dados válidos exigem id >= 1
	p.definir_raio(raio)
	p.definir_comprimento(comprimento)
	return p


func _malha_do_contorno(p: PecaCilindro) -> CylinderMesh:
	return p.contorno.mesh as CylinderMesh


func _sem_destaque() -> void:
	var p: PecaCilindro = _nova()
	_confere(not p.destacada, "peça nova não deve nascer destacada")
	_confere(p.contorno == null, "peça nova não deve ter malha de contorno")
	_confere(p.get_child_count() == 1, "peça nova tem só a malha (filhos: %d)" % p.get_child_count())
	p.free()


func _ligado() -> void:
	var p: PecaCilindro = _nova(0.15, 0.10) # caderno: menor medida = 5 cm, contorno de 10% = 5 mm
	p.definir_destacada(true)
	_confere(p.destacada, "destacada deve ficar true")
	_confere(p.contorno != null, "ligar deve criar a malha do contorno")
	_confere(p.get_child_count() == 2, "com contorno a peça tem 2 filhos (%d)" % p.get_child_count())
	if p.contorno == null:
		p.free()
		return
	var m: CylinderMesh = _malha_do_contorno(p)
	_confere(m != null, "o contorno deve ser um cilindro")
	if m != null:
		_confere(_perto(m.top_radius, 0.155) and _perto(m.bottom_radius, 0.155), "raio do contorno = 15 cm + 5 mm (%f)" % m.top_radius)
		_confere(_perto(m.height, 0.11), "altura do contorno = 10 cm + 2 x 5 mm, cobre as tampas (%f)" % m.height)
		_confere(m != p._cilindro, "o contorno não pode dividir a malha da peça")
		_confere(m.radial_segments == PecaCilindro.SEGMENTOS, "mesmo número de segmentos da peça")
	_confere(p.contorno.mesh != p.malha.mesh, "malhas diferentes")
	_confere(p.contorno.rotation_degrees.is_equal_approx(p.malha.rotation_degrees), "contorno deitado como a peça (eixo em Z)")
	_confere(p.contorno.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "contorno não projeta sombra")
	var mat: StandardMaterial3D = p.contorno.material_override as StandardMaterial3D
	_confere(mat != null, "contorno com material próprio")
	if mat != null:
		_confere(mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED, "contorno sem luz")
		_confere(mat.cull_mode == BaseMaterial3D.CULL_FRONT, "contorno só com a face de trás (casco invertido)")
		_confere(mat.albedo_color.is_equal_approx(PecaCilindro.COR_DESTAQUE), "cor do contorno = cor de destaque")
		_confere(mat.albedo_color.is_equal_approx(Color(1.0, 0.85, 0.1, 1.0)), "cor de destaque = amarelo opaco (1; 0,85; 0,1)")
		_confere(mat.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED, "contorno opaco")
		_confere(mat != p.malha.material_override, "o material do contorno não é o da peça")
	p.free()


func _cor_da_peca_intacta() -> void:
	var p: PecaCilindro = _nova()
	var mat_peca: StandardMaterial3D = p.malha.material_override as StandardMaterial3D
	var cor_antes: Color = mat_peca.albedo_color
	var rug_antes: float = mat_peca.roughness
	var metal_antes: float = mat_peca.metallic
	var cull_antes: int = mat_peca.cull_mode
	var sombreado_antes: int = mat_peca.shading_mode
	var cor_peca_antes: Color = p.cor
	p.definir_destacada(true)
	_confere(p.malha.material_override == mat_peca, "o material da peça continua o mesmo objeto com destaque")
	_confere(mat_peca.albedo_color == cor_antes, "destaque não pode mudar a cor da peça")
	_confere(_perto(mat_peca.roughness, rug_antes), "destaque não pode mudar a rugosidade")
	_confere(_perto(mat_peca.metallic, metal_antes), "destaque não pode mudar o metálico")
	_confere(mat_peca.cull_mode == cull_antes and mat_peca.shading_mode == sombreado_antes, "destaque não pode mudar a luz nem o corte do material da peça")
	_confere(p.cor == cor_peca_antes, "destaque não pode mudar `cor` da peça")
	_confere(p.malha.visible, "a malha da peça continua visível")
	_confere(p.malha.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON, "a peça continua projetando sombra")
	p.definir_destacada(false)
	_confere(mat_peca.albedo_color == cor_antes and _perto(mat_peca.roughness, rug_antes), "depois de desligar a peça está como antes")
	p.free()


func _espessura() -> void:
	# 10% da menor medida (raio ou meio comprimento), de 2 mm a 2 cm.
	var casos: Array = [
		[0.15, 0.10, 0.005], # meio comprimento 5 cm manda
		[0.05, 1.0, 0.005], # raio 5 cm manda
		[0.10, 1.0, 0.01],
		[0.3, 0.5, 0.02], # 10% de 25 cm = 2,5 cm: limitado a 2 cm
		[2.0, 3.0, 0.02], # peça grande: 2 cm
		[0.01, 0.01, 0.002], # 10% de 5 mm = 0,5 mm: sobe para 2 mm
		[0.001, 0.001, 0.002], # peça mínima
	]
	for c: Array in casos:
		var p: PecaCilindro = _nova(c[0], c[1])
		_confere(_perto(p.espessura_do_contorno(), c[2]), "espessura de raio %f e comprimento %f deveria ser %f (deu %f)" % [c[0], c[1], c[2], p.espessura_do_contorno()])
		p.definir_destacada(true)
		var m: CylinderMesh = _malha_do_contorno(p)
		_confere(_perto(m.top_radius, c[0] + c[2]), "raio do contorno de %f e %f" % [c[0], c[1]])
		_confere(_perto(m.height, c[1] + 2.0 * c[2]), "altura do contorno de %f e %f" % [c[0], c[1]])
		_confere(m.top_radius > c[0] and m.height > c[1], "o contorno sempre é maior que a peça (%f, %f)" % [c[0], c[1]])
		p.free()


func _segue_medidas() -> void:
	var p: PecaCilindro = _nova(0.15, 0.10)
	p.definir_destacada(true)
	p.definir_raio(0.30)
	var m: CylinderMesh = _malha_do_contorno(p)
	_confere(_perto(m.top_radius, 0.305) and _perto(m.bottom_radius, 0.305), "contorno segue o raio novo (%f)" % m.top_radius)
	_confere(_perto(m.height, 0.11), "contorno com a altura antiga ainda certa (%f)" % m.height)
	p.definir_comprimento(0.5)
	_confere(_perto(m.top_radius, 0.32) and _perto(m.height, 0.54), "contorno segue o comprimento novo e a espessura nova (%f, %f)" % [m.top_radius, m.height])
	# recusa não mexe no contorno
	_confere(not p.definir_raio(NAN) and not p.definir_raio(99.0), "raio inválido é recusado")
	_confere(_perto(m.top_radius, 0.32), "recusa não muda o contorno")
	p.definir_raio(0.001)
	_confere(_perto(m.top_radius, 0.003), "raio mínimo: contorno de 2 mm (%f)" % m.top_radius)
	p.free()


func _segue_material_e_cor() -> void:
	var p: PecaCilindro = _nova()
	p.definir_destacada(true)
	var mat: StandardMaterial3D = p.contorno.material_override as StandardMaterial3D
	_confere(p.definir_material("latão"), "troca de material")
	_confere(p.contorno != null and p.contorno.material_override == mat, "trocar o material mantém o mesmo contorno")
	_confere(mat.albedo_color.is_equal_approx(PecaCilindro.COR_DESTAQUE), "trocar o material não muda a cor do contorno")
	p.definir_cor(Color(0.1, 0.9, 0.2))
	_confere(mat.albedo_color.is_equal_approx(PecaCilindro.COR_DESTAQUE), "trocar a cor da peça não muda a cor do contorno")
	var mat_peca: StandardMaterial3D = p.malha.material_override as StandardMaterial3D
	_confere(mat_peca.albedo_color.is_equal_approx(Color(0.1, 0.9, 0.2)), "a cor da peça continua sendo a nova")
	_confere(not p.definir_material("unobtanium"), "material desconhecido é recusado")
	_confere(p.contorno != null, "recusa não tira o contorno")
	p.free()


func _dados_e_carregar() -> void:
	var p: PecaCilindro = _nova()
	var antes: Dictionary = p.dados()
	p.definir_destacada(true)
	_confere(p.dados() == antes, "o destaque não entra em `dados` (nem muda o que já tinha)")
	_confere(not p.dados().has("destacada") and not p.dados().has("contorno"), "o arquivo salvo não tem campo de destaque")
	_confere(JSON.stringify(p.dados()) == JSON.stringify(antes), "o JSON é igual com e sem destaque")
	# carregar numa peça destacada: o contorno continua e segue as medidas novas
	var d: Dictionary = antes.duplicate(true)
	d["raio"] = 0.2
	d["comprimento"] = 0.4
	_confere(p.carregar(d) == "", "carregar dados válidos")
	_confere(p.destacada and p.contorno != null, "carregar não apaga o destaque")
	var m: CylinderMesh = _malha_do_contorno(p)
	_confere(_perto(m.top_radius, 0.22) and _perto(m.height, 0.44), "contorno segue os dados carregados (%f, %f)" % [m.top_radius, m.height])
	# carregar com erro: nada muda
	var ruim: Dictionary = d.duplicate(true)
	ruim["raio"] = -1.0
	_confere(p.carregar(ruim) != "", "dados ruins são recusados")
	_confere(_perto(m.top_radius, 0.22) and p.contorno != null, "dados ruins não mexem no contorno")
	# peça carregada de dados de outra peça nasce sem destaque
	var q: PecaCilindro = PecaCilindro.new()
	_confere(q.carregar(d) == "", "carregar numa peça nova")
	_confere(not q.destacada and q.contorno == null, "peça carregada de dados não nasce destacada")
	q.free()
	p.free()


func _liga_e_desliga() -> void:
	var p: PecaCilindro = _nova()
	p.definir_destacada(true)
	var primeiro: MeshInstance3D = p.contorno
	p.definir_destacada(true)
	_confere(p.contorno == primeiro and p.get_child_count() == 2, "ligar duas vezes não cria dois contornos (filhos: %d)" % p.get_child_count())
	p.definir_destacada(false)
	_confere(not p.destacada and p.contorno == null, "desligar remove o contorno")
	_confere(p.get_child_count() == 1, "desligado, volta a ter só a malha (filhos: %d)" % p.get_child_count())
	_confere(not is_instance_valid(primeiro), "o contorno antigo foi liberado")
	p.definir_destacada(false)
	_confere(p.get_child_count() == 1, "desligar duas vezes não quebra")
	p.definir_destacada(true)
	_confere(p.contorno != null and p.contorno != primeiro and p.get_child_count() == 2, "ligar de novo cria um contorno novo")
	var m: CylinderMesh = _malha_do_contorno(p)
	_confere(_perto(m.top_radius, 0.155) and _perto(m.height, 0.11), "o contorno novo já nasce com as medidas certas")
	p.free()


func _nao_vaza() -> void:
	var p: PecaCilindro = _nova()
	var nos_antes: int = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	var objetos_antes: int = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	for i: int in 200:
		p.definir_destacada(true)
		p.definir_raio(0.1 + 0.001 * i)
		p.definir_destacada(false)
	_confere(int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)) == nos_antes, "200 liga e desliga não deixam nós a mais")
	_confere(int(Performance.get_monitor(Performance.OBJECT_COUNT)) == objetos_antes, "200 liga e desliga não deixam objetos a mais")
	_confere(p.get_child_count() == 1, "depois de 200 ciclos a peça tem só a malha")
	p.free()


func _nao_atrapalha() -> void:
	# o contorno é só desenho: volume, massa, enquadre e raio da seleção não mudam
	var p: PecaCilindro = _nova()
	p.position = Vector3(1.0, 0.5, -2.0)
	p.rotation = Vector3(0.3, -0.7, 1.1)
	var origem: Vector3 = Vector3(1.0, 0.5, -2.0) + Vector3(0.0, 0.0, 3.0)
	var direcao: Vector3 = Vector3(0.0, 0.0, -1.0)
	var vol: float = p.volume()
	var massa: float = p.massa()
	var enq: float = p.raio_de_enquadre()
	var dist: float = p.distancia_do_raio(origem, direcao)
	var transf: Transform3D = p.transform_no_mundo()
	p.definir_destacada(true)
	_confere(p.volume() == vol and p.massa() == massa, "destaque não muda volume nem massa")
	_confere(p.raio_de_enquadre() == enq, "destaque não muda o raio de enquadre")
	_confere(p.distancia_do_raio(origem, direcao) == dist, "destaque não muda a conta do raio")
	_confere(dist > 0.0, "o raio de caderno toca a peça (%f)" % dist)
	_confere(p.transform_no_mundo() == transf, "destaque não mexe na posição nem no giro")
	_confere(p.contorno.position == Vector3.ZERO, "o contorno fica no centro da peça")
	p.free()


func _peca_base() -> void:
	var b: Peca = Peca.new()
	b.definir_destacada(true) # a base não tem forma: guarda o estado e não desenha nada
	_confere(b.destacada and b.get_child_count() == 0, "peça base guarda o estado e não cria filho")
	b.definir_destacada(false)
	_confere(not b.destacada, "peça base desliga")
	b.free()


func _liberar() -> void:
	var p: PecaCilindro = _nova()
	p.definir_destacada(true)
	var c: MeshInstance3D = p.contorno
	var m: MeshInstance3D = p.malha
	p.free()
	_confere(not is_instance_valid(c) and not is_instance_valid(m), "liberar a peça libera o contorno junto")
	# dentro de uma lista
	var lista: ListaPecas = ListaPecas.new()
	var q: PecaCilindro = PecaCilindro.new()
	lista.adicionar(q)
	q.definir_destacada(true)
	_confere(lista.quantidade() == 1 and q.contorno != null, "peça destacada na lista")
	var tirada: Peca = lista.remover(q.id)
	_confere(tirada == q and q.destacada, "remover da lista não apaga o destaque (quem manda é a seleção)")
	q.free()
	lista.free()
