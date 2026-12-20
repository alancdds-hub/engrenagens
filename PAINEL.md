# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.4b-3 · anel de giro em Z no modo girar, só visual
ESFORCO: Alto
BASE: 623892a4d32ad5dcff477310d62fdf7c4b91e263
TRAVA_COMMIT: 3b426c1 (reassumida em 20/12/2026 por nova conversa; a main só tinha commits de documento desde então)
ULTIMO_COMMIT_DA_PARTE: fbed76223652435dc79507e8dcb86007b4470bf4
SO_DOCUMENTO_DEPOIS_DA_TRAVA: bfb356d, d16e090, 62cced8, 5554078, 014abd9 e os commits de mensagem “Correção 6” (só documentos, da auditoria do sistema; não é outra conversa gravando e não precisa de `get_commit`)
ARQUIVOS_DA_PARTE: engrenagens/teste/checks/check_manipulador.gd, engrenagens/teste/integracao_selecao.gd (só se falhar), PAINEL.md, FILA.md, docs/historico/1.4b-3.md
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (20/12/2026)
O anel está gravado em `manipulador.gd` (`fbed762`) e foi revisado por leitura. Falta só testar e fechar. A `main` falha hoje em 4 conferências CERTAS do `check_manipulador.gd`, que ainda espera o mundo sem anel (não é bug do jogo). **Passo a passo completo, a seguir sem inventar: `docs/passos/1.4b-3.md`** (ler só esse arquivo além dos 3 de sempre). Ao assumir esta trava, ao fechar a parte apagar a linha `SO_DOCUMENTO_DEPOIS_DA_TRAVA` (o estado volta a `LIVRE`).

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao.gd` e `integracao_arrasto.gd`).
- Antes de assumir uma trava, ver se a `main` anda (como: `recuperacao.md`, item 2). Ler arquivos pelo hash (`sha`), não pelo nome da branch.
- Ferramentas do GitHub só aparecem depois de `tool_search`. Sem rede no ambiente: tentar mesmo assim; se falhar, o usuário libera `github.com`, `api.github.com` e `release-assets.githubusercontent.com`.
- GDScript: `-0.0` escrito direto vira +0; `Vector3` guarda 32 bits (comparar com folga de 1e-6); `lista.free()` já libera as filhas; movimento de mouse com botão apertado exige `button_mask` no evento simulado; `teste/saida/` guarda as fotos da ÚLTIMA rodada.
- Pendências do jogo: perguntas em aberto do `GDD.md` (nome, sistema operacional, sandbox ou desafios); contorno que cresce com a distância (não pedido); grade de 10 cm e 1 cm (`docs/gdd/arte.md`); o texto da tela ainda diz “parte 1.4b”.
- Nada do que existe foi testado com mouse e placa de vídeo de verdade; o usuário só testa se for realmente necessário.
- Correções de documentos da auditoria pós-v2: todas feitas em 20/12/2026 (1 a 6). Sem pressa e só o Planejador mexe: `docs/roadmap/etapa-01.md` parado na 1.4b-2; `docs/variascontas-v2.md` descreve o sistema antigo (ninguém lê).
