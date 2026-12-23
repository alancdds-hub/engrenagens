# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 3.1-5 (diâmetros e passo no painel; foto)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga
BASE: efefa652b7327bdb800bacbf6e7676e418e06d67
ARQUIVOS: `ui/campos_engrenagem.gd` (novo), painel, check, MAPA

## Onde parou (22/12/2026)
3.1-4 feita: `pecas/peca_engrenagem.gd` (tipo “engrenagem”). Ainda não dá para criar pela tela.

## Próximo passo exato
3.1-5 (Alto): arquivo novo `ui/campos_engrenagem.gd` no painel, em cinza e mm: primitivo, externo, base, raiz e passo (`GeometriaEngrenagem`). Foto com 3 engrenagens criadas por código.

## Avisos que valem sempre
- Engrenagem: sem botão “Adicionar” nem encaixe no eixo; o roadmap não prevê o botão: perguntar ao usuário.
- Engrenagem maciça, sem furo. Adotados: m 0,5–20 mm, z 6–200, α 14,5–25°, largura 1–200 mm, pé 1,25·m.
- Perfil sem adelgaçamento de pé: com z < 17 o desenho pode sobrepor o par.
- Medidores: sem sentido de giro; nada no motor; rolam em 800×600. Fixos não gravam.
- Setas: 10 N·m = 270° e satura; sem legenda; último sub-passo.
- Motor: τmáx soma em `torque` (só no passo) e τmáx/ω₀ em `b`. Desligado não freia.
- Motor: saída aceita uma peça; arrastar o motor não encaixa; rpm e torque sem campo no painel (perguntar).
- A 1.750 rpm o giro engana a 1×. Giro desenhado a 60 Hz.
- Integrador: `angulo` acumula. Torque que depende do ângulo: estável só com ωn·dt < 2.
- Freio a 100% = 10 N·m (`FREIO_MAX`). Carga por rpm é digitada como torque a 1.000 rpm.
- Cargas e freios do eixo e dos volantes presos se somam; o cilindro de teste não tem.
- `zerar()` sem botão. Giro simulado não aparece em `rotation` nem em “Giro Z”.
- Eixo prende num mancal só; raio não conferido. Mancal movido não leva o eixo. Mudar ligação não emite `lista.mudou`.
- Volante só encaixa arrastando o volante; sobreposição não conferida. Colar eixo não copia volantes.
- Arrasto cortado por tecla (W, E, Ctrl+V) não encaixa nem solta.
- Sobrou `user://autosave.json`? A pergunta trava as integrações: apagar.
- O painel cobre a direita em 800×600: nas integrações, peça à esquerda. Controle novo: coluna da direita.
- Painel: só o corpo rola. `principal.gd` trata o gesto em `_input`; novidade na entrada: script filho.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = setas OU anel. Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z` (X e Y zero). Posição e giro gravam com 7 casas.
- GDScript: `-0.0` vira +0; `Vector3` 32 bits (folga 1e-6); arrasto simulado exige `button_mask`.
- Checks imprimem “!is_inside_tree” e vazamento (inofensivo).
- `is_point_in_polygon` erra em milímetros: não usar.
- Materiais: nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, recusados.
- kg·m² é formatado em `campos_inercia.gd`.
- Visual (não pedido): raio maior enterra o cilindro; texto diz “parte 1.4b”; ajuda sem Delete e Ctrl+C/V/Z/Y; sem grade de 10 e 1 cm; “Adicionar:” cobre peças.
- Renomear não atualiza “Selecionada:” até a câmera mexer. O cilindro de teste ainda nasce na cena.
- Adicionar repetido empilha. Sem seleção o painel some (e o Colar). Desfazer exclusão não volta a seleção.
- Abrir substitui sem perguntar; um só arquivo salvo.
- Autosave: com a pergunta aberta o X não fecha. No navegador, fechar a aba não avisa.
- `ConfirmationDialog`: fechar = cancelar; escolha que apaga: `AcceptDialog` + `add_button`.
- Diálogo em inglês. Navegador, mouse e placa de vídeo reais nunca testados.
