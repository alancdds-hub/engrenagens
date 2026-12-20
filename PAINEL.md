# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.4b-4 · arrastar o anel gira a peça em Z (passo de 5°)
ESFORCO: Alto
BASE: 672857ddd4644974821d6de51721232aceca3925
ARQUIVOS: engrenagens/scripts/nucleo/manipulador.gd, engrenagens/scripts/principal.gd, arquivo novo de giro em scripts/nucleo/, teste/integracao_giro.gd, teste/checks/check_manipulador.gd, MAPA.md
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (20/12/2026)
1.4b-3 fechada: anel de giro em Z gravado (`fbed762`), `check_manipulador.gd` atualizado (anel, plano XY, cor, escala, acompanha a peça, não pega clique) e as duas integrações ajustadas. `checar.sh` tudo ok; as duas integrações com janela ok; 6 erros plantados no anel, todos detectados. Detalhes: `docs/historico/1.4b-3.md`.

## Próximo passo exato (1.4b-4)
Ler só a linha 1.4b-4 de `docs/roadmap/etapa-01.md` e `Manipulacao.girar_em_z` (assinatura e passo de 5°) em `manipulacao.gd`. Hoje o anel NÃO pega clique (`eixo_no_raio` só vale com setas visíveis). Falta: achar o anel no raio do mouse, começar o giro, calcular o ângulo do mouse em torno de Z (interseção do raio com o plano z do centro da peça; parte crítica) e girar a peça em passos de 5°, sempre a partir do ângulo inicial (sem acumular erro). `manipulador.gd` tem 14 KB: pôr a lógica nova em arquivo novo se couber. Integração nova: `integracao_giro.gd` (não ampliar as antigas).

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao.gd` e `integracao_arrasto.gd`).
- `Manipulador.visible` vale “setas OU anel desenhados”. Para saber de cada um: `setas_visiveis()` e `anel_visivel()`.
- Antes de assumir uma trava, ver se a `main` anda (como: `recuperacao.md`, item 2). Ler arquivos pelo hash (`sha`), não pelo nome da branch.
- Ferramentas do GitHub só aparecem depois de `tool_search`. Sem rede no ambiente: tentar mesmo assim; se falhar, o usuário libera `github.com`, `api.github.com` e `release-assets.githubusercontent.com`.
- GDScript: `-0.0` escrito direto vira +0; `Vector3` guarda 32 bits (comparar com folga de 1e-6); `lista.free()` já libera as filhas; movimento de mouse com botão apertado exige `button_mask` no evento simulado; `teste/saida/` guarda as fotos da ÚLTIMA rodada.
- Pendências do jogo: perguntas em aberto do `GDD.md` (nome, sistema operacional, sandbox ou desafios); contorno que cresce com a distância (não pedido); grade de 10 cm e 1 cm (`docs/gdd/arte.md`); o texto da tela ainda diz “parte 1.4b”; `MAPA.md` ainda diz “Em andamento: anel de giro (1.4b-3)”.
- Nada do que existe foi testado com mouse e placa de vídeo de verdade; o usuário só testa se for realmente necessário.
- Só o Planejador mexe: `docs/roadmap/etapa-01.md` parado na 1.4b-2; `docs/variascontas-v2.md` descreve o sistema antigo (ninguém lê).
