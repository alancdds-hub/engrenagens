# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: LIVRE
PARTE: 3.3-2 (fase dos dentes)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga

## Onde parou (23/12/2026)
3.3-1 feita: `EncaixeDentes.posicao_ideal` (`scripts/sim/`), ainda sem ligar na cena.

## Próximo passo exato
3.3-2: em `EncaixeDentes`, função pura que dá o giro da arrastada para o dente entrar no vão (entram o giro e o centro da fixa); check. No perfil, o dente 0 fica em +X, anti-horário; conferir eixo virado de costas.

## Avisos que valem sempre
- Engrenagem: sem botão “Adicionar” nem encaixe no eixo; o roadmap não prevê o botão: perguntar ao usuário.
- Aviso do par: “mais próxima” = centro em 3D; no mesmo eixo pode esconder o par engrenado. Eixo torto ou α diferente: sem texto (perguntar).
- Encaixe: o lado é onde o arrasto deixou o centro (não a direção do movimento); em cima do eixo não há posição.
- Folga de distância fixa em ±0,5 mm: muito para módulo perto de 0,5 mm.
- Engrenagem maciça. Adotados: m 0,5–20 mm, z 6–200, α 14,5–25°, largura 1–200 mm, pé 1,25·m.
- Painel não edita módulo, dentes, largura e α (não pedido).
- Perfil sem adelgaçamento de pé: z < 17 pode sobrepor o desenho do par.
- Medidores: sem sentido de giro; nada no motor; rolam em 800×600. Fixos não gravam.
- Setas: 10 N·m = 270° e satura; sem legenda.
- Motor: τmáx em `torque` (só no passo), τmáx/ω₀ em `b`. Desligado não freia. Saída aceita uma peça; arrastar o motor não encaixa; rpm e torque sem campo (perguntar).
- A 1.750 rpm o giro engana a 1×.
- Integrador: `angulo` acumula. Torque dependente do ângulo: estável só com ωn·dt < 2.
- Freio 100% = 10 N·m. Carga por rpm = torque a 1.000 rpm. Cilindro de teste sem carga e freio.
- `zerar()` sem botão; giro simulado fora de `rotation` e “Giro Z”.
- Eixo prende num mancal só; raio não conferido. Mancal movido não leva o eixo. Ligação não emite `lista.mudou`.
- Volante só encaixa arrastando ele; sobreposição não conferida. Colar eixo não copia volantes.
- Arrasto cortado por tecla não encaixa nem solta.
- `user://autosave.json` sobrando trava as integrações: apagar.
- Integração: setas podem cobrir a vizinha; painel cobre a direita em 800×600 (peça à esquerda). Controle novo: coluna da direita.
- `principal.gd` (gesto em `_input`) e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = setas OU anel. Gestos: `em_gesto()`, `terminar_gesto()`.
- Giro usa `p.rotation.z`. Posição e giro gravam com 7 casas.
- GDScript: `-0.0` vira +0; `Vector3` 32 bits (folga 1e-6); arrasto simulado exige `button_mask`; `is_point_in_polygon` erra em mm.
- Checks imprimem “!is_inside_tree” e vazamento (inofensivo).
- Materiais: nome minúsculo; `check_comandos_peca.gd` usa “Aço”/“Madeira”, recusados.
- Visual (não pedido): texto “parte 1.4b”; ajuda sem Delete e Ctrl+C/V/Z/Y; sem grade de 10 e 1 cm; “Adicionar:” cobre peças.
- Raio maior enterra o cilindro. Cilindro de teste ainda nasce. “Selecionada:” só atualiza ao mexer a câmera.
- Adicionar repetido empilha. Sem seleção o painel some (e o Colar). Desfazer exclusão não volta a seleção.
- Abrir substitui sem perguntar; um só arquivo salvo.
- Autosave: com a pergunta aberta o X não fecha; no navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar = cancelar; apagar: `AcceptDialog` + `add_button`.
- Diálogo em inglês. Navegador, mouse e placa de vídeo reais nunca testados.
