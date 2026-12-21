# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 2.3-4 (testes de estabilidade)
BASE: c3a4a31e34f69619bd3f3a9949db4d824d24f5b8
ARQUIVOS: teste/checks/check_estabilidade_rotacional.gd (+ .uid), scripts/sim/integrador_rotacional.gd (só se achar defeito), MAPA.md (ainda não gravados)
ESFORCO: Máximo
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (21/12/2026)
2.3-3 feita: `SimRotacao` (scripts/nucleo) liga um `IntegradorRotacional` por eixo ao `RelogioSim` (J = `j_conjunto`, b = atrito do mancal, NaN conferido). Eixo e volantes presos giram em θ mod 2π (`Peca.definir_angulo_sim`, só desenho). 44 checks ok.

## Próximo passo exato
2.3-4 (Máximo, bateria completa): estabilidade do `IntegradorRotacional` com J pequeno, b grande, dt 1/60 e 1/240 s; a energia nunca cresce sozinha. Direto no integrador; novo `check_*.gd`.

## Avisos que valem sempre
- Integrador: `angulo` acumula (`SimRotacao` usa `fposmod(θ, TAU)`). Com torque que depende do ângulo a energia oscila ~1% sem crescer (acima da regra de 0,1%).
- Nada gira na tela até o motor (2.4): para ver, `simulacao.integrador(eixo).omega = x`. `zerar()` não tem botão. O giro da simulação não aparece em `rotation` nem em “Giro Z”.
- Um eixo prende num mancal só, e o furo recebe um eixo. O raio do eixo não é conferido (furo fixo de 25 mm). Mancal movido não leva o eixo. Mudar ligação não emite `lista.mudou`.
- Volante só encaixa arrastando o volante (não o eixo até ele); sobreposição não é conferida. Colar eixo não copia volantes.
- Arrasto cortado por tecla (W, E, Ctrl+V) não encaixa nem solta.
- Sobrou `user://autosave.json`? A pergunta trava as integrações: apagar.
- O painel cobre a direita em 800×600: nas integrações, peça à esquerda do centro.
- Controle novo à esquerda ou no alto cobre o anel ou a peça (quebra `_giro` e `_selecao`): pôr na coluna da direita.
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input`. Novidade na entrada: estender em script filho.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = setas OU anel (`setas_visiveis()`, `anel_visivel()`). Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z` (X e Y zero). Posição e giro gravam com 7 casas.
- GDScript: `-0.0` direto vira +0; `Vector3` guarda 32 bits (folga 1e-6); `lista.free()` libera as filhas; arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks imprimem “!is_inside_tree” e vazamento (inofensivo); integrações antigas imprimem “N conferidas”, não “ok”.
- Materiais têm nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, que são recusados.
- kg·m² é formatado em `campos_inercia.gd` (`Unidades` não tem a grandeza). Em 800×600 o bloco de J só aparece rolando o painel.
- Visual, não pedido mudar: raio maior enterra o cilindro no piso; “Comprimento” 9 px mais estreita; texto ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V/Z/Y; contorno cresce com a distância; falta grade de 10 cm e 1 cm (`arte.md`); anel de perfil não pega clique (de propósito).
- Renomear não atualiza “Selecionada:” até a câmera mexer. O cilindro de teste ainda nasce na cena.
- A linha “Adicionar:” cresce para a esquerda a cada botão: conferir integrações (motor, 2.4-1).
- Adicionar repetido empilha no mesmo ponto. Peça nova não nasce no cubo de escala nem sob o piso.
- Sem seleção o painel some (e o Colar junto). Desfazer exclusão não volta a seleção. Colar repetido empilha; perto de 10.000 m falha sem aviso.
- Abrir substitui sem perguntar; um só arquivo salvo. Testes trocam os caminhos (autosave antes do `add_child`).
- Autosave: com a pergunta aberta o X não fecha (Espaço = Recuperar). No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar = cancelar; escolha que apaga: `AcceptDialog` + `add_button`.
- Diálogo do Godot em inglês. Navegador, mouse e placa de vídeo reais nunca testados.
- Repositório público: `git clone` serve.
