extends RefCounted
## Check da 3.1-4: `PecaEngrenagem`. Contas de caderno: volume = volume somado dos triângulos da malha;
## dobrar a largura dobra o volume; dobrar o módulo (mesmo z e largura) quadruplica; m5 z20 tem área perto
## de π·rp² (rp = 50 mm); clique: dente em +X até ra = 55 mm, vão em π/z acima da raiz (43,75 mm).

var _erros: Array = []


func rodar() -> Array:
	_erros = []
	_basico()
	_medidas()
	_salvar()
	_clique()
	_destaque()
	return _erros


func _basico() -> void:
	var l := ListaPecas.new()
	var p := ListaPecas.criar_por_tipo("engrenagem") as PecaEngrenagem
	_confere(p != null and l.adicionar(p) and p.nome == "Engrenagem 1", "criar pelo tipo e nome")
	_confere("engrenagem" in ListaPecas.tipos(), "tipos()")
	if p != null:
		_confere(p.modulo == 0.005 and p.dentes == 20 and p.largura == 0.02, "medidas iniciais")
		_perto(rad_to_deg(p.angulo_pressao), 20.0, "ângulo inicial")
		var area: float = p.volume() / p.largura
		_confere(absf(area / (PI * 0.05 * 0.05) - 1.0) < 0.03, "área perto de π·rp²: %s" % str(area))
		_perto(p.volume(), _volume_da_malha(p), "volume = malha")
		_perto(p.massa(), Materiais.massa_de_volume(p.material, p.volume()), "massa pelo volume")
		var antes: float = p.massa()
		_confere(p.definir_material("madeira pinus") and p.massa() < antes * 0.2, "madeira pesa menos")
		_confere(p.malha.material_override.albedo_color == Materiais.cor("madeira pinus"), "cor do material")
		_perto(p.raio_de_enquadre(), sqrt(0.055 * 0.055 + 0.01 * 0.01), "raio de enquadre")
	l.free()


func _medidas() -> void:
	var p := PecaEngrenagem.new()
	var v: float = p.volume()
	_confere(p.definir_largura(0.04), "largura 40 mm")
	_perto(p.volume(), 2.0 * v, "largura dobrada")
	_perto(p.malha.mesh.get_aabb().size.z, 0.04, "malha segue a largura")
	_confere(p.definir_modulo(0.01), "módulo 10")
	_perto(p.volume(), 8.0 * v, "módulo dobrado")
	_perto(p.malha.mesh.get_aabb().end.x, 0.11, "malha segue o módulo")
	_confere(p.definir_dentes(40), "40 dentes")
	_perto(p.malha.mesh.get_aabb().end.x, 0.21, "malha segue os dentes")
	var v20: float = p.volume()
	_confere(p.definir_angulo_pressao(deg_to_rad(25.0)) and p.volume() != v20, "ângulo muda o perfil")
	_perto(p.volume(), _volume_da_malha(p), "volume = malha (40 dentes)")
	for ok: bool in [p.definir_largura(0.001), p.definir_largura(0.2), p.definir_modulo(0.0005),
			p.definir_modulo(0.02), p.definir_dentes(6), p.definir_dentes(200)]:
		_confere(ok, "limite aceito")
	var antes: String = str(p.dados())
	var volume: float = p.volume()
	for ruim: float in [NAN, INF, 0.0, -0.01]:
		_confere(not p.definir_largura(ruim) and not p.definir_modulo(ruim) and not p.definir_angulo_pressao(ruim), "recusa " + str(ruim))
	_confere(not p.definir_largura(0.0009) and not p.definir_largura(0.201), "largura fora")
	_confere(not p.definir_dentes(5) and not p.definir_dentes(201), "dentes fora")
	_confere(str(p.dados()) == antes and p.volume() == volume, "recusa não muda nada")
	p.free()


func _salvar() -> void:
	var l := ListaPecas.new()
	var p := PecaEngrenagem.new()
	p.definir_modulo(0.0025)
	p.definir_dentes(37)
	p.definir_largura(0.012)
	p.definir_angulo_pressao(deg_to_rad(14.5))
	p.position = Vector3(0.3, 0.2, -0.1)
	l.adicionar(p)
	var texto: String = FormatoProjeto.para_texto(l)
	var l2 := ListaPecas.new()
	var erro: String = FormatoProjeto.carregar(texto, l2)
	_confere(erro == "", "carregar: " + erro)
	_confere(FormatoProjeto.para_texto(l2) == texto, "salvar de novo dá o mesmo texto")
	var q := l2.por_id(p.id) as PecaEngrenagem
	if q == null:
		_confere(false, "engrenagem não voltou")
	else:
		_confere(q.dentes == 37, "dentes voltam")
		_perto(q.modulo, 0.0025, "módulo volta")
		_perto(q.largura, 0.012, "largura volta")
		_perto(q.angulo_pressao, deg_to_rad(14.5), "ângulo volta")
		_perto(q.volume(), p.volume(), "volume volta")
		_perto(q.malha.mesh.get_aabb().size.z, 0.012, "malha refeita ao carregar")
		var antes: String = str(q.dados())
		for par: Array in [["modulo", 0.0], ["modulo", "5"], ["dentes", 5], ["dentes", 20.5], ["largura", 1.0],
				["angulo_pressao", deg_to_rad(30.0)], ["modulo", null], ["dentes", null], ["largura", null], ["angulo_pressao", null]]:
			var d: Dictionary = q.dados()
			if par[1] == null:
				d.erase(par[0])
			else:
				d[par[0]] = par[1]
			_confere(q.carregar(d) != "", "aceitou %s = %s" % [par[0], str(par[1])])
		_confere(str(q.dados()) == antes, "carga ruim não muda nada")
	l.free()
	l2.free()


func _clique() -> void:
	var p := PecaEngrenagem.new() # m5 z20, largura 20 mm
	var baixo := Vector3(0, 0, -1)
	var vao := Vector2.from_angle(PI / 20.0) * 0.053
	var dente := Vector2(0.053, 0)
	_perto(p.distancia_do_raio(Vector3(0, 0, 1), baixo), 0.99, "face no centro")
	_perto(p.distancia_do_raio(Vector3(dente.x, dente.y, 1), baixo), 0.99, "face no dente")
	_confere(p.distancia_do_raio(Vector3(vao.x, vao.y, 1), baixo) < 0.0, "vão não é clicável")
	_perto(p.distancia_do_raio(Vector3(1, 0, 0), Vector3(-2, 0, 0)), 0.945, "cabeça do dente de lado")
	_confere(p.distancia_do_raio(Vector3(1, 0, 0.011), Vector3(-1, 0, 0)) < 0.0, "passa acima da largura")
	_confere(p.distancia_do_raio(Vector3(0, 0, 1), Vector3(0, 0, 1)) < 0.0, "raio para longe")
	p.definir_angulo_sim(PI / 20.0) # o dente vai para onde era o vão
	_perto(p.distancia_do_raio(Vector3(vao.x, vao.y, 1), baixo), 0.99, "giro da simulação")
	_confere(p.distancia_do_raio(Vector3(dente.x, dente.y, 1), baixo) < 0.0, "vão girado")
	p.definir_angulo_sim(PI / 30.0) # ângulo sem simetria: pega o giro com sinal trocado
	var sobre := Vector2.from_angle(PI / 30.0) * 0.053
	_perto(p.distancia_do_raio(Vector3(sobre.x, sobre.y, 1), baixo), 0.99, "sentido do giro")
	p.definir_angulo_sim(0.0)
	p.position = Vector3(2, 3, 0)
	p.rotation.z = PI / 20.0
	_perto(p.distancia_do_raio(Vector3(2 + vao.x, 3 + vao.y, 1), baixo), 0.99, "peça movida e girada")
	p.free()


func _destaque() -> void:
	var p := PecaEngrenagem.new()
	p.definir_angulo_sim(0.1)
	p.definir_destacada(true)
	_confere(p.contorno != null, "contorno criado")
	if p.contorno != null:
		_confere(p.contorno.transform.basis.is_equal_approx(p.malha.transform.basis), "contorno no ângulo dos dentes")
		p.definir_angulo_sim(0.3)
		_confere(p.contorno.transform.basis.is_equal_approx(Basis(Vector3.BACK, 0.3)), "contorno gira junto")
		var m: AABB = p.malha.mesh.get_aabb()
		var c: AABB = p.contorno.mesh.get_aabb()
		_confere(c.encloses(m), "contorno envolve a malha")
		_perto(c.size.z, 0.0225, "espessura do contorno")
		_perto(c.end.x, 0.05625, "contorno na cabeça")
		p.definir_modulo(0.01)
		_confere(p.contorno.mesh.get_aabb().encloses(p.malha.mesh.get_aabb()), "contorno segue a medida")
	p.definir_destacada(false)
	_confere(p.contorno == null and p.get_child_count() == 1, "contorno removido")
	p.free()


## Volume pelo teorema da divergência, somando os triângulos.
func _volume_da_malha(p: PecaEngrenagem) -> float:
	var v: PackedVector3Array = (p.malha.mesh as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var soma: float = 0.0
	for i in range(0, v.size(), 3):
		soma += v[i].dot(v[i + 2].cross(v[i + 1])) / 6.0
	return soma


func _perto(valor: float, certo: float, nome: String) -> void:
	if not (absf(valor - certo) <= absf(certo) * 1e-3):
		_erros.append("%s: deu %s, esperado %s" % [nome, str(valor), str(certo)])


func _confere(ok: bool, nome: String) -> void:
	if not ok:
		_erros.append(nome)
