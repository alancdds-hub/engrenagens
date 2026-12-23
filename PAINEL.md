# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 3.1-4 (peça PecaEngrenagem)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga

Trava: base 04efcd987cd5f8fe54a84d9d6f6e21cba1cfad98. Arquivos: `pecas/peca_engrenagem.gd` (novo), `lista_pecas.gd`, check novo, `MAPA.md`.

## Onde parou (22/12/2026)
3.1-3 feita: `pecas/malha_engrenagem.gd` e check (nada muda na tela).

## Próximo passo exato
3.1-4 (Alto): `PecaEngrenagem`; malha de `MalhaEngrenagem.gerar(m, z, largura, alfa)` (null se inválido; definir limites de largura). Volume = área do contorno (cadarço) × largura.

## Avisos que valem sempre
- Engrenagem: limites adotados m 0,5–20 mm, z 6–200, α 14,5–25°; pé = 1,25·m (o usuário pode mudar).
- Perfil sem adelgaçamento de pé: com z < 17 o desenho pode sobrepor o par.
- Medidores: sem sentido de giro; nada no motor; rolam em 800×600. Fixos não gravam.
- Setas: 10 N·m = 270° e satura (valor adotado); sem legenda; último sub-passo.
- Motor: τmáx soma em `torque` (só no passo) e τmáx/ω₀ em `b`. Desligado não freia.
- Motor: a saída aceita uma peça (`preso_a` é um só). Arrastar o motor até a peça não encaixa.
- Motor: rpm e torque sem campo no painel (roadmap não pede): perguntar ao usuário.
- A 1.750 rpm o giro engana a 1× (quase meia volta por quadro); 0,1× ajuda.
- Giro desenhado a 60 Hz; tela mais rápida repete o quadro.
- Integrador: `angulo` acumula. Torque que depende do ângulo: estável só com ωn·dt < 2.
- Freio a 100% = 10 N·m (`FREIO_MAX`, valor adotado). Carga por rpm é digitada como torque a 1.000 rpm.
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
- `is_point_in_polygon` erra em contorno de milímetros: não usar em teste.
- Materiais têm nome minúsculo (“aço”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, recusados.
- kg·m² é formatado em `campos_inercia.gd`.
- Visual (não pedido): raio maior enterra o cilindro; texto diz “parte 1.4b”; ajuda sem Delete e Ctrl+C/V/Z/Y; sem grade de 10 e 1 cm; “Adicionar:” cobre peças.
- Renomear não atualiza “Selecionada:” até a câmera mexer. O cilindro de teste ainda nasce na cena.
- Adicionar repetido empilha. Sem seleção o painel some (e o Colar). Desfazer exclusão não volta a seleção.
- Abrir substitui sem perguntar; um só arquivo salvo.
- Autosave: com a pergunta aberta o X não fecha. No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar = cancelar; escolha que apaga: `AcceptDialog` + `add_button`.
- Diálogo em inglês. Navegador, mouse e placa de vídeo reais nunca testados.
