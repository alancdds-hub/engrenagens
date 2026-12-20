extends SceneTree
## Teste de integração da parte 1.3a (2/3) e da 1.3b-2: seleção e contorno de destaque na cena principal, com janela virtual.
## Fora do `checar.sh` porque precisa de janela (o `--check-only` do `checar.sh` já confere a sintaxe).
## Uso: timeout 120 xvfb-run -a -s "-screen 0 800x600x24" $G --path engrenagens --rendering-driver opengl3 \
##   --resolution 800x600 --script res://teste/integracao_selecao.gd
## Tudo entra pelo caminho normal (`Input.parse_input_event`): clique esquerdo no cilindro seleciona, clique no
## piso ou no vazio desmarca, botões e textos da tela, F, Espaço, 1, 3 e 7, inclusive nas vistas ortográficas.
## 1.3b-2: em todos esses passos conta também os contornos amarelos da cena (1 com peça selecionada, 0 sem);
## além disso, troca de peça, peça removida, peça liberada, `Peca.carregar` e `ListaPecas.carregar` com seleção.
## 1.4b-1: as setas dos eixos (`Manipulador`) aparecem na peça selecionada, seguem a peça, não entram em “Peças: N”
## nem no contorno, e as teclas W (mover) e E (girar) trocam o modo; no modo girar as setas somem.
## Fotos em `teste/saida/` (ignorada pelo Git). Sai com 0 (tudo ok) ou 1 (alguma falha). Render por software.

const TOLERANCIA_PX: float = 1.5

var _falhas: Array[String] = []
var _conferidas: int = 0
var _principal: Node = null
var _camera: CameraOrbital = null
var _cilindro: Peca = null


func _initialize() -> void:
	Input.use_accumulated_input = false
	_rodar()


func _rodar() -> void:
	var pacote := load("res://cenas/principal.tscn") as PackedScene
	if pacote == null:
		print("FALHA a cena principal nao carregou")
		quit(1)
		return
	_principal = pacote.instantiate()
	root.add_child(_principal)
	await _quadros(4)
	_camera = _achar_camera(_principal)
	if _camera == null or _principal.pecas == null or _principal.pecas.quantidade() != 1:
		print("FALHA cena inesperada (camera ou lista de pecas)")
		quit(1)
		return
	_cilindro = _principal.pecas.todas()[0]

	await _estado_inicial()
	await _clique_no_cilindro()
	await _outros_botoes_do_mouse()
	await _clique_no_piso()
	await _textos_deixam_passar()
	await _botoes_do_painel()
	await _teclas()
	await _enquadrar()
	await _contorno()
	await _vistas_ortograficas()
	await _contorno_com_carregar()
	await _manipulador()

	if _falhas.is_empty():
		print("ok    integracao_selecao (", _conferidas, " conferencias)")
		quit(0)
	else:
		for f in _falhas:
			print("FALHA ", f)
		print("TOTAL ", _falhas.size(), " falha(s) em ", _conferidas, " conferencias")
		quit(1)


# ---------------------------------------------------------------- cenários

func _estado_inicial() -> void:
	_conf(root.size == Vector2i(800, 600), "janela virtual deveria ter 800x600, tem %s" % [root.size])
	_conf(not _principal.selecao.tem(), "abre sem peça selecionada")
	_conf(_camera.vista == CameraOrbital.Vista.LIVRE, "abre em perspectiva livre")
	_conf(_texto_da_tela().contains("Selecionada: nenhuma"), "texto inicial mostra 'Selecionada: nenhuma'")
	_conf(_contornos_na_cena() == 0 and not _cilindro.destacada, "abre sem contorno")
	await _foto("sel_0_inicial.png")


## Clique esquerdo no centro do cilindro (perspectiva): seleciona e o texto mostra o nome e o id.
func _clique_no_cilindro() -> void:
	var p: Vector2 = _tela_do_cilindro()
	_conf(_dentro_da_tela(p), "cilindro aparece na tela (%s)" % [p])
	# Só soltar o botão (sem apertar) não seleciona.
	_mouse_botao(p, MOUSE_BUTTON_LEFT, false)
	await _quadros(2)
	_conf(not _principal.selecao.tem(), "soltar o botão sozinho não seleciona")
	await _clicar(p)
	_conf(_principal.selecao.id() == _cilindro.id, "clique esquerdo no cilindro seleciona (id %d)" % [_principal.selecao.id()])
	_conf(_texto_da_tela().contains("Selecionada: Cilindro 1 (id 1)"), "texto mostra 'Selecionada: Cilindro 1 (id 1)'")
	_conf(_cilindro.destacada and _contornos_na_cena() == 1, "clique no cilindro liga o contorno (%d na cena)" % [_contornos_na_cena()])
	await _foto("sel_1_selecionado.png")
	# Clicar de novo no mesmo lugar mantém a seleção e o mesmo contorno (sem recriar nem duplicar).
	var contorno_antes: Node = _cilindro.contorno
	await _clicar(p)
	_conf(_principal.selecao.id() == _cilindro.id, "segundo clique na mesma peça mantém a seleção")
	_conf(_cilindro.contorno == contorno_antes and _contornos_na_cena() == 1, "segundo clique mantém o mesmo contorno, sem duplicar")


## Botão direito e do meio em cima do cilindro (girar e deslocar) não selecionam.
func _outros_botoes_do_mouse() -> void:
	_principal.selecao.limpar()
	await _quadros(2)
	var p: Vector2 = _tela_do_cilindro()
	for b in [MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]:
		_mouse_botao(p, b, true)
		await _quadros(2)
		_mouse_botao(p, b, false)
		await _quadros(2)
		_conf(not _principal.selecao.tem(), "botão %d do mouse não seleciona" % [b])
		_conf(_contornos_na_cena() == 0 and not _cilindro.destacada, "botão %d do mouse não liga o contorno" % [b])


## Clique no piso (longe de tudo) desmarca; no piso com nada selecionado continua sem seleção.
func _clique_no_piso() -> void:
	await _clicar(_tela_do_cilindro())
	_conf(_principal.selecao.tem(), "(preparo) cilindro selecionado")
	var piso := Vector2(60.0, 300.0)
	await _clicar(piso)
	_conf(not _principal.selecao.tem(), "clique no piso desmarca")
	_conf(_contornos_na_cena() == 0 and not _cilindro.destacada and _cilindro.contorno == null, "clique no piso desliga o contorno")
	_conf(_texto_da_tela().contains("Selecionada: nenhuma"), "texto volta a 'Selecionada: nenhuma' depois do piso")
	await _clicar(piso)
	_conf(not _principal.selecao.tem(), "clique no piso sem seleção segue sem seleção")
	_conf(_contornos_na_cena() == 0, "clique no piso sem seleção segue sem contorno")
	await _foto("sel_2_desmarcado.png")


## Os textos de informação (canto) e de ajuda (rodapé) deixam o clique passar para a cena.
func _textos_deixam_passar() -> void:
	var info: Control = _principal._info
	var ajuda: Control = _principal._info.get_parent().get_child(1)
	for par in [["texto de informações", info], ["texto de ajuda", ajuda]]:
		var c: Control = par[1]
		var alvo: Vector2 = c.get_global_rect().get_center()
		_principal.selecao.limpar()
		await _levar_cilindro_para(alvo)
		await _clicar(alvo)
		_conf(_principal.selecao.id() == _cilindro.id, "clique em cima do %s seleciona o cilindro que está atrás" % [par[0]])
		_conf(_cilindro.destacada and _contornos_na_cena() == 1, "clique em cima do %s liga o contorno do cilindro que está atrás" % [par[0]])
		_conf(c.mouse_filter == Control.MOUSE_FILTER_IGNORE, "%s ignora o mouse" % [par[0]])


## Clique num botão do painel do relógio faz a ação do botão e NÃO seleciona nem desmarca.
func _botoes_do_painel() -> void:
	var relogio: RelogioSim = _principal.relogio
	var botoes: Array = [
		["Simular", _principal._botao_simular],
		["Passo", _principal._botao_passo],
		["velocidade 2×", _principal._botoes_velocidade[RelogioSim.VELOCIDADES.size() - 1]],
	]
	for item in botoes:
		var b: Button = item[1]
		var alvo: Vector2 = b.get_global_rect().get_center()
		for com_selecao in [false, true]:
			if relogio.rodando:
				relogio.pausar()
			_principal.selecao.limpar()
			await _levar_cilindro_para(alvo)
			if com_selecao:
				_principal.selecao.selecionar(_cilindro)
			var antes_tempo: float = relogio.tempo()
			var antes_rodando: bool = relogio.rodando
			var antes_vel: int = relogio.indice_velocidade
			await _clicar(alvo)
			var nome: String = "botão %s (%s)" % [item[0], "com peça selecionada" if com_selecao else "sem seleção"]
			_conf(_principal.selecao.tem() == com_selecao, "clique no %s não muda a seleção" % [nome])
			_conf(_contornos_na_cena() == (1 if com_selecao else 0) and _cilindro.destacada == com_selecao, "clique no %s não mexe no contorno (%d na cena)" % [nome, _contornos_na_cena()])
			match item[0]:
				"Simular":
					_conf(relogio.rodando != antes_rodando, "clique no %s liga ou desliga a simulação" % [nome])
				"Passo":
					_conf(relogio.tempo() >= antes_tempo, "clique no %s não volta o tempo" % [nome])
				_:
					_conf(relogio.indice_velocidade == RelogioSim.VELOCIDADES.size() - 1 and (antes_vel != relogio.indice_velocidade or com_selecao), "clique no %s muda a velocidade" % [nome])
			if relogio.rodando:
				relogio.pausar()
	# Foto do cilindro atrás do botão Simular.
	_principal.selecao.selecionar(_cilindro)
	await _levar_cilindro_para(_principal._botao_simular.get_global_rect().get_center())
	await _foto("sel_3_atras_do_botao.png")
	relogio.definir_velocidade(RelogioSim.INDICE_PADRAO)
	await _quadros(2)


## Espaço e as teclas 1, 3, 7 continuam valendo com seleção.
func _teclas() -> void:
	var relogio: RelogioSim = _principal.relogio
	_principal.selecao.selecionar(_cilindro)
	var antes: bool = relogio.rodando
	await _tecla(KEY_SPACE)
	_conf(relogio.rodando != antes, "Espaço liga ou desliga a simulação com peça selecionada")
	await _tecla(KEY_SPACE)
	_conf(relogio.rodando == antes, "Espaço de novo volta ao estado anterior")
	_conf(_cilindro.destacada and _contornos_na_cena() == 1, "Espaço não mexe no contorno")
	var vistas: Array = [[KEY_1, CameraOrbital.Vista.FRENTE], [KEY_3, CameraOrbital.Vista.LADO], [KEY_7, CameraOrbital.Vista.TOPO]]
	for par in vistas:
		await _tecla(par[0])
		_conf(_camera.vista == par[1], "tecla muda para a vista %s" % [CameraOrbital.nome_da_vista(par[1])])
		_conf(_principal.selecao.id() == _cilindro.id, "mudar de vista não mexe na seleção")
		_conf(_cilindro.destacada and _contornos_na_cena() == 1, "mudar para a vista %s não mexe no contorno" % [CameraOrbital.nome_da_vista(par[1])])
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	await _quadros(2)


## F com peça selecionada enquadra a peça; sem seleção enquadra o cubo.
func _enquadrar() -> void:
	var aspecto: float = float(root.size.x) / float(root.size.y)
	_principal.selecao.selecionar(_cilindro)
	_camera.azimute = CameraOrbital.AZIMUTE_INICIAL
	_camera.elevacao = CameraOrbital.ELEVACAO_INICIAL
	_camera.alvo = Vector3(9.0, 9.0, 9.0)
	_camera.distancia = 30.0
	_camera.zoom(0.0)
	await _tecla(KEY_F)
	var centro: Vector3 = _cilindro.centro_no_mundo()
	_conf(_camera.alvo.distance_to(centro) < 0.001, "F com seleção: alvo no centro da peça (%s)" % [_camera.alvo])
	var esperada: float = CameraOrbital.distancia_para_enquadrar(_cilindro.raio_de_enquadre(), _camera.fov, aspecto)
	_conf(absf(_camera.distancia - esperada) < 0.001, "F com seleção: distância %.3f m (esperada %.3f m)" % [_camera.distancia, esperada])
	var p: Vector2 = _tela_do_cilindro()
	_conf(p.distance_to(Vector2(root.size) * 0.5) < TOLERANCIA_PX, "F com seleção: peça no centro da tela (%s)" % [p])
	_conf(_cilindro.destacada and _contornos_na_cena() == 1, "F com seleção não mexe no contorno")
	await _foto("sel_4_enquadrada.png")
	# Clicar na peça enquadrada ainda seleciona.
	_principal.selecao.limpar()
	await _clicar(p)
	_conf(_principal.selecao.id() == _cilindro.id, "peça enquadrada se seleciona por clique no centro da tela")
	# Sem seleção: o cubo.
	await _clicar(Vector2(60.0, 300.0))
	_conf(not _principal.selecao.tem(), "(preparo) piso desmarca")
	await _tecla(KEY_F)
	_conf(_contornos_na_cena() == 0, "F sem seleção não liga contorno")
	_conf(_camera.alvo.distance_to(_principal.CENTRO_CUBO) < 0.001, "F sem seleção: alvo no centro do cubo (%s)" % [_camera.alvo])
	var esperada_cubo: float = CameraOrbital.distancia_para_enquadrar(_principal.RAIO_CUBO, _camera.fov, aspecto)
	_conf(absf(_camera.distancia - esperada_cubo) < 0.001, "F sem seleção: distância %.3f m (esperada %.3f m)" % [_camera.distancia, esperada_cubo])
	await _foto("sel_5_enquadra_cubo.png")


## Nas vistas ortográficas (1, 3, 7) o raio muda de origem por pixel: centro seleciona, vazio desmarca e a
## borda da silhueta separa dentro (4 px) de fora (4 px).
func _vistas_ortograficas() -> void:
	var casos: Array = [
		# [tecla, vista, ponto da borda no mundo (m)]
		[KEY_1, CameraOrbital.Vista.FRENTE, Vector3(1.95, 0.15, 0.5)],
		[KEY_3, CameraOrbital.Vista.LADO, Vector3(1.8, 0.3, 0.5)],
		[KEY_7, CameraOrbital.Vista.TOPO, Vector3(1.8, 0.15, 0.55)],
	]
	for caso in casos:
		var nome: String = CameraOrbital.nome_da_vista(caso[1])
		_principal.selecao.selecionar(_cilindro)
		await _tecla(caso[0])
		await _tecla(KEY_F) # enquadra o cilindro (peça selecionada), sem sair da vista
		_conf(_camera.vista == caso[1], "%s: F não sai da vista ortográfica" % [nome])
		_principal.selecao.limpar()
		await _quadros(2)
		var centro: Vector2 = _tela_do_cilindro()
		_conf(centro.distance_to(Vector2(root.size) * 0.5) < TOLERANCIA_PX, "%s: peça no centro da tela (%s)" % [nome, centro])
		await _clicar(centro)
		_conf(_principal.selecao.id() == _cilindro.id, "%s: clique no centro seleciona" % [nome])
		_conf(_cilindro.destacada and _contornos_na_cena() == 1, "%s: clique no centro liga o contorno" % [nome])
		await _clicar(Vector2(40.0, 100.0))
		_conf(not _principal.selecao.tem(), "%s: clique no vazio desmarca" % [nome])
		_conf(_contornos_na_cena() == 0, "%s: clique no vazio desliga o contorno" % [nome])
		var borda: Vector2 = _camera.unproject_position(caso[2])
		var fora_dir: Vector2 = (borda - centro).normalized()
		await _clicar(borda - fora_dir * 4.0)
		_conf(_principal.selecao.id() == _cilindro.id, "%s: clique 4 px dentro da borda seleciona" % [nome])
		_principal.selecao.limpar()
		await _clicar(borda + fora_dir * 4.0)
		_conf(not _principal.selecao.tem(), "%s: clique 4 px fora da borda não seleciona" % [nome])
		await _foto("sel_6_%s.png" % [str(caso[0])])
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)


## 1.3b-2: o contorno acompanha a seleção: liga no clique, some no vazio, passa de uma peça para outra e
## some quando a peça selecionada sai da lista ou é liberada. Fotos de perto, de longe e com duas peças.
func _contorno() -> void:
	var pecas: ListaPecas = _principal.pecas
	var sel: Selecao = _principal.selecao
	var segunda := PecaCilindro.new()
	segunda.position = Vector3(1.8, segunda.raio, 1.3)
	pecas.adicionar(segunda)
	_conf(pecas.quantidade() == 2, "(preparo) a segunda peça entrou na lista")
	sel.limpar()
	_enquadrar_as_duas()
	await _quadros(2)
	_conf(_contornos_na_cena() == 0 and not _cilindro.destacada and not segunda.destacada, "duas peças, sem seleção: sem contorno")
	await _foto("sel_7_duas_sem_selecao.png")

	# Clique na primeira liga só o contorno dela.
	await _clicar(_tela_da_peca(_cilindro))
	_conf(sel.peca() == _cilindro, "(preparo) clique escolhe a primeira peça")
	_conf(_cilindro.destacada and not segunda.destacada and _contornos_na_cena() == 1, "clique na primeira: só ela tem contorno (%d na cena)" % [_contornos_na_cena()])
	await _foto("sel_8_primeira_com_contorno.png")

	# Clique na segunda: o contorno passa da primeira para a segunda.
	await _clicar(_tela_da_peca(segunda))
	_conf(sel.peca() == segunda, "(preparo) clique escolhe a segunda peça")
	_conf(segunda.destacada and not _cilindro.destacada and _contornos_na_cena() == 1, "clique na segunda: o contorno passa para ela e some da primeira (%d na cena)" % [_contornos_na_cena()])
	_conf(_cilindro.contorno == null and segunda.contorno != null, "contorno da primeira foi liberado e o da segunda existe")
	await _foto("sel_9_segunda_com_contorno.png")

	# Voltar para a primeira.
	await _clicar(_tela_da_peca(_cilindro))
	_conf(_cilindro.destacada and not segunda.destacada and _contornos_na_cena() == 1, "voltar para a primeira: contorno volta a ela")

	# Clique no vazio desliga.
	await _clicar(Vector2(40.0, 300.0))
	_conf(not sel.tem() and _contornos_na_cena() == 0 and not _cilindro.destacada, "clique no vazio desliga o contorno")

	# Peça selecionada que sai da lista (ainda existe, sem free): contorno desligado, seleção limpa.
	sel.selecionar(segunda)
	await _quadros(2)
	_conf(segunda.destacada and _contornos_na_cena() == 1, "(preparo) segunda selecionada com contorno")
	var removida: Peca = pecas.remover(segunda.id)
	await _quadros(2)
	_conf(removida == segunda and not sel.tem(), "remover a peça selecionada limpa a seleção")
	_conf(not removida.destacada and _contornos_na_cena() == 0, "remover a peça selecionada desliga o contorno dela (%d na cena)" % [_contornos_na_cena()])
	_conf(_texto_da_tela().contains("Selecionada: nenhuma"), "texto volta a 'Selecionada: nenhuma' ao remover a peça selecionada")
	removida.free()

	# Peça selecionada removida e liberada (caminho normal): nada sobra e a primeira volta a ter contorno.
	var terceira := PecaCilindro.new()
	terceira.position = Vector3(1.8, terceira.raio, 1.3)
	pecas.adicionar(terceira)
	sel.selecionar(terceira)
	await _quadros(2)
	_conf(terceira.destacada and _contornos_na_cena() == 1, "(preparo) terceira selecionada com contorno")
	var tirada: Peca = pecas.remover(terceira.id)
	tirada.free()
	await _quadros(2)
	_conf(not sel.tem() and _contornos_na_cena() == 0, "peça selecionada liberada: sem seleção e sem contorno sobrando (%d na cena)" % [_contornos_na_cena()])
	sel.selecionar(_cilindro)
	await _quadros(2)
	_conf(_cilindro.destacada and _contornos_na_cena() == 1, "depois de liberar a outra, selecionar a primeira liga o contorno")
	_conf(pecas.quantidade() == 1, "(preparo) só a primeira peça ficou na lista")

	# De perto e de longe, com a primeira selecionada (fotos).
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	_camera.azimute = CameraOrbital.AZIMUTE_INICIAL
	_camera.elevacao = CameraOrbital.ELEVACAO_INICIAL
	for par in [["perto", 0.8], ["longe", 6.0]]:
		_camera.alvo = _cilindro.centro_no_mundo()
		_camera.distancia = par[1]
		_camera.zoom(0.0)
		await _quadros(2)
		_conf(_contornos_na_cena() == 1, "contorno existe a %s m" % [str(par[1])])
		await _foto("sel_10_contorno_%s.png" % [par[0]])


## 1.3b-2, por último (libera a peça de teste): `Peca.carregar` na própria peça selecionada mantém seleção
## e contorno; `ListaPecas.carregar` troca as peças (a selecionada é liberada) e não deixa contorno sobrando.
func _contorno_com_carregar() -> void:
	var pecas: ListaPecas = _principal.pecas
	var sel: Selecao = _principal.selecao
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	sel.selecionar(_cilindro)
	await _quadros(2)
	_conf(_cilindro.destacada and _contornos_na_cena() == 1, "(preparo) cilindro selecionado com contorno")
	var d: Dictionary = _cilindro.dados()
	d["raio"] = 0.2
	var erro: String = _cilindro.carregar(d)
	await _quadros(2)
	_conf(erro == "", "Peca.carregar na própria peça aceita os dados (%s)" % [erro])
	_conf(sel.peca() == _cilindro and _cilindro.destacada and _contornos_na_cena() == 1, "Peca.carregar na peça selecionada mantém seleção e um só contorno")

	erro = pecas.carregar(pecas.dados())
	await _quadros(2)
	_conf(erro == "", "ListaPecas.carregar aceita os dados da própria lista (%s)" % [erro])
	_conf(not sel.tem() and _contornos_na_cena() == 0, "ListaPecas.carregar com peça selecionada: sem seleção e sem contorno sobrando (%d na cena)" % [_contornos_na_cena()])
	_conf(pecas.quantidade() == 1, "ListaPecas.carregar mantém uma peça")
	_cilindro = pecas.todas()[0]
	_conf(not _cilindro.destacada and _cilindro.contorno == null, "a peça nova da lista carregada não vem com contorno")
	# Clicar na peça nova volta a ligar o contorno.
	_camera.alvo = _cilindro.centro_no_mundo()
	_camera.distancia = 1.5
	_camera.zoom(0.0)
	await _quadros(2)
	await _clicar(_tela_do_cilindro())
	_conf(sel.peca() == _cilindro and _cilindro.destacada and _contornos_na_cena() == 1, "clique na peça carregada liga o contorno")


## 1.4b-1: setas dos eixos na peça selecionada e teclas W e E. Roda por último (usa a peça nova da lista carregada).
func _manipulador() -> void:
	var pecas: ListaPecas = _principal.pecas
	var sel: Selecao = _principal.selecao
	var man: Manipulador = _principal.manipulador
	var mudancas: Array[int] = [0]
	man.modo_mudou.connect(func() -> void: mudancas[0] += 1)
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	_camera.azimute = CameraOrbital.AZIMUTE_INICIAL
	_camera.elevacao = CameraOrbital.ELEVACAO_INICIAL
	_camera.alvo = _cilindro.centro_no_mundo()
	_camera.distancia = 1.2
	_camera.zoom(0.0)
	sel.limpar()
	await _quadros(2)

	# Sem seleção: as setas existem na cena (escondidas), o modo é mover e nada muda no resto.
	_conf(man.get_parent() == _principal and man.get_parent() != pecas, "o manipulador é filho da cena principal, fora da lista de peças")
	_conf(man.modo == Manipulador.Modo.MOVER, "abre no modo mover")
	_conf(not man.visible and _setas_visiveis() == 0, "sem peça selecionada as setas não aparecem")
	_conf(_texto_da_tela().contains("Modo: mover"), "texto da tela mostra 'Modo: mover'")
	_conf(pecas.quantidade() == 1 and _texto_da_tela().contains("Peças: 1"), "sem seleção: 'Peças: 1'")

	# Clique na peça: setas aparecem no centro dela, com o tamanho certo; sem contorno nas setas; contagem igual.
	await _clicar(_tela_do_cilindro())
	_conf(sel.peca() == _cilindro, "(preparo) clique escolhe o cilindro")
	_conf(man.visible and _setas_visiveis() == 6, "peça selecionada no modo mover: 3 setas visíveis (%d malhas)" % [_setas_visiveis()])
	_conf(man.position.distance_to(_cilindro.centro_no_mundo()) < 1e-6, "as setas ficam no centro da peça (%s)" % [man.position])
	var comprimento: float = Manipulador.comprimento_para(_cilindro.raio_de_enquadre())
	_conf(absf(man.scale.x - comprimento) < 1e-6 and absf(man.scale.y - comprimento) < 1e-6 and absf(man.scale.z - comprimento) < 1e-6, "comprimento das setas = 1,6 × raio de enquadre (%.4f m)" % [man.scale.x])
	for eixo in 3:
		var esperada: Vector3 = _cilindro.centro_no_mundo() + Manipulador.direcao_do_eixo(eixo) * comprimento
		_conf(man.ponta_no_mundo(eixo).distance_to(esperada) < 1e-5, "ponta da seta %d no lugar certo" % [eixo])
		_conf(_dentro_da_tela(_camera.unproject_position(man.ponta_no_mundo(eixo))), "ponta da seta %d aparece na tela" % [eixo])
	_conf(_contornos_na_cena() == 1 and _cilindro.destacada, "as setas não ganham contorno: só 1 contorno na cena (%d)" % [_contornos_na_cena()])
	_conf(pecas.quantidade() == 1 and _texto_da_tela().contains("Peças: 1"), "as setas não entram em 'Peças: N'")
	_conf(not _tem_seta_na_lista(pecas), "nenhuma seta dentro da lista de peças")
	await _foto("man_1_mover.png")

	# As setas não pegam o clique da seleção: clicar no centro da peça (onde as setas estão) mantém a seleção.
	await _clicar(_tela_do_cilindro())
	_conf(sel.peca() == _cilindro and man.visible, "clicar no centro, onde estão as setas, mantém a peça selecionada")

	# E liga o modo girar: setas somem, seleção e contorno ficam; o texto muda.
	await _tecla(KEY_E)
	_conf(man.modo == Manipulador.Modo.GIRAR and mudancas[0] == 1, "E liga o modo girar (1 aviso)")
	_conf(not man.setas_visiveis() and man.anel_visivel() and _setas_visiveis() == 0, "no modo girar as setas somem e o anel aparece")
	_conf(sel.peca() == _cilindro and _cilindro.destacada and _contornos_na_cena() == 1, "E não mexe na seleção nem no contorno")
	_conf(_texto_da_tela().contains("Modo: girar"), "texto da tela mostra 'Modo: girar'")
	await _foto("man_2_girar.png")
	await _tecla(KEY_E)
	_conf(man.modo == Manipulador.Modo.GIRAR and mudancas[0] == 1, "E de novo no modo girar não muda nem avisa")

	# Selecionar outra coisa no modo girar não traz as setas de volta.
	await _clicar(Vector2(40.0, 300.0))
	_conf(not sel.tem() and _setas_visiveis() == 0, "modo girar sem seleção: sem setas")
	await _clicar(_tela_do_cilindro())
	_conf(sel.peca() == _cilindro and _setas_visiveis() == 0, "modo girar com peça selecionada: sem setas")

	# Ctrl+W e Ctrl+E não trocam o modo.
	await _tecla_com_ctrl(KEY_W)
	_conf(man.modo == Manipulador.Modo.GIRAR and mudancas[0] == 1, "Ctrl+W não troca o modo")

	# W volta ao modo mover: as setas voltam na peça selecionada.
	await _tecla(KEY_W)
	_conf(man.modo == Manipulador.Modo.MOVER and mudancas[0] == 2, "W volta ao modo mover (2 avisos)")
	_conf(man.visible and _setas_visiveis() == 6 and sel.peca() == _cilindro, "W com peça selecionada: as setas voltam")
	_conf(_texto_da_tela().contains("Modo: mover"), "texto volta a 'Modo: mover'")
	await _tecla(KEY_W)
	_conf(mudancas[0] == 2, "W de novo no modo mover não avisa")
	await _tecla_com_ctrl(KEY_E)
	_conf(man.modo == Manipulador.Modo.MOVER and mudancas[0] == 2, "Ctrl+E não troca o modo")

	# Outras teclas (vistas, Espaço) não mexem no modo nem nas setas.
	for codigo in [KEY_1, KEY_3, KEY_7, KEY_SPACE, KEY_SPACE, KEY_F]:
		await _tecla(codigo)
		_conf(man.modo == Manipulador.Modo.MOVER and man.visible and mudancas[0] == 2, "tecla %s não mexe no modo nem nas setas" % [OS.get_keycode_string(codigo)])
	await _foto("man_3_topo.png")
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)

	# A peça se mexe sem sinal: as setas acompanham no quadro seguinte.
	var antes: Vector3 = _cilindro.position
	_cilindro.position = antes + Vector3(0.4, 0.0, -0.3)
	await _quadros(2)
	_conf(man.position.distance_to(_cilindro.centro_no_mundo()) < 1e-6, "as setas acompanham a peça que se mexeu (%s)" % [man.position])
	_cilindro.position = antes
	await _quadros(2)

	# Duas peças: as setas passam de uma para a outra, uma só vez.
	var segunda := PecaCilindro.new()
	segunda.position = Vector3(1.8, segunda.raio, 1.3)
	pecas.adicionar(segunda)
	sel.selecionar(segunda)
	await _quadros(2)
	_conf(man.position.distance_to(segunda.centro_no_mundo()) < 1e-6 and _setas_visiveis() == 6, "troca de peça: as setas vão para a segunda (6 malhas visíveis)")
	_conf(_contar_manipuladores() == 1, "só existe um manipulador na cena")
	_conf(_texto_da_tela().contains("Peças: 2"), "com duas peças o texto diz 'Peças: 2' (as setas não contam)")

	# Peça pequena e peça grande: tamanho mínimo de 10 cm e proporcional ao raio de enquadre.
	segunda.definir_raio(0.01)
	segunda.definir_comprimento(0.01)
	await _quadros(2)
	_conf(absf(man.scale.x - Manipulador.COMPRIMENTO_MIN) < 1e-6, "peça minúscula: setas de 10 cm (%.4f m)" % [man.scale.x])
	segunda.definir_raio(1.0)
	segunda.definir_comprimento(1.0)
	await _quadros(2)
	var grande: float = Manipulador.FATOR_COMPRIMENTO * segunda.raio_de_enquadre()
	_conf(absf(man.scale.x - grande) < 1e-5, "peça grande: setas de %.3f m (esperado %.3f m)" % [man.scale.x, grande])

	# Peça removida e liberada: as setas somem; a primeira volta a ter setas ao ser selecionada.
	var tirada: Peca = pecas.remover(segunda.id)
	tirada.free()
	await _quadros(2)
	_conf(not sel.tem() and not man.visible and _setas_visiveis() == 0, "peça selecionada liberada: as setas somem")
	sel.selecionar(_cilindro)
	await _quadros(2)
	_conf(man.visible and man.position.distance_to(_cilindro.centro_no_mundo()) < 1e-6, "selecionar a primeira de novo: as setas voltam nela")

	# Fotos de perto e de longe com as setas.
	_camera.azimute = CameraOrbital.AZIMUTE_INICIAL
	_camera.elevacao = CameraOrbital.ELEVACAO_INICIAL
	for par in [["perto", 0.8], ["longe", 6.0]]:
		_camera.alvo = _cilindro.centro_no_mundo()
		_camera.distancia = par[1]
		_camera.zoom(0.0)
		await _quadros(2)
		_conf(_setas_visiveis() == 6 and _contornos_na_cena() == 1, "setas e contorno existem a %s m" % [str(par[1])])
		await _foto("man_4_%s.png" % [par[0]])


# ---------------------------------------------------------------- ajudantes

func _conf(condicao: bool, mensagem: String) -> void:
	_conferidas += 1
	if not condicao:
		_falhas.append(mensagem)


func _quadros(n: int) -> void:
	for i in n:
		await process_frame


func _achar_camera(no: Node) -> CameraOrbital:
	for f in no.get_children():
		if f is CameraOrbital:
			return f as CameraOrbital
	return null


## Todo o texto dos Labels da tela, junto.
func _texto_da_tela() -> String:
	var partes: PackedStringArray = []
	var fila: Array[Node] = [_principal]
	while not fila.is_empty():
		var no: Node = fila.pop_back()
		if no is Label:
			partes.append((no as Label).text)
		fila.append_array(no.get_children())
	return "\n".join(partes)


func _tela_da_peca(p: Peca) -> Vector2:
	return _camera.unproject_position(p.centro_no_mundo())


## Câmera de fora, na perspectiva livre, vendo a primeira peça e a segunda (30 cm de diâmetro, 80 cm uma da outra).
func _enquadrar_as_duas() -> void:
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	_camera.azimute = CameraOrbital.AZIMUTE_INICIAL
	_camera.elevacao = CameraOrbital.ELEVACAO_INICIAL
	_camera.alvo = Vector3(1.8, 0.15, 0.9)
	_camera.distancia = 3.0
	_camera.zoom(0.0)


## Quantos contornos de destaque (malhas amarelas) existem na cena inteira.
func _contornos_na_cena() -> int:
	var n: int = 0
	var fila: Array[Node] = [_principal]
	while not fila.is_empty():
		var no: Node = fila.pop_back()
		if no is MeshInstance3D:
			var mat := (no as MeshInstance3D).material_override as StandardMaterial3D
			if mat != null and mat.albedo_color == PecaCilindro.COR_DESTAQUE:
				n += 1
		fila.append_array(no.get_children())
	return n


## Quantas malhas das setas (vermelha, verde, azul) estão visíveis na cena: 6 quando as três setas aparecem.
func _setas_visiveis() -> int:
	var n: int = 0
	var cores: Array[Color] = [Manipulador.COR_X, Manipulador.COR_Y, Manipulador.COR_Z]
	var fila: Array[Node] = [_principal]
	while not fila.is_empty():
		var no: Node = fila.pop_back()
		if no is MeshInstance3D:
			var mat := (no as MeshInstance3D).material_override as StandardMaterial3D
			if mat != null and cores.has(mat.albedo_color) and (no as MeshInstance3D).is_visible_in_tree():
				n += 1
		fila.append_array(no.get_children())
	return n


func _contar_manipuladores() -> int:
	var n: int = 0
	var fila: Array[Node] = [_principal]
	while not fila.is_empty():
		var no: Node = fila.pop_back()
		if no is Manipulador:
			n += 1
		fila.append_array(no.get_children())
	return n


## Alguma seta (Manipulador) dentro da lista de peças?
func _tem_seta_na_lista(lista: ListaPecas) -> bool:
	for f in lista.get_children():
		if not (f is Peca):
			return true
	return false


func _tecla_com_ctrl(codigo: Key) -> void:
	for apertado in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.ctrl_pressed = true
		e.pressed = apertado
		Input.parse_input_event(e)
		await _quadros(2)


func _tela_do_cilindro() -> Vector2:
	return _camera.unproject_position(_cilindro.centro_no_mundo())


func _dentro_da_tela(p: Vector2) -> bool:
	return p.x >= 0.0 and p.y >= 0.0 and p.x < root.size.x and p.y < root.size.y


## Desloca a câmera (como o botão do meio) até o centro do cilindro cair no ponto `p` da tela.
func _levar_cilindro_para(p: Vector2) -> void:
	_camera.definir_vista(CameraOrbital.Vista.LIVRE)
	_camera.alvo = _cilindro.centro_no_mundo()
	_camera.distancia = 1.0
	_camera.zoom(0.0)
	_camera.deslocar(p - Vector2(root.size) * 0.5, float(root.size.y))
	await _quadros(2)
	var onde: Vector2 = _tela_do_cilindro()
	_conf(onde.distance_to(p) < TOLERANCIA_PX, "(preparo) cilindro levado para %s ficou em %s" % [p, onde])


func _clicar(p: Vector2) -> void:
	_mouse_movimento(p)
	await _quadros(1)
	_mouse_botao(p, MOUSE_BUTTON_LEFT, true)
	await _quadros(2)
	_mouse_botao(p, MOUSE_BUTTON_LEFT, false)
	await _quadros(2)


func _mouse_movimento(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	e.global_position = p
	Input.parse_input_event(e)


func _mouse_botao(p: Vector2, indice: MouseButton, apertado: bool) -> void:
	var e := InputEventMouseButton.new()
	e.position = p
	e.global_position = p
	e.button_index = indice
	e.pressed = apertado
	e.button_mask = (1 << (indice - 1)) if apertado else 0
	Input.parse_input_event(e)


func _tecla(codigo: Key) -> void:
	for apertado in [true, false]:
		var e := InputEventKey.new()
		e.keycode = codigo
		e.physical_keycode = codigo
		e.pressed = apertado
		Input.parse_input_event(e)
		await _quadros(2)


func _foto(nome: String) -> void:
	await _quadros(2)
	var img: Image = root.get_texture().get_image()
	var pasta: String = ProjectSettings.globalize_path("res://teste/saida")
	DirAccess.make_dir_recursive_absolute(pasta)
	img.save_png(pasta + "/" + nome)
