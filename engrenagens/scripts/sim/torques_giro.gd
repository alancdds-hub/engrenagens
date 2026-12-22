class_name TorquesGiro
extends RefCounted
## Parte 2.6-2: quanto cada torque agiu num sub-passo, em N·m, com o sinal do giro (+ = anti-horário no Z da peça).
## Sai do balanço do passo implícito do `IntegradorRotacional`:
##   J·(ω' − ω)/dt = externo + τm − (bm + bf + k)·ω' + Tc
## τm e bm = motor (τ = τm − bm·ω'); bf = atrito do mancal; k = carga por rpm; Tc = carga constante + freio, que
## vale o que o passo precisou: parado, só o bastante para segurar (nunca mais que o torque que empurra).
## Tc se divide entre carga e freio na proporção do valor de cada um.


static func separar(j: float, omega_antes: float, omega: float, dt: float, externo: float, tau_motor: float,
		b_motor: float, b_mancal: float, carga: float, freio: float, carga_k: float) -> Dictionary:
	var constante: float = 0.0
	var parte_carga: float = 0.0
	if carga + freio > 0.0:
		constante = j * (omega - omega_antes) / dt - externo - tau_motor + (b_motor + b_mancal + carga_k) * omega
		parte_carga = carga / (carga + freio)
	return {
		"motor": tau_motor - b_motor * omega,
		"carga": constante * parte_carga - carga_k * omega,
		"freio": constante * (1.0 - parte_carga) if freio > 0.0 else 0.0,
		"atrito": -b_mancal * omega,
	}
