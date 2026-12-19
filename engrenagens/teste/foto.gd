extends SceneTree
## Tira uma foto (PNG) de uma cena e sai. Precisa de janela (no ambiente de trabalho: xvfb-run).
## Uso: xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 \
##   --resolution 800x600 --script res://teste/foto.gd -- res://cenas/principal.tscn foto.png
## Os dois argumentos depois de `--` são opcionais (padrão: cena principal e foto.png).
## A foto vai para `teste/saida/` (ignorada pelo Git). Render por software: não mede desempenho.


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var cena: String = "res://cenas/principal.tscn"
	var nome: String = "foto.png"
	if args.size() > 0:
		cena = args[0]
	if args.size() > 1:
		nome = args[1].get_file()
	var pacote := load(cena) as PackedScene
	if pacote == null:
		print("FALHA cena nao carregou: ", cena)
		quit(1)
		return
	root.add_child(pacote.instantiate())
	_tirar(nome)


func _tirar(nome: String) -> void:
	# Espera alguns quadros para a cena montar e desenhar.
	for i in 3:
		await process_frame
	var img: Image = root.get_texture().get_image()
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	var erro: int = img.save_png(pasta + "/" + nome)
	if erro != OK:
		print("FALHA ao salvar a foto, erro ", erro)
		quit(1)
		return
	print("foto salva em teste/saida/", nome)
	quit(0)
