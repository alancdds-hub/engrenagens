# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.5-3 e 1.5-4 juntas (pedido do usuário, ambas Alto): campos de nome, posição, giro, passos, material e massa
BASE: d73417a1bd3c3b2e2e41c4f1a5379fafc9e6cf69
ULTIMO_COMMIT_DA_PARTE: d73417a1bd3c3b2e2e41c4f1a5379fafc9e6cf69
ARQUIVOS: scripts/ui/campos_material.gd, painel_propriedades.gd, principal.gd (1 linha, se precisar), check_campos_material.gd, integracao_campos.gd, MAPA, FILA, historico
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
RETOMADA: 6ª conversa nova (20/12/2026) assumiu a trava. A 5ª gravou código: eeba2d3 (A: `CampoTexto`, limites e derivado no `CampoUnidade`, `check_campos_basicos`) e d73417a (B: `CamposPosicao` no painel, nome editável, `check_campos_posicao`). Falta: material e massa (1.5-4), integração com janela, MAPA, FILA, histórico. Gravar em commits pequenos.

## Onde parou (20/12/2026)
1.5-2 fechada (`CampoUnidade`). 1.5-3 já gravada na main (A e B, ver RETOMADA), ainda sem MAPA, FILA e histórico. Falta 1.5-4.

## Próximo passo exato
Ver `scripts/ui/` na `main`; fazer `campos_material.gd` (lista de materiais por `Materiais`, massa automática ou manual, volume e massa automática em cinza), ligar no `painel_propriedades.gd`, check e integração; depois MAPA, FILA (tirar 1.5-3 e 1.5-4) e `docs/historico/1.5-3.md` e `1.5-4.md`. Trava aberta numa conversa nova: `recuperacao.md`.

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao.gd`, `integracao_arrasto.gd`, `integracao_giro.gd`, `integracao_painel.gd`; `integracao_campo.gd` só do componente).
- Painel de propriedades: fica no `VBoxContainer` do relógio (`_coluna_direita` em `principal.gd`); com os campos pode ficar alto: conferir com janela de 600 px. Sobre ele a roda do mouse não dá zoom.
- `Manipulador.visible` vale “setas OU anel desenhados”: ver `setas_visiveis()` e `anel_visivel()`. Gestos: `em_gesto()` e `terminar_gesto()`.
- `manipulador.gd` passou de 15 KB: não ampliar; coisa nova em arquivo novo.
- O giro usa `p.rotation.z` (Euler); vale enquanto X e Y da rotação forem zero. Revisar quando existir peça livre que gire em X ou Y.
- Antes de assumir uma trava, ver se a `main` anda (`recuperacao.md`, item 2). Ler arquivos pelo hash (`sha`).
- Ferramentas do GitHub só aparecem depois de `tool_search`. Sem rede no ambiente: tentar mesmo assim; se falhar, o usuário libera `github.com`, `api.github.com` e `release-assets.githubusercontent.com`.
- GDScript: `-0.0` escrito direto vira +0; `Vector3` guarda 32 bits (comparar com folga de 1e-6); `lista.free()` já libera as filhas; movimento de mouse com botão apertado exige `button_mask` no evento simulado; `teste/saida/` guarda as fotos da ÚLTIMA rodada.
- Pendências do jogo: perguntas em aberto do `GDD.md`; contorno que cresce com a distância (não pedido); grade de 10 cm e 1 cm (`docs/gdd/arte.md`); o texto da tela ainda diz “parte 1.4b”; o anel de perfil (vistas de lado e de topo) não pega o clique, de propósito.
- Nada foi testado com mouse e placa de vídeo de verdade; o usuário só testa se for realmente necessário.
- Só o Planejador mexe: `docs/roadmap/etapa-01.md` parado na 1.4b-2; `docs/variascontas-v2.md` (ninguém lê).
