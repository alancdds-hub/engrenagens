# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.8-5 (arredondar os números gravados e ida e volta com muitas peças)
BASE: 5c0023096f46c593e45e75a503057154ff0233a7
ARQUIVOS: scripts/pecas/peca.gd, scripts/nucleo/formato_projeto.gd, teste/checks (check novo)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (21/12/2026)
1.8-4 fechada: `Autosave` (2 min e ao fechar) e pergunta “Recuperar / Descartar” ao abrir. 31 checks e 15 integrações ok.

## Próximo passo exato
1.8-5: arredondar no que `Peca.dados` / `FormatoProjeto.para_texto` gravam (hoje 1,8 sai 1.79999995…) e check de ida e volta com muitas peças. Armadilha: o autosave compara TEXTO (`ha_o_que_recuperar`, `_ultimo`): salvar, abrir e salvar de novo tem de dar texto idêntico. Depois dela, a fila acaba: pedir “planeje a etapa 2”.

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh`. Integrações com janela (fora dele): `testes.md`, item 6b (`integracao_selecao`, `_arrasto`, `_giro`, `_painel`, `_campos`, `_cilindro`, `_excluir`, `_copiar`, `_botoes`, `_historico`, `_desfazer`, `_projeto`, `_arquivo`, `_autosave`; `_campo` só do componente). Se sobrar `user://autosave.json`, a pergunta trava as antigas: apagar.
- O painel cobre a direita da tela em 800×600 (e parte da ajuda): nas integrações, peça à esquerda do centro.
- Controle novo à esquerda ou no alto cobre o anel ou a peça (quebra `_giro` e `_selecao`): pôr na coluna da direita.
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input`. Novidade na entrada: estender em `principal_historico.gd`.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = “setas OU anel” (`setas_visiveis()`, `anel_visivel()`). Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z`; vale enquanto X e Y forem zero.
- `JSON.get_error_line()` conta a partir de 0 (somar 1 na frase). `FormatoProjeto.ler` prova numa `ListaPecas` descartável.
- GDScript: `-0.0` direto vira +0; `Vector3` guarda 32 bits (folga 1e-6); `lista.free()` libera as filhas; arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks com painel fora da cena imprimem “!is_inside_tree” (inofensivo).
- Materiais têm nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, que são recusados.
- Visual e jogo, não pedido mudar: raio maior enterra o cilindro no piso; caixa de “Comprimento” 9 px mais estreita; texto ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V/Z/Y; contorno cresce com a distância; grade de 10 cm e 1 cm (`arte.md`); anel de perfil não pega clique (de propósito).
- Renomear não atualiza “Selecionada:” no topo até a câmera mexer (desfazer e refazer atualizam).
- Sem seleção o painel some (e o botão Colar junto; Ctrl+V segue). Desfazer exclusão não volta a seleção. Colar repetido empilha no mesmo lugar; perto de 10.000 m falha sem aviso.
- Abrir substitui sem perguntar (o não salvo se perde); há um só arquivo salvo. Testes trocam `caminho_projeto` e `caminho_autosave` (este antes do `add_child`).
- Autosave: com a pergunta aberta o X da janela não fecha (responder antes; Espaço = Recuperar). No navegador, fechar a aba não avisa: vale o de 2 min.
- `ConfirmationDialog`: pedido de fechar conta como o botão de cancelar; para escolha que apaga, usar `AcceptDialog` + `add_button`.
- Diálogo: sem o do sistema, o do Godot tem “Path”, “File” e a pergunta de substituir em inglês. Navegador nunca testado (sem export web).
- Nada testado com mouse e placa de vídeo de verdade. Só o Planejador mexe no `docs/roadmap/`.
- GitHub: `tool_search` antes; ler pelo hash. Sem rede: tentar mesmo assim (`github.com`, `release-assets.githubusercontent.com`).
