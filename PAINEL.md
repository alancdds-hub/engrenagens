# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.6-3 (botões Copiar, Colar e Excluir no painel; integração)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
BASE: 01149acb9c6a497d53b3cbf58b295caa86449626
ARQUIVOS: scripts/ui (painel e botões), scripts/principal.gd, teste/

## Onde parou (21/12/2026)
1.6-2 fechada: Ctrl+C guarda `dados()` da selecionada e Ctrl+V cola peça nova (`AreaTransferencia`, `principal._copiar_ou_colar`), selecionada, +10 cm em X, nome “… (cópia)”. Sem ação no campo de texto. `checar.sh` e as 8 integrações ok.

## Próximo passo exato
Botões Copiar, Colar e Excluir no `PainelPropriedades` (ver o tamanho dele antes; se passar de 15 KB, fazer o ramo dos botões em arquivo novo). Ligar a `principal.excluir_selecionada()` e `principal._copiar_ou_colar(true/false)` por sinais (o painel não conhece `principal`). Colar fica desligado sem cópia (`area_transferencia.tem()`). `integracao_botoes.gd` novo.

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao`, `_arrasto`, `_giro`, `_painel`, `_campos`, `_cilindro`, `_excluir`, `_copiar`; `_campo` só do componente).
- O painel cobre a direita da tela em 800×600: nas integrações, deixar a peça à esquerda do centro. Ele também cobre parte do texto de ajuda embaixo (não pedido mudar).
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input` para continuar sobre o painel.
- `Manipulador.visible` vale “setas OU anel desenhados”: ver `setas_visiveis()` e `anel_visivel()`. Gestos: `em_gesto()` e `terminar_gesto()`.
- `manipulador.gd` passou de 15 KB: não ampliar; coisa nova em arquivo novo.
- O giro usa `p.rotation.z` (Euler); vale enquanto X e Y da rotação forem zero. Revisar quando existir peça livre que gire em X ou Y.
- Antes de assumir uma trava, ver se a `main` anda (`recuperacao.md`, item 2). Ler arquivos pelo hash (`sha`).
- Ferramentas do GitHub só aparecem depois de `tool_search`. Sem rede no ambiente: tentar mesmo assim; se falhar, o usuário libera `github.com`, `api.github.com` e `release-assets.githubusercontent.com`.
- GDScript: `-0.0` escrito direto vira +0; `Vector3` guarda 32 bits (comparar com folga de 1e-6); `lista.free()` já libera as filhas; movimento de mouse com botão apertado exige `button_mask` no evento simulado; `teste/saida/` guarda as fotos da ÚLTIMA rodada.
- Mudar o raio não reposiciona a peça: aumentado, o cilindro entra no piso (não pedido mudar).
- Visual: o rótulo “Comprimento” deixa a caixa dele uns 9 px mais estreita que as outras.
- Checks que criam o painel fora da cena imprimem “!is_inside_tree” (vem de `_ajustar_altura`; inofensivo).
- Pendências do jogo: perguntas em aberto do `GDD.md`; contorno que cresce com a distância (não pedido); grade de 10 cm e 1 cm (`docs/gdd/arte.md`); o texto da tela ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V; o anel de perfil (vistas de lado e de topo) não pega o clique, de propósito.
- Nada foi testado com mouse e placa de vídeo de verdade; o usuário só testa se for realmente necessário.
- Só o Planejador mexe: `docs/roadmap/etapa-01.md` parado na 1.4b-2; `docs/variascontas-v2.md` (ninguém lê).
- Colar repetido empilha cópias no mesmo lugar (sempre +10 cm da original; não pedido mudar). Colar com a posição perto de 10.000 m (limite) falha sem aviso na tela.
