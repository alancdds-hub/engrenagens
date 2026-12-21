# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 2.3-3 (integrador ligado ao relógio e às peças)
BASE: 74b9670690eb612782b809abd6c3e0e1aab3380d
ARQUIVOS: scripts/sim/ (integrador, relógio), scripts/nucleo/encaixe_volante.gd, MAPA.md (ainda não gravados)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (21/12/2026)
2.3-2 feita: `IntegradorRotacional` ganhou `b` (N·m·s/rad, padrão 0), atrito viscoso implícito: ω' = (J·ω + τ·dt)/(J + b·dt). 43 checks ok.

## Próximo passo exato
2.3-3: ligar ao `RelogioSim` e às peças (linha do roadmap). J: `EncaixeVolante.j_conjunto(lista, eixo)`. No integrador o atrito viscoso é o `b`, fora do `torque`. `MAPA.md`: a linha do integrador ainda diz “sem atrito”.

## Avisos que valem sempre
- Integrador: `angulo` acumula (usar `fposmod(θ, TAU)` antes de `rotation.z`). Com torque que depende do ângulo a energia oscila ~1% sem crescer (acima da regra de 0,1%).
- Um eixo prende num mancal só, e o furo recebe um eixo. O raio do eixo não é conferido (furo fixo de 25 mm). Mancal movido não leva o eixo. Mudar ligação não emite `lista.mudou`.
- Volante só encaixa arrastando o volante (não o eixo até ele); sobreposição não é conferida. Colar eixo não copia volantes.
- Arrasto cortado por tecla (W, E, Ctrl+V) não encaixa nem solta.
- Se sobrar `user://autosave.json`, a pergunta trava as integrações antigas: apagar.
- O painel cobre a direita da tela em 800×600: nas integrações, peça à esquerda do centro.
- Controle novo à esquerda ou no alto cobre o anel ou a peça (quebra `_giro` e `_selecao`): pôr na coluna da direita.
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input`. Novidade na entrada: estender em script filho.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = “setas OU anel” (`setas_visiveis()`, `anel_visivel()`). Gestos: `em_gesto()`, `terminar_gesto()`.
- `JSON.get_error_line()` conta a partir de 0.
- O giro usa `p.rotation.z` (X e Y zero). Posição e giro gravam com 7 casas.
- GDScript: `-0.0` direto vira +0; `Vector3` guarda 32 bits (folga 1e-6); `lista.free()` libera as filhas; arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks imprimem “!is_inside_tree” e vazamento (inofensivo).
- Materiais têm nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, que são recusados.
- kg·m² é formatado em `campos_inercia.gd` (`Unidades` não tem a grandeza). Em 800×600 o bloco de J só aparece rolando o painel.
- Visual, não pedido mudar: raio maior enterra o cilindro no piso; caixa de “Comprimento” 9 px mais estreita; texto ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V/Z/Y; contorno cresce com a distância; falta grade de 10 cm e 1 cm (`arte.md`); anel de perfil não pega clique (de propósito).
- Renomear não atualiza “Selecionada:” no topo até a câmera mexer. O cilindro de teste ainda nasce na cena.
- A linha “Adicionar:” cresce para a esquerda a cada botão: conferir integrações (motor, 2.4-1).
- Adicionar repetido empilha no mesmo ponto. Peça nova não nasce no cubo de escala nem sob o piso (sobe).
- Sem seleção o painel some (e o Colar junto). Desfazer exclusão não volta a seleção. Colar repetido empilha; perto de 10.000 m falha sem aviso.
- Abrir substitui sem perguntar; há um só arquivo salvo. Testes trocam os caminhos (autosave antes do `add_child`).
- Autosave: com a pergunta aberta o X não fecha (Espaço = Recuperar). No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar conta como cancelar; para escolha que apaga, `AcceptDialog` + `add_button`.
- Diálogo do Godot tem textos em inglês. Navegador nunca testado; nada testado com mouse e placa de vídeo de verdade.
- O repositório é público (`git clone` serve para ler).
