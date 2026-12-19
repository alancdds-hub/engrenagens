extends RefCounted
## Check de exemplo (parte 0.2): mostra o formato de um check.
## `rodar()` devolve a lista de falhas; lista vazia = passou.
## Resposta de caderno, tolerância 0,1%: engrenagens 20:40 dão metade da rpm e o dobro do torque (sem perdas).


func rodar() -> Array:
	var erros: Array = []
	var dentes_motora: float = 20.0
	var dentes_movida: float = 40.0
	var rpm_entrada: float = 120.0
	var torque_entrada: float = 5.0 # N·m

	# relação = dentes da movida / dentes da motora
	# rpm de saída = rpm de entrada / relação; torque de saída = torque de entrada * relação
	var relacao: float = dentes_movida / dentes_motora
	var rpm_saida: float = rpm_entrada / relacao
	var torque_saida: float = torque_entrada * relacao

	if not _perto(rpm_saida, 60.0):
		erros.append("rpm de saida %s, esperado 60" % rpm_saida)
	if not _perto(torque_saida, 10.0):
		erros.append("torque de saida %s, esperado 10" % torque_saida)
	return erros


func _perto(valor: float, esperado: float) -> bool:
	return absf(valor - esperado) <= 0.001 * absf(esperado)
