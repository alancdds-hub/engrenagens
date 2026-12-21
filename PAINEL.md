# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.8-2 (salvar e abrir em `user://`, botões Salvar e Abrir)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
BASE: e88cb030654c5e1e132633cecc866704dbd89e5e
ARQUIVOS: script novo da cena (estende `principal_historico.gd`), botões e arquivo novos em `scripts/`, `cenas/principal.tscn`, `teste/` novos, `MAPA.md`

## Onde parou (21/12/2026)
1.8-1 fechada: `FormatoProjeto` (texto JSON com `formato`, `versao`, `projeto`; `ler` e `carregar` conferem tudo antes de trocar). 28 checks ok. Não mexeu em `principal.gd`.

## Próximo passo exato
1.8-2: `FormatoProjeto.para_texto(lista)` e `FormatoProjeto.carregar(texto, lista)` (devolve "" ou a frase; lista intacta no erro). Gravar em `user://` com `FileAccess` (conferir `open` nulo). Ao abrir com sucesso: `ligacao.historico.limpar()` e limpar a seleção (as peças velhas foram liberadas). Botões na coluna da direita; não ampliar `principal.gd` (estender em `principal_historico.gd` ou arquivo novo); integração nova.

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh`. Integrações com janela (fora dele): `testes.md`, item 6b (`integracao_selecao`, `_arrasto`, `_giro`, `_painel`, `_campos`, `_cilindro`, `_excluir`, `_copiar`, `_botoes`, `_historico`, `_desfazer`; `_campo` só do componente).
- O painel cobre a direita da tela em 800×600 (e parte da ajuda): nas integrações, peça à esquerda do centro.
- Controle novo à esquerda ou no alto cobre o anel ou a peça (quebra `_giro` e `_selecao`): pôr na coluna da direita.
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input`. Novidade na entrada: estender em `principal_historico.gd`.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = “setas OU anel” (`setas_visiveis()`, `anel_visivel()`). Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z`; vale enquanto X e Y forem zero.
- `JSON.get_error_line()` conta a partir de 0 (somar 1 na frase). `FormatoProjeto.ler` prova numa `ListaPecas` descartável.
- GDScript: `-0.0` direto vira +0; `Vector3` guarda 32 bits (folga 1e-6); `lista.free()` libera as filhas; arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks com painel fora da cena imprimem “!is_inside_tree” (inofensivo).
- Materiais têm nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, que são recusados.
- Visual e jogo, não pedido mudar: raio maior enterra o cilindro no piso; caixa de “Comprimento” 9 px mais estreita; texto ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V/Z/Y; contorno cresce com a distância; grade de 10 cm e 1 cm (`arte.md`); anel de perfil não pega clique (de propósito).
- Renomear não atualiza “Selecionada:” no topo até a câmera mexer (desfazer e refazer atualizam).
- Sem seleção o painel some (e o botão Colar junto; Ctrl+V segue). Desfazer exclusão não volta a seleção. Colar repetido empilha no mesmo lugar; perto de 10.000 m falha sem aviso.
- Nada testado com mouse e placa de vídeo de verdade. Só o Planejador mexe no `docs/roadmap/`.
- GitHub: `tool_search` antes; ler pelo hash. Sem rede: tentar mesmo assim (`github.com`, `release-assets.githubusercontent.com`).
