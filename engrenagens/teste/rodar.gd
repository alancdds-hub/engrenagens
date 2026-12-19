extends SceneTree
## Executor de testes (parte 0.2). Roda todo `teste/checks/*.gd`.
## Cada check tem `func rodar() -> Array`: lista vazia = passou; cada texto da lista é uma falha.
## Nunca trava: se um check não carrega, conta como falha. Sai com 0 (tudo ok) ou 1 (alguma falha).
## Uso: timeout 60 $G --headless --path engrenagens --script res://teste/rodar.gd


func _init() -> void:
	var falhas: int = 0
	var dir := DirAccess.open("res://teste/checks")
	if dir == null:
		print("FALHA pasta teste/checks nao encontrada")
		quit(1)
		return
	var nomes: Array[String] = []
	for f in dir.get_files():
		if f.ends_with(".gd"):
			nomes.append(f)
	nomes.sort()
	for n in nomes:
		var s: GDScript = load("res://teste/checks/" + n) as GDScript
		if s == null or not s.can_instantiate():
			falhas += 1
			print("FALHA ", n, " nao carregou (erro de script, ou faltou rodar --import)")
			continue
		var obj = s.new()
		var erros: Array = obj.rodar()
		if erros.is_empty():
			print("ok    ", n)
		else:
			falhas += 1
			print("FALHA ", n, " ", erros)
	print("TOTAL ", nomes.size(), " checks, ", falhas, " falha(s)")
	quit(1 if falhas > 0 else 0)
