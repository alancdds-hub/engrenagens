# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 2.5-3 (freio e campos no painel)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
BASE: 15ee36900ee1ff95c493207ffa70a40a9729e67a
ARQUIVOS: scripts/nucleo/sim_rotacao.gd, scripts/ui/ (campos de carga e freio, novo), peça que gira, teste/

## Onde parou (21/12/2026)
2.5-2 feita: `IntegradorRotacional.carga_k` (N·m·s/rad, ≥ 0) freia com k·ω. Junto com `carga` (constante, N·m), ainda sem campo na tela.

## Próximo passo exato
2.5-3 (Alto): freio de 0 a 100% e campos de carga (constante e k) e freio no painel. Guardar os três na peça que gira (salvar e desfazer, como `atrito_viscoso`); `SimRotacao` copia para `carga` e `carga_k` no passo; freio soma em `carga`. Torque do freio a 100% não está no roadmap: perguntar ou adotar um e avisar. k na tela: unidade em rpm; dentro, SI.

## Avisos que valem sempre
- Motor: entra no passo como τmáx somado a `torque` (só durante o passo) e τmáx/ω₀ somado a `b`. Desligado não freia; eixo no motor não tem mancal, então segue girando.
- Motor: a saída aceita uma peça (`preso_a` é um só). Arrastar o motor até a peça não encaixa.
- Motor: rpm e torque sem campo no painel (roadmap não pede): perguntar ao usuário.
- A 1.750 rpm o giro na tela engana (quase meia volta por quadro); 0,1× ajuda. Interpolação é a 2.6-1.
- Integrador: `angulo` acumula. Torque que depende do ângulo: estável só com ωn·dt < 2.
- `carga` e `carga_k` vivem só no estado da simulação (`zerar()`, troca da peça ou NaN apagam) até a 2.5-3.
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
- Visual, não pedido mudar: raio maior enterra o cilindro; texto diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V/Z/Y; falta grade de 10 cm e 1 cm; a linha “Adicionar:” passa por cima das peças.
- Renomear não atualiza “Selecionada:” até a câmera mexer. O cilindro de teste ainda nasce na cena.
- Adicionar repetido empilha. Sem seleção o painel some (e o Colar). Desfazer exclusão não volta a seleção.
- Abrir substitui sem perguntar; um só arquivo salvo.
- Autosave: com a pergunta aberta o X não fecha. No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar = cancelar; escolha que apaga: `AcceptDialog` + `add_button`.
- Diálogo do Godot em inglês. Navegador, mouse e placa de vídeo reais nunca testados.
