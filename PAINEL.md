# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.7-5 (Ctrl+Z e Ctrl+Y, botões e texto “Desfeito: …”; integração)
ESFORCO: Alto
BASE: 51e1891aa86ba86133b30ff3437aa649c8c3083a
ARQUIVOS: engrenagens/scripts/principal_historico.gd, engrenagens/teste/integracao_desfazer.gd (novo), engrenagens/MAPA.md
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (21/12/2026)
1.7-4 fechada: mover, girar, painel, colar e excluir entram no histórico (`LigacaoHistorico`; a cena usa `principal_historico.gd`). Ainda sem Ctrl+Z. 26 checks ok.

## Próximo passo exato
1.7-5: em `principal_historico.gd`, sobrescrever `_unhandled_input` (chamar `super`) para Ctrl+Z e Ctrl+Y via `ligacao.historico`; com foco em `LineEdit`, deixar com o campo. Antes de desfazer: `manipulador.terminar_gesto()`. Depois: `_atualizar_info()`. Botões ligam por `historico.mudou` (`pode_desfazer`/`pode_refazer`); texto “Desfeito: ” + `comando.nome`. Desfazer exclusão não volta a seleção sozinho.

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh`. Integrações com janela (fora dele): `testes.md`, item 6b (`integracao_selecao`, `_arrasto`, `_giro`, `_painel`, `_campos`, `_cilindro`, `_excluir`, `_copiar`, `_botoes`, `_historico`; `_campo` só do componente).
- O painel cobre a direita da tela em 800×600 (e parte da ajuda): nas integrações, peça à esquerda do centro.
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input`. Novidade na entrada: estender em `principal_historico.gd`.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = “setas OU anel” (`setas_visiveis()`, `anel_visivel()`). Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z`; vale enquanto X e Y forem zero.
- GDScript: `-0.0` direto vira +0; `Vector3` guarda 32 bits (folga 1e-6); `lista.free()` libera as filhas; arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks com painel fora da cena imprimem “!is_inside_tree” (inofensivo).
- Materiais têm nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, que são recusados.
- Visual e jogo, não pedido mudar: raio maior enterra o cilindro no piso; caixa de “Comprimento” 9 px mais estreita; texto ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V; contorno cresce com a distância; grade de 10 cm e 1 cm (`arte.md`); anel de perfil não pega clique (de propósito).
- Renomear não atualiza “Selecionada:” no topo até a câmera mexer (já era assim).
- Sem seleção o painel some (e o botão Colar junto; Ctrl+V segue). Colar repetido empilha no mesmo lugar; perto de 10.000 m falha sem aviso.
- Nada testado com mouse e placa de vídeo de verdade. Só o Planejador mexe no `docs/roadmap/`.
- GitHub: `tool_search` antes; ler pelo hash. Sem rede: tentar mesmo assim (`github.com`, `release-assets.githubusercontent.com`).
