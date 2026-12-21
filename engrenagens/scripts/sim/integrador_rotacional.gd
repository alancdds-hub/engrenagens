class_name IntegradorRotacional
extends RefCounted
## Integrador de rotação (partes 2.3-1 e 2.3-2) de um corpo que gira em torno de Z.
## Estado: ângulo (rad), ω (rad/s), J (kg·m²), τ (N·m, soma dos torques) e b (N·m·s/rad, atrito viscoso).
## Tudo em SI, sem Node.
##
## Passo (Euler semi-implícito, com o atrito viscoso implícito). O torque de atrito é −b·ω e entra com o ω novo:
##   J·(ω' − ω)/dt = τ − b·ω'   ⇒   ω' = (J·ω + τ·dt)/(J + b·dt);   θ' = θ + ω'·dt
## Com b = 0 sobra α = τ/J e ω' = ω + α·dt (parte 2.3-1). O implícito é estável para qualquer b·dt/J
## (o explícito oscila acima de 1 e explode acima de 2): o atrito nunca inverte o sinal de ω.
## Sem torque, ω' = ω/(1 + b·dt/J) a cada passo, perto de ω0·e^(−b·t/J) (erro de ordem dt: 0,08% em 10 s com
## J/b = 5 s). Com torque constante a velocidade final é τ/b, exata para qualquer dt.
## O ângulo usa o ω já novo: com torque que depende do ângulo (peso fora do centro) a energia oscila,
## mas não cresce sozinha. Com b = 0 e τ constante, ω = ω0 + τ·t/J (exato) e θ passa de ω0·t + α·t²/2
## por α·t·dt/2.
##
## Entrada inválida (J ≤ 0, dt ≤ 0, b < 0, NaN ou infinito) deixa ω e θ em NAN: quem chama confere com
## `RelogioSim.verificar`, que pausa e avisa. Para voltar a usar, repor ω e θ.

var angulo: float = 0.0 # rad, acumulado (não volta a zero a cada volta)
var omega: float = 0.0 # rad/s
var j: float = 0.0 # kg·m²; 0 = sem corpo ainda (o passo dá NAN)
var torque: float = 0.0 # N·m, mesmo sinal de ω; sem o atrito, que o passo calcula
var b: float = 0.0 # N·m·s/rad, atrito viscoso (torque de atrito = −b·ω); 0 = sem atrito


## α = τ/J, em rad/s² (só o torque aplicado, sem o atrito). NAN se J não for positivo e finito ou se τ não for finito.
func aceleracao() -> float:
	if not is_finite(j) or j <= 0.0 or not is_finite(torque):
		return NAN
	return torque / j


## Avança `dt` segundos (na simulação, sempre `RelogioSim.PASSO`).
func passo(dt: float) -> void:
	if not _entrada_valida(dt):
		omega = NAN
		angulo = NAN
		return
	omega = (j * omega + torque * dt) / (j + b * dt)
	angulo += omega * dt


## J > 0 e finito, τ finito, b ≥ 0 e finito, dt > 0 e finito.
func _entrada_valida(dt: float) -> bool:
	return is_finite(dt) and dt > 0.0 and is_finite(j) and j > 0.0 and is_finite(torque) and is_finite(b) and b >= 0.0
