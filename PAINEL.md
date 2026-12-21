# PAINEL

Único arquivo que muda a cada conversa (máximo 4 KB: se passar, encurtar antes de gravar). `PROGRESSO.md` é arquivo morto: NÃO ler nem gravar.

## Estado (a IA monitora lê só este bloco)
ESTADO: TRAVA
PARTE: 1.7-4 (ligar o desfazer às ações que já existem)
ESFORCO: Alto
MENSAGEM_PARA_COLAR: prossiga

## Trava (21/12/2026, retomada)
Base: 87f1057. Arquivos: arquivo novo em scripts/nucleo/ (ligação do histórico), principal.gd (ligações curtas), check e integração novos, MAPA.md, PAINEL.md, FILA.md, docs/historico/1.7-4.md.

## Onde parou (21/12/2026)
1.7-3 fechada: `ComandoMudarPropriedade` e junção de edições no `HistoricoComandos` (`fechar_passo`). Nada ligado ao jogo ainda. 25 checks ok. A 1ª conversa da 1.7-4 parou sem gravar código.

## Próximo passo exato
1.7-4: criar o histórico e ligar mover, girar, painel, colar e excluir (arquivo novo; `principal.gd` só ligações curtas). Mudança: `antes = peca.dados()`, muda, `executar(ComandoMudarPropriedade.new(lista, peca, campo, antes))`; `fechar_passo()` ao soltar o arrasto, confirmar campo e trocar a seleção. Colar: `ComandoCriarPeca`. Excluir: soltar a seleção antes; desfazer cria nó NOVO (seleção não volta sozinha). `ListaPecas.mudou` sai antes de a peça voltar ao lugar na ordem. Painel e manipulador precisam reler a peça após desfazer.

## Avisos que valem sempre
- Testes: `bash engrenagens/teste/checar.sh`. Integrações com janela (fora dele): `testes.md`, item 6b (`integracao_selecao`, `_arrasto`, `_giro`, `_painel`, `_campos`, `_cilindro`, `_excluir`, `_copiar`, `_botoes`; `_campo` só do componente).
- O painel cobre a direita da tela em 800×600 (e parte da ajuda): nas integrações, peça à esquerda do centro.
- Painel: só o corpo rola; sobre ele a roda não dá zoom. `principal.gd` trata o gesto em `_input`.
- `principal.gd` e `manipulador.gd` passam de 15 KB: não ampliar.
- `Manipulador.visible` = “setas OU anel” (`setas_visiveis()`, `anel_visivel()`). Gestos: `em_gesto()`, `terminar_gesto()`.
- O giro usa `p.rotation.z`; vale enquanto X e Y forem zero.
- GDScript: `-0.0` direto vira +0; `Vector3` guarda 32 bits (folga 1e-6); `lista.free()` libera as filhas; arrasto simulado exige `button_mask`; `teste/saida/` guarda a ÚLTIMA rodada.
- Checks com painel fora da cena imprimem “!is_inside_tree” (inofensivo).
- Materiais têm nome minúsculo (“aço”, “madeira pinus”). `check_comandos_peca.gd` usa “Aço”/“Madeira”, que são recusados.
- Visual e jogo, não pedido mudar: raio maior enterra o cilindro no piso; caixa de “Comprimento” 9 px mais estreita; texto ainda diz “parte 1.4b” e a ajuda não cita Delete nem Ctrl+C/V; contorno cresce com a distância; grade de 10 cm e 1 cm (`arte.md`); anel de perfil não pega clique (de propósito).
- Sem seleção o painel some (e o botão Colar junto; Ctrl+V segue). Colar repetido empilha no mesmo lugar; perto de 10.000 m falha sem aviso.
- Nada testado com mouse e placa de vídeo de verdade. Só o Planejador mexe no `docs/roadmap/`.
- GitHub: `tool_search` antes; ler pelo hash. Sem rede: tentar mesmo assim (`github.com`, `release-assets.githubusercontent.com`).
