class_name CurvaMotor
extends RefCounted
## Curva torque × rotação do motor ideal (parte 2.4-2). Função pura, tudo em SI, sem Node.
##
##   τ(ω) = τmáx·(1 − ω/ω₀)
##
## ω (rad/s) é a rotação atual, ω₀ (rad/s) a rotação sem carga (`PecaMotor.velocidade_alvo`) e τmáx (N·m) o
## torque parado (`PecaMotor.torque_maximo`). O sinal positivo é o sentido em que o motor empurra.
##
## A reta vale para qualquer ω, sem corte:
##   ω > ω₀: τ < 0, o motor freia de volta para ω₀;
##   ω < 0 (girado ao contrário): τ > τmáx.
## Assim τ = τmáx − (τmáx/ω₀)·ω em toda parte, e o integrador pode tratar τmáx/ω₀ como atrito viscoso implícito.
##
## Entrada inválida (ω₀ ≤ 0, τmáx < 0, NaN ou infinito) devolve NAN.


## Torque em N·m na rotação `omega` (rad/s).
static func torque(omega: float, omega_vazio: float, torque_maximo: float) -> float:
	if not is_finite(omega) or not is_finite(omega_vazio) or not is_finite(torque_maximo):
		return NAN
	if omega_vazio <= 0.0 or torque_maximo < 0.0:
		return NAN
	return torque_maximo * (1.0 - omega / omega_vazio)
