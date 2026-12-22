class_name PecaGiratoria
extends PecaCilindro
## Peça que gira (parte 2.5-3): base do eixo e do volante. Guarda a carga e o freio, em SI, sempre contra o giro:
##   torque = carga + freio × FREIO_MAX (constante, N·m) + carga_k × ω (proporcional à rpm).
## Os três são salvos e entram no desfazer; arquivo sem eles abre com 0.

const CARGA_MAX: float = 1000.0 # N·m
const CARGA_K_MAX: float = CARGA_MAX / (1000.0 * Unidades.RPM) # N·m·s/rad: CARGA_MAX a 1.000 rpm
const FREIO_MAX: float = 10.0 # N·m com o freio a 100% (o motor novo tem 4 N·m)
const LIMITES: Dictionary = {"carga": CARGA_MAX, "carga_k": CARGA_K_MAX, "freio": 1.0}

var carga: float = 0.0 # N·m
var carga_k: float = 0.0 # N·m·s/rad
var freio: float = 0.0 # 0 (solto) a 1 (100%)


## Torque constante contra o giro (carga + freio), em N·m.
func torque_de_carga() -> float:
	return carga + freio * FREIO_MAX


## Devolve false (e não muda nada) se o campo não existe ou o valor é NaN, negativo ou passa do limite.
func definir(campo: String, v: float) -> bool:
	if not LIMITES.has(campo) or not _valido(v, LIMITES[campo]):
		return false
	set(campo, v)
	return true


static func _valido(v: float, maximo: float) -> bool:
	return is_finite(v) and v >= 0.0 and v <= maximo


func dados() -> Dictionary:
	var d: Dictionary = super()
	for campo: String in LIMITES:
		d[campo] = get(campo)
	return d


func validar(d: Dictionary) -> String:
	var erro: String = super(d)
	if erro != "":
		return erro
	for campo: String in LIMITES:
		var v: Variant = d.get(campo, 0.0)
		if not e_numero(v) or not _valido(float(v), LIMITES[campo]):
			return "%s inválido" % campo.replace("carga_k", "carga por rpm")
	return ""


func _aplicar(d: Dictionary) -> void:
	super._aplicar(d)
	for campo: String in LIMITES:
		set(campo, float(d.get(campo, 0.0)))
