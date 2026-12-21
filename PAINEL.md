# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 2.1-1 (peça eixo)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
BASE: 3d1778e512f71483d042b812d16877c4d84bafed
ARQUIVOS: scripts/pecas/peca_eixo.gd, scripts/pecas/lista_pecas.gd, teste/checks/check_eixo.gd, MAPA.md

## Onde parou (21/12/2026)
Etapa 2 planejada: 25 partes na `FILA.md`. Nenhum código mudou. Etapa 1 completa.

## Próximo passo exato
2.1-1: `scripts/pecas/peca_eixo.gd` herda `PecaCilindro` (assim `CamposCilindro` já serve), tipo “eixo” em `ListaPecas.criar_por_tipo`, e `check_eixo.gd`. Sem botão ainda (é a 2.1-2).

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh`. Integrações com janela (`teste/integracao_*.gd`) ficam fora dele: `testes.md`, item 6b. Se sobrar `user://autosave.json`, a pergunta trava as antigas: apagar.
- O painel cobre a direita da tela em 800×600: nas integrações, peça à esquerda do centro.
- Controle novo à esquerda ou no alto cobre o anel ou a peça (quebra `_giro` e `_selecao`): pôr na coluna da direita.
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input`. Novidade na entrada: estender em script filho.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = “setas OU anel” (`setas_visiveis()`, `anel_visivel()`). Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z`; vale enquanto X e Y forem zero.
- `JSON.get_error_line()` conta a partir de 0. `FormatoProjeto.ler` prova numa `ListaPecas` descartável.
- Posição e giro gravam com 7 casas (`Peca.arredondar`).
- GDScript: `-0.0` direto vira +0; `Vector3` guarda 32 bits (folga 1e-6); `lista.free()` libera as filhas; arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks com painel fora da cena imprimem “!is_inside_tree” (inofensivo).
- Materiais têm nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, que são recusados.
- Visual, não pedido mudar: raio maior enterra o cilindro no piso; caixa de “Comprimento” 9 px mais estreita; texto ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V/Z/Y; contorno cresce com a distância; falta grade de 10 cm e 1 cm (`arte.md`); anel de perfil não pega clique (de propósito).
- Renomear não atualiza “Selecionada:” no topo até a câmera mexer.
- Sem seleção o painel some (e o Colar junto). Desfazer exclusão não volta a seleção. Colar repetido empilha; perto de 10.000 m falha sem aviso.
- Abrir substitui sem perguntar; há um só arquivo salvo. Testes trocam `caminho_projeto` e `caminho_autosave` (este antes do `add_child`).
- Autosave: com a pergunta aberta o X não fecha (Espaço = Recuperar). No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar conta como cancelar; para escolha que apaga, `AcceptDialog` + `add_button`.
- Diálogo do Godot tem textos em inglês. Navegador nunca testado; nada testado com mouse e placa de vídeo de verdade.
- GitHub: `tool_search` antes; ler pelo hash. Sem rede: tentar mesmo assim.
