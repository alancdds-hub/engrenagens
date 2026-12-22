# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 2.7-2 (torquímetro e potência)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
BASE: b0e3692f294ddd00fb91292dd6452180d2d92e3f
ARQUIVOS: scripts/ui/ (novo), principal_simulacao.gd, MAPA.md, teste/

## Onde parou (21/12/2026)
2.7-1 feita: tacômetro no painel (peça selecionada).

## Próximo passo exato
2.7-2 (Alto): N·m, W e cv (P = τ·ω) sob o tacômetro (`principal_simulacao.gd`). `torques(peca)` dá {} em volante no eixo: redirecionar como `omega(peca)`.

## Avisos que valem sempre
- Tacômetro: sem sentido de giro; nada no motor; em 800×600 empurra os campos para a rolagem.
- Setas: 10 N·m = 270° e satura acima (valor adotado); sem legenda. Mostram o último sub-passo; perto da rpm alvo, sem carga, a do motor some.
- Motor: entra no passo como τmáx somado a `torque` (só durante o passo) e τmáx/ω₀ somado a `b`. Desligado não freia; eixo no motor não tem mancal, então segue girando.
- Motor: a saída aceita uma peça (`preso_a` é um só). Arrastar o motor até a peça não encaixa.
- Motor: rpm e torque sem campo no painel (roadmap não pede): perguntar ao usuário.
- A 1.750 rpm o giro engana a 1× (quase meia volta por quadro); 0,1× ajuda.
- Giro desenhado a 60 Hz; tela mais rápida repete o quadro.
- Integrador: `angulo` acumula. Torque que depende do ângulo: estável só com ωn·dt < 2.
- Freio a 100% = 10 N·m (`FREIO_MAX`, valor adotado; o usuário pode mudar). Carga por rpm é digitada como torque a 1.000 rpm.
- Cargas e freios do eixo e dos volantes presos se somam; o cilindro de teste não tem.
- `zerar()` não tem botão. O giro simulado não aparece em `rotation` nem em “Giro Z”.
- Um eixo prende num mancal só; raio do eixo não é conferido. Mancal movido não leva o eixo. Mudar ligação não emite `lista.mudou`.
- Volante só encaixa arrastando o volante; sobreposição não é conferida. Colar eixo não copia volantes.
- Arrasto cortado por tecla (W, E, Ctrl+V) não encaixa nem solta.
- Sobrou `user://autosave.json`? A pergunta trava as integrações: apagar.
- O painel cobre a direita em 800×600: nas integrações, peça à esquerda do centro.
- Controle novo à esquerda ou no alto cobre o anel ou a peça: pôr na coluna da direita.
- Painel: só o corpo rola. `principal.gd` trata o gesto em `_input`; novidade na entrada: script filho.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = setas OU anel. Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z` (X e Y zero). Posição e giro gravam com 7 casas.
- GDScript: `-0.0` vira +0; `Vector3` guarda 32 bits (folga 1e-6); arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks imprimem “!is_inside_tree” e vazamento (inofensivo).
- Materiais têm nome minúsculo (“aço”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, recusados.
- kg·m² é formatado em `campos_inercia.gd`. Em 800×600 o bloco de J só aparece rolando.
- Visual (não pedido): raio maior enterra o cilindro; texto diz “parte 1.4b”; ajuda sem Delete e Ctrl+C/V/Z/Y; falta grade de 10 e 1 cm; “Adicionar:” cobre peças.
- Renomear não atualiza “Selecionada:” até a câmera mexer. O cilindro de teste ainda nasce na cena.
- Adicionar repetido empilha. Sem seleção o painel some (e o Colar). Desfazer exclusão não volta a seleção.
- Abrir substitui sem perguntar; um só arquivo salvo.
- Autosave: com a pergunta aberta o X não fecha. No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar = cancelar; escolha que apaga: `AcceptDialog` + `add_button`.
- Diálogo em inglês. Navegador, mouse e placa de vídeo reais nunca testados.
