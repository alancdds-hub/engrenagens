# Recuperação e voltar atrás

Ler quando: há trava aberta em “Em andamento”, ou o usuário pediu para voltar atrás.

## Recuperação (trava aberta)
1. A trava mostra a **base** (hash) e os **arquivos** da parte.
2. `list_commits` na `main` desde a base.
3. Nenhum commit depois da base: recomeçar a parte do zero.
4. Há commits: `get_commit` de cada um mostra os arquivos. Se o estado está **consistente** (o jogo abriria; falta só o resto da parte), terminar o que falta. Se está **inconsistente** (arquivos que dependem uns dos outros, só alguns trocados), reverter esses arquivos ao estado da base e refazer a parte.
5. Contar ao usuário em 2 linhas o que achou e o que fez.
6. Hash da base não existe mais (histórico reescrito): usar o hash de “Estável” e avisar o usuário.

## Voltar atrás
1. Escolher o hash: “Estável” ou a base da etapa.
2. Para cada arquivo alterado desde então: `get_file_contents` com `ref` = hash.
3. Regravar todos num único commit `reverte <etapa>`.
4. Anotar no “Histórico” e em “Pedidos do usuário”, se foi pedido dele.
