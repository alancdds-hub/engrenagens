# Mudanças nas regras

Ler quando: for mudar uma regra. Regras 🔒 só o usuário muda. Toda mudança entra aqui, com data e motivo.

- 19/12/2026: criação do sistema, a partir do documento variascontas.md.
- 19/12/2026: motor trocado de web 2D para Godot 4 em 3D, a pedido do usuário. Instruções e GDD divididos em arquivos pequenos (`docs/`), separados do jogo, para cada conversa ler só o que precisa (economia de tokens, 🔒). Regras de código e de testes reescritas para GDScript e Godot headless.
- 19/12/2026: verificação geral pedida pelo usuário. Godot 4.8-stable fixado e comandos de teste verificados no ambiente (`testes.md`: sempre `timeout` e `--import` primeiro, ambiente zera a cada conversa). `recuperacao.md`: tratamento de arquivos novos que não podem ser apagados. Roadmap: rotação só em Z na fase A (1.4); eixo comum e trem composto (3.4, 3.9, 4.1, 4.4). `unidades.md`: constantes de conversão exatas. Nenhuma regra 🔒 mudou.
- 19/12/2026: novo documento portátil `docs/variascontas-v2.md` (modelo do sistema de várias contas, com a lista de armadilhas e correções), a pedido do usuário. Só documento novo: `REGRAS.md` e as outras regras não mudaram. Nenhuma regra 🔒 mudou.
- 19/12/2026: nova regra 🔒 “Testes do usuário” no `REGRAS.md`, a pedido do usuário: ele só testa jogando quando for realmente necessário; o Claude testa o que puder e não pede teste por rotina. Seção 4 ajustada: “Teste para você” diz “nenhum” quando não for necessário.
- 19/12/2026: esforço por parte, a pedido do usuário. Cada parte do roadmap ganhou **Esforço: Alto** ou **Esforço: Máximo** (legenda no `ROADMAP.md`). `REGRAS.md`, seção 4: o resumo final passa a ter 6 linhas e termina com a próxima parte e o esforço dela; linha nova no índice. `papeis.md`: Executor com 6 linhas; Planejador marca o esforço ao dividir. Nenhuma regra 🔒 mudou.
- 20/12/2026: `testes.md` ganhou o item 6b: comando do teste de integração com janela virtual (`teste/integracao_selecao.gd`, parte 1.3a), que fica fora do `checar.sh` porque precisa de janela. Só um comando novo, para a próxima conversa saber rodá-lo; nenhuma regra mudou. Nenhuma regra 🔒 mudou.
