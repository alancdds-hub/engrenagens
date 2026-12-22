# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 2.4-3 (motor acelera o volante)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
BASE: e57e919 (21/12/2026). Arquivos: `sim_rotacao.gd`, check e integração novos.

## Onde parou (21/12/2026)
2.4-2 feita: `CurvaMotor.torque(ω, ω₀, τmáx)`, reta em toda a faixa (freia acima de ω₀). O motor ainda não gira.

## Próximo passo exato
2.4-3 (Alto): motor no integrador, em `SimRotacao`: eixo ou volante na saída acelera até ω₀; liga e desliga. Teste sem atrito: ω(t) = ω₀·(1 − e^(−t·τmáx/(ω₀·J))).

## Avisos que valem sempre
- 2.4-3: no integrador usar τ = τmáx e b += τmáx/ω₀ (não `torque = −c·ω`). Volante direto no motor não tem integrador e `SimRotacao._limpar` zera o ângulo dele.
- Motor: a saída aceita uma peça; eixo no motor não fica em mancal (`preso_a` é um só). Arrastar o motor até a peça não encaixa.
- Motor: rpm e torque sem campo no painel (roadmap não pede): perguntar ao usuário.
- Integrador: `angulo` acumula. Torque que depende do ângulo: estável só com ωn·dt < 2. Carga proporcional à rpm (2.5-2): usar `b`.
- Nada gira na tela até a 2.4-3: para ver, `simulacao.integrador(eixo).omega = x`. `zerar()` não tem botão. O giro simulado não aparece em `rotation` nem em “Giro Z”.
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
