# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). O arquivo morto `PROGRESSO.md` (até 20/12/2026) NÃO é lido nem gravado.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.5-3 e 1.5-4 juntas (pedido do usuário, ambas Alto): campos de nome, posição, giro, passos, material e massa
BASE: a2cac7a0707bbcba42b34e38204d22f57b1baa07
ARQUIVOS: scripts/ui/campo_texto.gd, campos_posicao.gd, campos_material.gd, campo_unidade.gd (limites e derivado), painel_propriedades.gd, principal.gd (1 linha), checks e integracao_campos.gd, MAPA, FILA, historico
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
RETOMADA: 5ª conversa nova (20/12/2026) assumiu a trava; as anteriores pararam sem gravar código da parte (só commits de trava: 03ee54f, 8746beb, dd8ae6d, 328a1b7, a2cac7a). Dica: as últimas esgotaram o limite cedo; gravar código em commits pequenos assim que cada arquivo passar no checar.sh.

## Onde parou (20/12/2026)
1.5-2 fechada: `CampoUnidade` (`scripts/ui/campo_unidade.gd`), ainda fora do painel. API: `CampoUnidade.new(rotulo, unidade, casas)`, `definir_si(v)` (sem sinal), `digitar(t)`, `confirmar()`, `valor_si()`, `caixa()`; sinais `mudou(valor_si)` e `invalido(msg)`. Só confirma texto editado; solta o foco com Enter, Esc ou clique fora (`_input`). `checar.sh` ok (14 checks); `integracao_campo.gd` ok; 8 erros plantados detectados. Detalhes: `docs/historico/1.5-2.md`.

## Próximo passo exato (1.5-3 e 1.5-4)
Em andamento nesta conversa. Se a trava estiver aberta numa conversa nova: `recuperacao.md`; olhar `scripts/ui/` na `main` (o que já existe) e continuar de lá.

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh` (sem bit de execução). Integrações com janela (fora do `checar.sh`): `testes.md`, item 6b (`integracao_selecao.gd`, `integracao_arrasto.gd`, `integracao_giro.gd`, `integracao_painel.gd`; `integracao_campo.gd` só do componente).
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
