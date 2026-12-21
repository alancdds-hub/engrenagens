# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.7-2 (comandos de criar e excluir peça)
BASE: 4c8a9ea
ARQUIVOS: scripts/nucleo/comando_criar_peca.gd, comando_excluir_peca.gd, teste/checks/check_comandos_peca.gd, MAPA.md
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (21/12/2026)
1.7-1 fechada: `Comando` e `HistoricoComandos` (`scripts/nucleo/`), 100 passos, falha ao desfazer descarta o passo, nada entra enquanto um comando roda. Ainda não ligado ao jogo. 23 checks ok.

## Próximo passo exato
1.7-2: comandos de criar e excluir em arquivos novos, filhos de `Comando` (regras no topo dele). Recriar com `criar_por_tipo` + `carregar` + `lista.adicionar` (mantém o id); tirar com `lista.remover(id)` + `free()`. Atenção: `AreaTransferencia.colar` já põe a peça na lista. Não ligar ao jogo (1.7-4).

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao`, `_arrasto`, `_giro`, `_painel`, `_campos`, `_cilindro`, `_excluir`, `_copiar`, `_botoes`; `_campo` só do componente).
- O painel cobre a direita da tela em 800×600: nas integrações, deixar a peça à esquerda do centro. Ele também cobre parte do texto de ajuda embaixo (não pedido mudar).
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input` para continuar sobre o painel.
- `principal.gd` passa de 15 KB: não ampliar (só ligações curtas).
- `Manipulador.visible` vale “setas OU anel desenhados”: ver `setas_visiveis()` e `anel_visivel()`. Gestos: `em_gesto()` e `terminar_gesto()`.
- `manipulador.gd` passou de 15 KB: não ampliar; coisa nova em arquivo novo.
- O giro usa `p.rotation.z` (Euler); vale enquanto X e Y da rotação forem zero. Revisar quando existir peça livre que gire em X ou Y.
- Antes de assumir uma trava, ver se a `main` anda (`recuperacao.md`, item 2). Ler arquivos pelo hash (`sha`).
- Ferramentas do GitHub só aparecem depois de `tool_search`. Sem rede no ambiente: tentar mesmo assim; se falhar, o usuário libera `github.com`, `api.github.com` e `release-assets.githubusercontent.com`.
- GDScript: `-0.0` escrito direto vira +0; `Vector3` guarda 32 bits (comparar com folga de 1e-6); `lista.free()` já libera as filhas; movimento de mouse com botão apertado exige `button_mask` no evento simulado; `teste/saida/` guarda as fotos da ÚLTIMA rodada.
- Mudar o raio não reposiciona a peça: aumentado, o cilindro entra no piso (não pedido mudar).
- Visual: o rótulo “Comprimento” deixa a caixa dele uns 9 px mais estreita que as outras.
- Checks com painel fora da cena imprimem “!is_inside_tree” (inofensivo).
- Pendências do jogo: perguntas em aberto do `GDD.md`; contorno que cresce com a distância (não pedido); grade de 10 cm e 1 cm (`docs/gdd/arte.md`); o texto da tela ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V; o anel de perfil (vistas de lado e de topo) não pega o clique, de propósito.
- Nada foi testado com mouse e placa de vídeo de verdade; o usuário só testa se for realmente necessário.
- Só o Planejador mexe no `docs/roadmap/` (etapa-01 parado na 1.4b-2).
- O painel some sem seleção: depois de excluir, o botão Colar some junto (colar segue por Ctrl+V).
- Colar repetido empilha cópias no mesmo lugar (sempre +10 cm da original; não pedido mudar). Colar com a posição perto de 10.000 m (limite) falha sem aviso na tela.
