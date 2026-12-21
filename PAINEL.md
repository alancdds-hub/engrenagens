# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 2.4-1 (peça motor)
BASE: 5342515fa59efe9601ea6f357692be35691f4218
ARQUIVOS: peca_motor.gd, encaixe (eixo/volante na saída), lista_pecas, formato_projeto, botoes_adicionar, check novo, MAPA.md (ainda não gravados)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (21/12/2026)
2.3-4 feita (estabilidade; integrador intacto).

## Próximo passo exato
2.4-1 (Alto): `PecaMotor` (`peca_motor.gd`, tipo “motor”, modelo `PecaMancal`), rpm alvo e torque máximo; registrar em `ListaPecas.criar_por_tipo`, `FormatoProjeto`, `BotoesAdicionar`; eixo ou volante prende na saída (modelo `EncaixeMancal`). Check novo; linha no `MAPA.md`.

## Avisos que valem sempre
- Integrador: `angulo` acumula (`SimRotacao` usa `fposmod(θ, TAU)`). Torque que depende do ângulo: estável só com ωn·dt < 2 (2,017 explode). Carga proporcional à rpm (2.5-2): usar `b`, não `torque = −c·ω`.
- Nada gira na tela até o motor (2.4): para ver, `simulacao.integrador(eixo).omega = x`. `zerar()` não tem botão. O giro simulado não aparece em `rotation` nem em “Giro Z”.
- Um eixo prende num mancal só, e o furo recebe um eixo. O raio do eixo não é conferido (furo fixo de 25 mm). Mancal movido não leva o eixo. Mudar ligação não emite `lista.mudou`.
- Volante só encaixa arrastando o volante (não o eixo até ele); sobreposição não é conferida. Colar eixo não copia volantes.
- Arrasto cortado por tecla (W, E, Ctrl+V) não encaixa nem solta.
- Sobrou `user://autosave.json`? A pergunta trava as integrações: apagar.
- O painel cobre a direita em 800×600: nas integrações, peça à esquerda do centro.
- Controle novo à esquerda ou no alto cobre o anel ou a peça (quebra `_giro` e `_selecao`): pôr na coluna da direita.
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input`. Novidade na entrada: estender em script filho.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = setas OU anel (`setas_visiveis()`, `anel_visivel()`). Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z` (X e Y zero). Posição e giro gravam com 7 casas.
- GDScript: `-0.0` direto vira +0; `Vector3` guarda 32 bits (folga 1e-6); `lista.free()` libera as filhas; arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks imprimem “!is_inside_tree” e vazamento (inofensivo); integrações antigas imprimem “N conferidas”, não “ok”.
- Materiais têm nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, que são recusados.
- kg·m² é formatado em `campos_inercia.gd` (`Unidades` não tem a grandeza). Em 800×600 o bloco de J só aparece rolando o painel.
- Visual, não pedido mudar: raio maior enterra o cilindro no piso; texto ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V/Z/Y; contorno cresce com a distância; falta grade de 10 cm e 1 cm; anel de perfil não pega clique (de propósito).
- Renomear não atualiza “Selecionada:” até a câmera mexer. O cilindro de teste ainda nasce na cena.
- A linha “Adicionar:” cresce para a esquerda a cada botão: conferir integrações (motor, 2.4-1).
- Adicionar repetido empilha no mesmo ponto. Peça nova não nasce no cubo de escala nem sob o piso.
- Sem seleção o painel some (e o Colar). Desfazer exclusão não volta a seleção. Colar repetido empilha; perto de 10.000 m falha sem aviso.
- Abrir substitui sem perguntar; um só arquivo salvo. Testes trocam os caminhos (autosave antes do `add_child`).
- Autosave: com a pergunta aberta o X não fecha (Espaço = Recuperar). No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar = cancelar; escolha que apaga: `AcceptDialog` + `add_button`.
- Diálogo do Godot em inglês. Navegador, mouse e placa de vídeo reais nunca testados.
- Repositório público: `git clone` serve.
