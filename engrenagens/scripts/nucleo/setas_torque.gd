class_name SetasTorque
extends Node3D
## Parte 2.6-2: setas 3D de torque. Um arco em volta do Z da peça, na ponta +Z, para cada torque que age
## (`SimRotacao.torques`): motor, carga, freio e atrito, em raios diferentes e cores fixas. A ponta aponta para o lado
## do torque e o ângulo do arco é proporcional ao valor: 10 N·m = 270° (acima disso fica em 270°). Menos de
## `MINIMO` não aparece. Não giram junto com a peça (são filhas daqui) e aparecem por cima de tudo.

const CORES: Dictionary = {
	"motor": Color(0.05, 0.75, 0.35),
	"carga": Color(0.95, 0.50, 0.05),
	"freio": Color(0.70, 0.25, 0.85),
	"atrito": Color(0.05, 0.70, 0.80),
}
const TORQUE_CHEIO: float = 10.0 # N·m no arco máximo
const ARCO_MAX: float = PI * 1.5 # rad (270°)
const MINIMO: float = 0.01 # N·m
const INICIO: float = PI * 0.5 # rad: todos começam no alto
const RAIO_BASE: float = 0.08 # m, o menor raio do primeiro arco
const FOLGA: float = 0.02 # m por fora do raio da peça
const ENTRE: float = 0.025 # m entre um arco e o outro
const TUBO: float = 0.005 # m
const PONTA_RAIO: float = 0.012
const PONTA_COMPRIMENTO: float = 0.035 # m, medido no arco
const LADOS: int = 8

var lista: ListaPecas
var simulacao: SimRotacao

var _setas: Dictionary = {} # "id/nome" -> MeshInstance3D
var _materiais: Dictionary = {} # nome -> StandardMaterial3D


func _init(lista_: ListaPecas, simulacao_: SimRotacao, relogio: RelogioSim) -> void:
	lista = lista_
	simulacao = simulacao_
	relogio.quadro_feito.connect(atualizar)
	for nome: String in CORES:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.no_depth_test = true
		m.render_priority = 1
		m.albedo_color = CORES[nome]
		_materiais[nome] = m


## Ângulo do arco, em rad e com o sinal do torque; 0 = não mostrar.
static func arco(torque: float) -> float:
	if not is_finite(torque) or absf(torque) < MINIMO:
		return 0.0
	return signf(torque) * minf(absf(torque) / TORQUE_CHEIO, 1.0) * ARCO_MAX


## A seta desenhada para o torque `nome` da peça, ou null.
func seta(id: int, nome: String) -> MeshInstance3D:
	return _setas.get("%d/%s" % [id, nome])


func quantidade() -> int:
	return _setas.size()


func atualizar() -> void:
	var usadas: Dictionary = {}
	for p in lista.todas():
		var torques: Dictionary = simulacao.torques(p)
		var ordem: int = 0
		for nome: String in CORES:
			var a: float = arco(float(torques.get(nome, 0.0)))
			if a != 0.0:
				_por(p as PecaCilindro, nome, ordem, a, usadas)
			ordem += 1
	for chave: String in _setas.keys():
		if not usadas.has(chave):
			(_setas[chave] as MeshInstance3D).free()
			_setas.erase(chave)


func _por(p: PecaCilindro, nome: String, ordem: int, a: float, usadas: Dictionary) -> void:
	var chave: String = "%d/%s" % [p.id, nome]
	usadas[chave] = true
	var m: MeshInstance3D = _setas.get(chave)
	if m == null:
		m = MeshInstance3D.new()
		m.material_override = _materiais[nome]
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
		_setas[chave] = m
	var raio: float = maxf(p.raio + FOLGA, RAIO_BASE) + float(ordem) * ENTRE
	var forma: Vector3 = Vector3(snappedf(a, 0.01), raio, 0.0) # só refaz a malha se mudar o que se vê
	if m.get_meta(&"forma", Vector3.ZERO) != forma:
		m.mesh = _malha(a, raio)
		m.set_meta(&"forma", forma)
	m.transform = p.transform_no_mundo() * Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, p.comprimento * 0.5))


## Arco de `INICIO` a `INICIO + a` no plano XY: tubo e, no fim, um cone (arco curto = só o cone, menor).
static func _malha(a: float, raio: float) -> ArrayMesh:
	var total: float = absf(a)
	var sentido: float = signf(a)
	var cone: float = minf(total, PONTA_COMPRIMENTO / raio)
	var corpo: float = total - cone
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n: int = ceili(corpo / 0.1)
	for i in n:
		var t0: float = INICIO + sentido * corpo * float(i) / float(n)
		var t1: float = INICIO + sentido * corpo * float(i + 1) / float(n)
		for k in LADOS:
			var u0: float = TAU * float(k) / float(LADOS)
			var u1: float = TAU * float(k + 1) / float(LADOS)
			for v: Vector3 in [_ponto(t0, u0, raio, TUBO), _ponto(t1, u0, raio, TUBO), _ponto(t1, u1, raio, TUBO),
					_ponto(t0, u0, raio, TUBO), _ponto(t1, u1, raio, TUBO), _ponto(t0, u1, raio, TUBO)]:
				st.add_vertex(v)
	var base: float = INICIO + sentido * corpo
	var fim: float = INICIO + a
	var ponta := Vector3(cos(fim) * raio, sin(fim) * raio, 0.0)
	for k in LADOS:
		var u0: float = TAU * float(k) / float(LADOS)
		var u1: float = TAU * float(k + 1) / float(LADOS)
		for v: Vector3 in [_ponto(base, u0, raio, PONTA_RAIO), _ponto(base, u1, raio, PONTA_RAIO), ponta]:
			st.add_vertex(v)
	return st.commit()


static func _ponto(t: float, u: float, raio: float, tubo: float) -> Vector3:
	var r: float = raio + cos(u) * tubo
	return Vector3(cos(t) * r, sin(t) * r, sin(u) * tubo)
