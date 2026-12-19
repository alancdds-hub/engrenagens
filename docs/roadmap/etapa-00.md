# Etapa 0: projeto Godot e testes

Objetivo: um projeto Godot que abre e roda, com cena 3D navegável, relógio de simulação e testes automáticos. O usuário vê: piso com grade, câmera que gira, relógio e botões de play e pausa.
Ler antes: `docs/regras/codigo.md` e `docs/regras/testes.md`.
Versão: **Godot 4.8-stable** (padrão, não a .NET), verificada em 19/12/2026: baixa, roda sem janela, lê a configuração do Jolt e tira imagem por render de software. Não trocar de versão sem o usuário pedir.

- 0.1 projeto Godot em `engrenagens/` (`project.godot` e cena principal mínima, modelos abaixo; renderizador Compatibility, Jolt, idioma pt_BR). No ambiente de trabalho: baixar o Godot e rodar `--import` e `--headless` (comandos em `testes.md`); se algo diferir do verificado, corrigir o `testes.md`. Se não baixar, avisar o usuário (liberar a rede) e seguir em modo cuidadoso.
- 0.2 testes: `engrenagens/teste/rodar.gd` (modelo abaixo), um check de exemplo, check estático (`--check-only` em laço sobre todos os scripts), script de imagem (modelo abaixo); anotar em `testes.md` como rodar
- 0.3 `scripts/nucleo/unidades.gd`: conversões, formato pt-BR (1.234,5), leitura de “1,5 kg”; testes
- 0.4 cena base: câmera orbital (órbita, deslocar, zoom, enquadrar), piso com grade de 1 m, luz, escala visível; vistas ortográficas (frente, lado, topo)
- 0.5 laço de simulação em passo fixo (sub-passos de 1/240 s dentro de `_physics_process`; o motor roda a 60 Hz por padrão, então são 4 sub-passos por quadro de física), separado do desenho; play, pausa, câmera lenta; relógio na tela; proteção contra NaN que pausa e avisa na tela

## Modelos testados em 19/12/2026 (Godot 4.8-stable)
`project.godot` mínimo (acrescentar nome, idioma e o que a parte pedir):
```
config_version=5

[application]

config/name="Engrenagens"
run/main_scene="res://cenas/principal.tscn"
config/features=PackedStringArray("4.8", "GL Compatibility")

[physics]

3d/physics_engine="Jolt Physics"

[rendering]

renderer/rendering_method="gl_compatibility"
renderer/rendering_method.mobile="gl_compatibility"
```
Cena principal mínima (`cenas/principal.tscn`; o resto é montado por código no script):
```
[gd_scene load_steps=2 format=3]

[ext_resource type="Script" path="res://scripts/principal.gd" id="1"]

[node name="Raiz" type="Node3D"]
script = ExtResource("1")
```
Executor de testes (`teste/rodar.gd`; cada check em `teste/checks/*.gd` tem `func rodar() -> Array`, lista vazia = passou; nunca trava: se um check não carrega, conta como falha):
```
extends SceneTree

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
```
Imagem (no `_ready` de uma cena com câmera e luz, depois de montar o que quer ver). A pasta `teste/saida/` é ignorada pelo Git e não existe num projeto novo: criar antes de salvar, senão o `save_png` falha com erro 7:
```
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://teste/saida"))
	img.save_png("res://teste/saida/foto.png")
	get_tree().quit(0)
```
