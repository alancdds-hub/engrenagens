# FILA

Ordem fixa. Fazer sempre a 1ª linha. Ao fechar uma parte: apagar a linha (e gravar 5 linhas em `docs/historico/<parte>.md`). Máximo 3 KB.
Formato: parte | esforço | o que é. Detalhes de cada parte: `docs/roadmap/etapa-01.md` (ler só a linha da parte).

1.4b-3 | Alto | anel de giro em Z no modo girar, só visual (EM ANDAMENTO: ver `PAINEL.md`)
1.4b-4 | Alto | arrastar o anel gira a peça (`girar_em_z`, passo de 5°); integração e fotos; a conta do ângulo do mouse em torno de Z é a parte crítica
1.5-1 | Alto | painel à direita ao selecionar, com o nome; clicar nele não desmarca
1.5-2 | Alto | componente `CampoUnidade` (pt-BR, aceita “2,5 kg”, inválido volta) e o check dele
1.5-3 | Alto | campos de nome, posição X, Y, Z, giro em Z e passos (0 = sem encaixe)
1.5-4 | Alto | campos de material e de massa (automática ou manual; derivados em cinza)
1.5-5 | Alto | campos do cilindro (raio, comprimento); integração e fotos
1.6-1 | Alto | excluir a peça selecionada (Delete)
1.6-2 | Alto | copiar e colar (Ctrl+C e Ctrl+V)
1.6-3 | Alto | botões Copiar, Colar e Excluir no painel; integração
1.7-1 | Máximo | estrutura de comandos (`Comando`, pilhas, limite de 100) e o check
1.7-2 | Alto | comandos de criar e excluir peça
1.7-3 | Alto | comando de mudar propriedade, juntando edições seguidas
1.7-4 | Alto | ligar o desfazer às ações que já existem
1.7-5 | Alto | Ctrl+Z e Ctrl+Y, botões e texto “Desfeito: …”; integração
1.8-1 | Alto | formato do projeto (JSON com `versao`) e o check
1.8-2 | Alto | salvar e abrir (`user://`), botões Salvar e Abrir
1.8-3 | Alto | exportar e importar arquivo
1.8-4 | Alto | autosave a cada 2 min e ao fechar, com recuperação
1.8-5 | Alto | arredondar os números gravados e teste de ida e volta com muitas peças

Depois da 1.8-5: o usuário pede “planeje a etapa 2” (`docs/roadmap/etapa-02.md`) e o Planejador gera uma fila nova.
