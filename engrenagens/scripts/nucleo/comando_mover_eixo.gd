class_name ComandoMoverEixo
extends ComandoMudarPropriedade
## Passo “mover eixo” ou “girar eixo” (parte 2.2-4): leva junto os volantes presos nele, no mesmo passo de desfazer.
## Como o `ComandoMudarPropriedade`, é criado com o eixo já no lugar novo; os volantes andam no `aplicar`.

var _levados: Dictionary = {} # id do volante -> ComandoMudarPropriedade dele


func _init(lista: ListaPecas, eixo: PecaEixo, campo: String, dados_antes: Dictionary) -> void:
	super(lista, eixo, campo, dados_antes)
	if nao_muda_nada():
		return
	var de: Vector3 = Peca.vetor3(dados_antes["posicao"])
	var giro: float = eixo.rotation.z - float(dados_antes["rotacao"][2])
	if eixo.position.is_equal_approx(de) and is_zero_approx(giro):
		return # só a ligação mudou
	var dir: Vector3 = eixo.basis.z.normalized()
	for volante in EncaixeVolante.volantes_de(lista, eixo.id):
		var antes: Dictionary = volante.dados()
		# Posto de novo na linha (e não somado ao passo): o erro de 32 bits não se acumula ao longo do arrasto.
		volante.position = eixo.position + dir * (volante.position - de).dot(dir)
		if not is_zero_approx(giro):
			volante.rotation.z = wrapf(volante.rotation.z + giro, -PI, PI)
		var comando := ComandoMudarPropriedade.new(lista, volante, campo, antes)
		volante.carregar(antes) # quem move é o `aplicar`
		if not comando.nao_muda_nada():
			_levados[volante.id] = comando


func aplicar() -> bool:
	if not super():
		return false
	for comando: ComandoMudarPropriedade in _levados.values():
		comando.aplicar()
	return true


func desfazer() -> bool:
	if not super():
		return false
	for comando: ComandoMudarPropriedade in _levados.values():
		comando.desfazer()
	return true


func juntar(outro: Comando) -> bool:
	if not super(outro):
		return false
	var novo := outro as ComandoMoverEixo
	if novo != null:
		for id: int in novo._levados:
			if _levados.has(id):
				_levados[id].juntar(novo._levados[id])
			else:
				_levados[id] = novo._levados[id]
	return true
