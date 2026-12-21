class_name IntegradorRotacional
extends RefCounted
## Integrador de rotação (parte 2.3-1), sem atrito, de um corpo que gira em torno de Z.
## Estado: ângulo (rad), ω (rad/s), J (kg·m²) e τ (N·m, soma dos torques). Tudo em SI, sem Node.
##
## Passo (Euler semi-implícito):  α = τ/J;  ω' = ω + α·dt;  θ' = θ + ω'·dt
## O ângulo usa o ω já novo: com torque que depende do ângulo (peso fora do centro) a energia oscila,
## mas não cresce sozinha. Com τ constante, ω = ω0 + τ·t/J (exato) e θ passa de ω0·t + α·t²/2 por α·t·dt/2.
##
## Entrada inválida (J ≤ 0, dt ≤ 0, NaN ou infinito) deixa ω e θ em NAN: quem chama confere com
## `RelogioSim.verificar`, que pausa e avisa. Para voltar a usar, repor ω e θ.

var angulo: float = 0.0 # rad, acumulado (não volta a zero a cada volta)
var omega: float = 0.0 # rad/s
var j: float = 0.0 # kg·m²; 0 = sem corpo ainda (o passo dá NAN)
var torque: float = 0.0 # N·m, mesmo sinal de ω


## α = τ/J, em rad/s². NAN se J não for positivo e finito ou se τ não for finito.
func aceleracao() -> float:
	if not is_finite(j) or j <= 0.0 or not is_finite(torque):
		return NAN
	return torque / j


## Avança `dt` segundos (na simulação, sempre `RelogioSim.PASSO`).
func passo(dt: float) -> void:
	var alfa: float = aceleracao()
	if not is_finite(dt) or dt <= 0.0:
		alfa = NAN
	omega += alfa * dt
	angulo += omega * dt
