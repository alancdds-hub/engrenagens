# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 3.1-1 (geometria da engrenagem reta)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
BASE: 11bbe344b15cd4a8e5c4c09948dc48655043cefd
ARQUIVOS: engrenagens/scripts/sim/geometria_engrenagem.gd, teste/checks/check_geometria_engrenagem.gd

## Onde parou (22/12/2026)
2.7-4 feita: caixa “Fixar medidores” sob o gráfico. Etapa 2 completa.

## Próximo passo exato
3.1-1 (Alto): geometria pura em `scripts/sim/` (primitivo = m·z, externo = m·(z+2), base, raiz; limites de m e z) e check de caderno. Ler `etapa-03.md` e `docs/gdd/engrenagens.md`.

## Avisos que valem sempre
- Medidores: sem sentido de giro; nada no motor; em 800×600 rolam (torquímetro, gráfico e o nome medido). Fixos não gravam; sem seleção o painel some (a série segue).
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
- kg·m² é formatado em `campos_inercia.gd`.
- Visual (não pedido): raio maior enterra o cilindro; texto diz “parte 1.4b”; ajuda sem Delete e Ctrl+C/V/Z/Y; falta grade de 10 e 1 cm; “Adicionar:” cobre peças.
- Renomear não atualiza “Selecionada:” até a câmera mexer. O cilindro de teste ainda nasce na cena.
- Adicionar repetido empilha. Sem seleção o painel some (e o Colar). Desfazer exclusão não volta a seleção.
- Abrir substitui sem perguntar; um só arquivo salvo.
- Autosave: com a pergunta aberta o X não fecha. No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar = cancelar; escolha que apaga: `AcceptDialog` + `add_button`.
- Diálogo em inglês. Navegador, mouse e placa de vídeo reais nunca testados.
