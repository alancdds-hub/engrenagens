# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 2.2-2 (funções de inércia J)
ESFORCO: Alto
BASE: b077739505a4823aed602d15a5edafd908f7a04a
ARQUIVOS: engrenagens/scripts/sim/inercia.gd, engrenagens/teste/checks/check_inercia.gd, engrenagens/MAPA.md, PAINEL.md, FILA.md, docs/historico/2.2-2.md
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (21/12/2026)
2.2-1 feita: peça volante (`PecaVolante`, raio 15 cm, espessura 3 cm, aço = 16,65 kg), risco vermelho a 45° nas faces e na borda, botão “Volante”, painel mostra “Espessura”. 38 checks e 19 integrações ok.

## Próximo passo exato
2.2-2: criar `scripts/sim/inercia.gd` (funções puras, SI, sem Node) e `teste/checks/check_inercia.gd`. Caderno: volante novo de aço, J = ½·m·r² = 0,18727 kg·m². `MAPA.md` está quase em 6 KB: encurtar uma linha antes de acrescentar.

## Avisos que valem sempre
- Um eixo prende num mancal só, e o furo recebe um eixo. O raio do eixo não é conferido (furo fixo de 25 mm). Mancal movido não leva o eixo. Mudar ligação não emite `lista.mudou`.
- Arrasto de eixo cortado por tecla (W, E, Ctrl+V) antes de soltar o mouse não encaixa nem solta.
- Testes: `bash engrenagens/teste/checar.sh`. Integrações com janela (`teste/integracao_*.gd`) ficam fora dele: `testes.md`, item 6b. Se sobrar `user://autosave.json`, a pergunta trava as antigas: apagar.
- O painel cobre a direita da tela em 800×600: nas integrações, peça à esquerda do centro.
- Controle novo à esquerda ou no alto cobre o anel ou a peça (quebra `_giro` e `_selecao`): pôr na coluna da direita.
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input`. Novidade na entrada: estender em script filho.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = “setas OU anel” (`setas_visiveis()`, `anel_visivel()`). Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z`; vale enquanto X e Y forem zero.
- `JSON.get_error_line()` conta a partir de 0. `FormatoProjeto.ler` prova numa `ListaPecas` descartável.
- Posição e giro gravam com 7 casas (`Peca.arredondar`).
- GDScript: `-0.0` direto vira +0; `Vector3` guarda 32 bits (folga 1e-6); `lista.free()` libera as filhas; arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks imprimem “!is_inside_tree” e avisos de vazamento (inofensivo).
- Materiais têm nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, que são recusados.
- Visual, não pedido mudar: raio maior enterra o cilindro no piso; caixa de “Comprimento” 9 px mais estreita; texto ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V/Z/Y; contorno cresce com a distância; falta grade de 10 cm e 1 cm (`arte.md`); anel de perfil não pega clique (de propósito).
- Renomear não atualiza “Selecionada:” no topo até a câmera mexer. O cilindro de teste ainda nasce na cena.
- A linha “Adicionar:” cresce para a esquerda a cada botão: conferir integrações (motor, 2.4-1).
- Adicionar repetido empilha no mesmo ponto. Peça nova não nasce no cubo de escala nem sob o piso (sobe).
- Sem seleção o painel some (e o Colar junto). Desfazer exclusão não volta a seleção. Colar repetido empilha; perto de 10.000 m falha sem aviso.
- Abrir substitui sem perguntar; há um só arquivo salvo. Testes trocam `caminho_projeto` e `caminho_autosave` (este antes do `add_child`).
- Autosave: com a pergunta aberta o X não fecha (Espaço = Recuperar). No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar conta como cancelar; para escolha que apaga, `AcceptDialog` + `add_button`.
- Diálogo do Godot tem textos em inglês. Navegador nunca testado; nada testado com mouse e placa de vídeo de verdade.
- GitHub: `tool_search` antes; ler pelo hash. Sem rede: tentar mesmo assim.
