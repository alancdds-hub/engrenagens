# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.5-3 e 1.5-4 juntas (pedido do usuário, ambas Alto): campos de nome, posição, giro, passos, material e massa
BASE: 03590c42f378340281ff94e9a2964adc15f70b3c
ULTIMO_COMMIT_DA_PARTE: 03590c42f378340281ff94e9a2964adc15f70b3c
ARQUIVOS: scripts/ui/campo_unidade.gd, campos_material.gd, painel_propriedades.gd, principal.gd (1 linha), integracao_campos.gd, MAPA, FILA, historico
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
RETOMADA: 7ª conversa (20/12/2026), só correção: `CamposMaterial` ligado no painel (`campos_material()`), novo `check_painel_material`; parte NÃO fechada, trava mantida. Gravados: eeba2d3 (1.5-3 A), d73417a (1.5-3 B), 03590c4 (campos_material.gd), commit desta correção (ver `docs/historico/1.5-4-correcao.md`).

## Onde parou (20/12/2026)
1.5-3 gravada (A e B). 1.5-4: `CamposMaterial` gravado e ligado no painel (checar.sh ok). Faltam cores, rolagem, passos no arrasto, integração, MAPA, FILA e histórico das duas.

## Próximo passo exato
Ver `scripts/ui/` na `main`. Falta: cor do CheckBox (também hover e pressed) em `campos_material.gd`; `COR_DERIVADO` mais claro e `COR_DERIVADO_FIXO` escuro em `campo_unidade.gd`; rolagem do painel em janela baixa; `principal.gd` passar o manipulador ao painel (passos chegam ao arrasto); integração nova `integracao_campos.gd`; as integrações antigas de arrasto, giro e painel falham em 800×600 porque o painel alto cobre as setas e o anel e porque `integracao_painel` conta os botões novos como do relógio. Depois MAPA, FILA (tirar 1.5-3 e 1.5-4) e `docs/historico/1.5-3.md` e `1.5-4.md`. Trava aberta: `recuperacao.md`.

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). CUIDADO: `rodar.gd` diz “ok” mesmo quando o check dá `SCRIPT ERROR` (método inexistente); conferir a saída por `SCRIPT ERROR`. Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao.gd`, `integracao_arrasto.gd`, `integracao_giro.gd`, `integracao_painel.gd`; `integracao_campo.gd` só do componente).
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
