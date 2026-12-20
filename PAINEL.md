# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.5-1 · painel à direita ao selecionar, com o nome; clicar nele não desmarca
BASE: 3dd261a29a57f2d75e2ab4f570b210df93ee224e (20/12/2026 14:40)
ARQUIVOS: scripts/ui/painel_propriedades.gd (novo), scripts/principal.gd (poucas linhas), teste/checks/check_painel.gd e teste/integracao_painel.gd (novos), MAPA.md, FILA.md, PAINEL.md, docs/historico/1.5-1.md
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (20/12/2026)
1.4b-4 fechada: arrastar o anel gira a peça em Z em passos de 5° (`GiroEmZ` novo, ligado em `manipulador.gd` e `principal.gd`). `checar.sh` tudo ok (12 checks); as três integrações com janela ok (seleção 175, arrasto 65, giro 65); 8 erros plantados no check e 1 na ligação do `principal.gd`, todos detectados. Detalhes: `docs/historico/1.4b-4.md`.

## Próximo passo exato (1.5-1)
Ler só a linha 1.5-1 de `docs/roadmap/etapa-01.md` (se não achar, vale a linha da `FILA.md`). Painel de propriedades novo em `scripts/ui/` (pasta ainda não existe), em arquivo novo: `principal.gd` tem 13,7 KB, perto do limite de 15 KB, então só ligar o painel nele (poucas linhas). Clicar no painel não pode chegar à seleção (senão desmarca a peça): o clique em `Control` não chega a `_unhandled_input`, conferir na integração. Integração nova: `integracao_painel.gd` (não ampliar as antigas).

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao.gd`, `integracao_arrasto.gd` e `integracao_giro.gd`).
- `Manipulador.visible` vale “setas OU anel desenhados”. Para saber de cada um: `setas_visiveis()` e `anel_visivel()`. Gestos: `em_gesto()` (arrasto ou giro) e `terminar_gesto()`.
- `manipulador.gd` passou de 15 KB (16,8 KB): não ampliar; coisa nova vai em arquivo novo (como `giro_em_z.gd`).
- O giro usa `p.rotation.z` (Euler); vale enquanto X e Y da rotação forem zero (hoje sempre). Revisar quando existir peça livre que gire em X ou Y.
- Antes de assumir uma trava, ver se a `main` anda (como: `recuperacao.md`, item 2). Ler arquivos pelo hash (`sha`), não pelo nome da branch.
- Ferramentas do GitHub só aparecem depois de `tool_search`. Sem rede no ambiente: tentar mesmo assim; se falhar, o usuário libera `github.com`, `api.github.com` e `release-assets.githubusercontent.com`.
- GDScript: `-0.0` escrito direto vira +0; `Vector3` guarda 32 bits (comparar com folga de 1e-6); `lista.free()` já libera as filhas; movimento de mouse com botão apertado exige `button_mask` no evento simulado; `teste/saida/` guarda as fotos da ÚLTIMA rodada.
- Pendências do jogo: perguntas em aberto do `GDD.md` (nome, sistema operacional, sandbox ou desafios); contorno que cresce com a distância (não pedido); grade de 10 cm e 1 cm (`docs/gdd/arte.md`); o texto da tela ainda diz “parte 1.4b”; o anel de perfil (vistas de lado e de topo) não pega o clique, de propósito.
- Nada do que existe foi testado com mouse e placa de vídeo de verdade; o usuário só testa se for realmente necessário.
- Só o Planejador mexe: `docs/roadmap/etapa-01.md` parado na 1.4b-2; `docs/variascontas-v2.md` descreve o sistema antigo (ninguém lê).
