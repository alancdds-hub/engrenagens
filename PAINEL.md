# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.5-2 · componente `CampoUnidade` (pt-BR, aceita “2,5 kg”, inválido volta) e o check dele
BASE: bba8a283c1cde31ab388ca7583745b829a2e0404
ARQUIVOS: scripts/ui/campo_unidade.gd, teste/checks/check_campo_unidade.gd, docs/historico/1.5-2.md, MAPA.md, FILA.md
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (20/12/2026)
1.5-1 fechada: painel de propriedades (`PainelPropriedades`, `scripts/ui/`) na coluna da direita, abaixo do relógio; aparece com a peça selecionada, mostra o nome e segura o clique (não desmarca a peça). `checar.sh` tudo ok (13 checks); 4 integrações com janela ok (seleção 175, arrasto 65, giro 65, painel 72); 7 erros plantados, todos detectados. Detalhes: `docs/historico/1.5-1.md`.

## Próximo passo exato (1.5-2)
Ler só a linha 1.5-2 de `docs/roadmap/etapa-01.md` (se não achar, vale a linha da `FILA.md`). `CampoUnidade` novo em `scripts/ui/campo_unidade.gd` (arquivo novo; os campos vão em `PainelPropriedades.corpo()` só na 1.5-3). Usar `Unidades` (já lê “1,5 kg” e formata pt-BR): conferir os nomes das funções no topo de `scripts/nucleo/unidades.gd`. Entrada inválida volta ao último valor bom. Check novo `teste/checks/check_campo_unidade.gd`. Cuidado: um `LineEdit` com foco prende o teclado (W, E, F, Espaço) e só larga com Enter, Esc ou clique em outro `Control`; clicar na cena não tira o foco: tratar (por exemplo `release_focus()`) e conferir na integração da 1.5-3.

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao.gd`, `integracao_arrasto.gd`, `integracao_giro.gd` e `integracao_painel.gd`).
- Painel de propriedades: fica no `VBoxContainer` do relógio (`_coluna_direita` em `principal.gd`); com os campos das partes 1.5-3 a 1.5-5 pode ficar alto: conferir com janela de 600 px (o texto de ajuda fica embaixo). Sobre ele a roda do mouse não dá zoom (o painel segura o clique e a roda).
- `Manipulador.visible` vale “setas OU anel desenhados”. Para saber de cada um: `setas_visiveis()` e `anel_visivel()`. Gestos: `em_gesto()` (arrasto ou giro) e `terminar_gesto()`.
- `manipulador.gd` passou de 15 KB (16,8 KB): não ampliar; coisa nova vai em arquivo novo (como `giro_em_z.gd`).
- O giro usa `p.rotation.z` (Euler); vale enquanto X e Y da rotação forem zero (hoje sempre). Revisar quando existir peça livre que gire em X ou Y.
- Antes de assumir uma trava, ver se a `main` anda (como: `recuperacao.md`, item 2). Ler arquivos pelo hash (`sha`), não pelo nome da branch.
- Ferramentas do GitHub só aparecem depois de `tool_search`. Sem rede no ambiente: tentar mesmo assim; se falhar, o usuário libera `github.com`, `api.github.com` e `release-assets.githubusercontent.com`.
- GDScript: `-0.0` escrito direto vira +0; `Vector3` guarda 32 bits (comparar com folga de 1e-6); `lista.free()` já libera as filhas; movimento de mouse com botão apertado exige `button_mask` no evento simulado; `teste/saida/` guarda as fotos da ÚLTIMA rodada.
- Pendências do jogo: perguntas em aberto do `GDD.md` (nome, sistema operacional, sandbox ou desafios); contorno que cresce com a distância (não pedido); grade de 10 cm e 1 cm (`docs/gdd/arte.md`); o texto da tela ainda diz “parte 1.4b”; o anel de perfil (vistas de lado e de topo) não pega o clique, de propósito.
- Nada do que existe foi testado com mouse e placa de vídeo de verdade; o usuário só testa se for realmente necessário.
- Só o Planejador mexe: `docs/roadmap/etapa-01.md` parado na 1.4b-2; `docs/variascontas-v2.md` descreve o sistema antigo (ninguém lê).
