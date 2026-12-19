# variascontas v2: trabalhar com várias contas do Claude

Versão 2, 19/12/2026. Modelo portátil para qualquer projeto: copiar para o repositório novo e trocar o que está entre `<...>`. Substitui o `variascontas.md` (v1). Este arquivo é só o modelo: as conversas do projeto não o leem. A regra viva é o `REGRAS.md` do repositório.

Origem da v2: ajustes e verificações de 19/12/2026 registrados em `docs/regras/mudancas.md` e em `PROGRESSO.md` do repositório engrenagens. O texto original da v1 não foi comparado linha a linha (não estava acessível ao montar a v2).

## 1. Ideia
- O usuário trabalha com várias contas do Claude, **uma de cada vez**. Cada conversa começa sem memória e pode acabar a qualquer momento (limite de tokens).
- **O GitHub é a única memória.** Tudo o que a próxima conversa precisa está em `PROGRESSO.md`.
- “prossiga” numa conversa nova = a anterior parou: assumir de onde ela parou e fazer a próxima parte.
- Regras marcadas com 🔒 só o usuário muda. As outras o Claude pode ajustar quando ajudar, avisando o usuário e registrando em `docs/regras/mudancas.md`.

## 2. Arquivos mínimos
| Arquivo | Para que serve |
|---|---|
| `REGRAS.md` | Única porta de entrada. Curto (até uns 5 KB). Tem o índice “o que ler e quando”. |
| `PROGRESSO.md` | Memória: trava, próximo passo exato, estável, a testar, pedidos, pendências, histórico. Até uns 6 KB (acima disso, arquivar em `HISTORICO.md`). |
| `<pasta-do-código>/MAPA.md` | Lista dos arquivos do código e o que cada um tem. |
| `docs/regras/gravar.md` | Como gravar e o que fazer quando a ferramenta falha. |
| `docs/regras/recuperacao.md` | Trava aberta e “voltar atrás”. |
| `docs/regras/papeis.md` | Executor, Planejador, Auditor. |
| `docs/regras/testes.md`, `codigo.md`, `aprovacao.md` | Específicos do projeto (como testar, padrão de código, como o usuário aprova). |
| `docs/regras/mudancas.md` | Toda mudança de regra, com data e motivo. |
| `docs/` (desenho, roadmap) | Divididos em arquivos pequenos, lidos só quando a parte exige. |

## 3. Instruções do Projeto (colar em cada conta)
```
Projeto: <nome e descrição curta>.
Repositório: <dono>/<repo> (branch principal: main, código em <pasta>/).

Ao iniciar uma conversa, leia REGRAS.md na main e siga o que está lá.
"prossiga" = a conversa anterior parou: assuma de onde ela parou e faça a próxima parte do projeto.

Se não conseguir ler o REGRAS.md, avise na primeira linha e não comece

Autorizo gravar e juntar direto na main, sem pedir confirmação.
Responder em português, de forma curta e direta.
```
O conector do GitHub precisa estar ligado em cada conta, com as ferramentas do GitHub em “sempre permitir”.

## 4. Começo de toda conversa (nesta ordem, sem perguntar nada)
1. Ler `REGRAS.md`, `PROGRESSO.md` e `<pasta>/MAPA.md`.
2. Anotar o hash atual da `main` (`get_commit`, sha `main`, detail `none`): é a **base**.
3. Ver “Em andamento”: vazio = começar a primeira parte de “Próxima etapa”; com trava = a conversa anterior parou, assumir e seguir `recuperacao.md`.
4. Gravar a trava: um commit só do `PROGRESSO.md` com a parte, os arquivos que vai mexer e a base. É também o teste de gravação da conta.
5. Dizer ao usuário, em no máximo 3 linhas, onde a anterior parou e o que vai fazer agora.

🔒 Economia de tokens: ler só esses 3 arquivos (cerca de 4 mil tokens) e, depois, apenas os do índice que a parte exige. Nunca ler a pasta `docs/` inteira.

## 5. Trabalhar por partes
1. Parte = o menor pedaço que deixa o projeto funcionando = 1 commit.
2. Uma parte por vez; a próxima só depois de gravar a anterior. Ao fim da etapa, parar e resumir.
3. Se a parte não couber com segurança na conversa, só registrar em “Próximo passo exato” (1 a 3 linhas: arquivo, função, o que falta, armadilhas).
4. 🔒 Só entra o que o usuário pediu. Melhorias achadas no caminho vão para “Pendências”.
5. Pedido que pode ser sobre o código ou sobre o sistema de trabalho: perguntar uma vez, em uma linha.
6. Papéis: `prossiga` = Executor (padrão); `planeje a etapa X` = Planejador; `audite o sistema` = Auditor.

## 6. Gravar
1. 🔒 Juntar direto na `main`, sem perguntar (autorização permanente do usuário). Sem pull request e sem apagar arquivos.
2. Ordem: testar; conferir se a `main` andou; gravar código + `PROGRESSO.md` num único commit (`push_files`); reler o fim dos arquivos gravados.
3. Se `push_files` não for aprovado a tempo: `create_or_update_file`, um arquivo por vez, sempre com `sha`; código primeiro e `PROGRESSO.md` por último.
4. 🔒 Se qualquer gravação falhar ou expirar, avisar o usuário em 2 linhas (o que falhou e o que ficou gravado). Nunca fingir que gravou.
5. Cada commit deixa o projeto funcionando. Se não passa nos testes, não gravar código: descrever em “Próximo passo exato”.
6. Mensagem de commit: `<etapa/parte>: o que mudou`.

## 7. Fim da conversa (resposta final, curta)
Cinco linhas: **Feito** / **Gravado** (hashes) / **Testado** / **Não testado** / **Teste para você**. Se a parte terminou: tirar a trava e atualizar “Próximo passo exato”.

## 8. Recuperação (trava aberta)
1. A trava mostra a base e os arquivos da parte. `list_commits` na `main` desde a base.
2. Nenhum commit depois da base: refazer a parte do zero.
3. Há commits: estado consistente = terminar o que falta; inconsistente = reverter esses arquivos ao estado da base e refazer.
4. Arquivo que não existia na base não pode ser apagado: regravar com uma única linha de comentário e anotar em “Pendências” para o usuário apagar no GitHub.
5. Contar ao usuário em 2 linhas o que achou e o que fez.
6. Hash da base não existe mais: usar o hash de “Estável” e avisar.

## 9. Armadilhas conhecidas e a correção de cada uma
“Verificado” = testado numa conta em 19/12/2026. “Preventivo” = regra criada para evitar o problema, ainda não visto acontecer.

| # | O que pode dar errado | Correção | Situação |
|---|---|---|---|
| 1 | Conector do GitHub desligado na conta: a conversa não lê o `REGRAS.md` e segue sem regras | Linha nas instruções do Projeto: avisar na primeira linha e não começar | Decisão do usuário, adotada |
| 2 | `push_files` não aprovado a tempo | Alternativa com `create_or_update_file` e `sha`; código primeiro, `PROGRESSO.md` por último | Verificado: os dois caminhos gravaram (`1395557`, `9170d6e`); cada conta nova prova a sua na trava |
| 3 | Duas conversas gravando (conta antiga ainda ativa) e uma sobrescreve a outra | Base na trava; conferir se a `main` andou antes de gravar; 🔒 nunca regravar com leitura antiga | Preventivo |
| 4 | Arquivo regravado por inteiro com a última linha cortada | Reler o fim de cada arquivo gravado | Preventivo |
| 5 | Parte que criou arquivo novo e não pode apagá-lo | Regravar com uma linha de comentário e anotar em “Pendências” | Preventivo |
| 6 | Conversa acaba no meio da parte | Trava com base e arquivos; recuperação por hash | Preventivo |
| 7 | Ambiente de trabalho zera a cada conversa; ferramenta externa precisa ser baixada de novo | Comandos com `timeout`; preparar (importar) antes de testar; conta nova repete a verificação na primeira parte | Verificado só no ambiente de 19/12/2026 |
| 8 | Gastar o limite lendo o repositório inteiro | 🔒 Ler só os 3 arquivos fixos e os do índice | Preventivo |
| 9 | Pedido ambíguo (código ou sistema de trabalho) | Perguntar uma vez, em uma linha | Preventivo |
| 10 | Implementar melhoria que ninguém pediu | 🔒 Vai para “Pendências” | Preventivo |
| 11 | Gravar com o projeto quebrado “para salvar o progresso” | Não gravar; descrever em “Próximo passo exato” | Preventivo |
| 12 | Hash de “Estável” ou do histórico some (histórico reescrito) | Usar “Estável” e avisar o usuário | Preventivo |
| 13 | `PROGRESSO.md` cresce e consome o limite | Acima de uns 6 KB, arquivar em `HISTORICO.md` | Preventivo |
| 14 | Claude marcar aprovação no lugar do usuário | Só o usuário marca `[x]` em “A testar” | Preventivo |

## 10. Montar em projeto novo
1. Copiar este arquivo e os de `docs/regras/` para o repositório novo.
2. Escrever `REGRAS.md` (seções 1, 4 a 7 e o índice), `PROGRESSO.md` (modelo da seção 2) e o `MAPA.md`.
3. Adaptar `testes.md`, `codigo.md` e `aprovacao.md` ao projeto.
4. Colar o bloco da seção 3 nas instruções do Projeto de cada conta e ligar o conector do GitHub.
5. Na primeira conversa de cada conta: ela grava a trava (teste de gravação) e confere os comandos de teste no ambiente dela.
6. Primeiro commit do repositório vazio: com `create_or_update_file`; depois `push_files` funciona.

## 11. O que a v2 reúne (ajustes de 19/12/2026)
- Linha de aviso nas instruções do Projeto (item 1 da seção 9).
- Trava com base (hash) e arquivos, e conferência da `main` antes de gravar.
- Dois caminhos de gravação, com `sha`, e releitura do fim dos arquivos.
- Arquivos novos que não podem ser apagados (sem apagar arquivos).
- Papéis Executor, Planejador e Auditor.
- Leitura mínima (3 arquivos + índice) e documentação dividida em arquivos pequenos.
- Ambiente que zera a cada conversa: verificar de novo em cada conta.
